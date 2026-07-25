#!/usr/bin/env python3
"""Create a non-secret SHA-256 file inventory for incremental BrainDead scans."""

from __future__ import annotations

import argparse
import ast
import hashlib
import json
import os
import re
import sys
import tempfile
from datetime import datetime, timezone
from pathlib import Path

# ---------------------------------------------------------------------------
# Constants (compiled once at import time)
# ---------------------------------------------------------------------------

EXCLUDED_DIRS: frozenset[str] = frozenset({
    ".git", ".hg", ".svn", "node_modules", "vendor",
    "dist", "build", "coverage", ".next", ".cache", "__pycache__",
})
SECRET_NAMES: frozenset[str] = frozenset({".env", ".npmrc", ".pypirc", "id_rsa", "id_ed25519"})
SECRET_SUFFIXES: frozenset[str] = frozenset({".pem", ".key", ".p12", ".pfx"})
TEXT_SUFFIXES: frozenset[str] = frozenset({
    ".c", ".cc", ".cpp", ".cs", ".css", ".go", ".h", ".html",
    ".java", ".js", ".json", ".jsx", ".kt", ".md", ".mjs",
    ".php", ".py", ".rb", ".rs", ".sh", ".sql", ".svg",
    ".toml", ".ts", ".tsx", ".txt", ".vue", ".xml", ".yaml", ".yml",
})

# Suffixes where we run regex symbol extraction (not Python AST)
_REGEX_OUTLINE_SUFFIXES: frozenset[str] = frozenset({
    ".js", ".ts", ".jsx", ".tsx", ".mjs",
    ".go", ".rs", ".java", ".c", ".cpp", ".cs", ".php",
})

# Compiled once — reused across every file processed in the run
_SYMBOL_RE = re.compile(
    r"^\s*(export\s+)?(async\s+)?(default\s+)?"
    r"(class|function|func|fn|interface|type)\s+([A-Za-z0-9_]+)"
)


# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------

def sha256(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as fh:
        for chunk in iter(lambda: fh.read(1 << 20), b""):
            digest.update(chunk)
    return digest.hexdigest()


def excluded(relative: Path) -> str | None:
    """Return an exclusion reason string, or None if the file should be indexed."""
    parts = relative.parts
    if any(part in EXCLUDED_DIRS for part in parts[:-1]):
        return "dependency, generated, cache, or VCS directory"
    name = relative.name.lower()
    if name in SECRET_NAMES or name.startswith(".env."):
        return "secret-bearing file excluded without explicit approval"
    suffix = relative.suffix.lower()   # cached — used twice below
    if suffix in SECRET_SUFFIXES:
        return "credential file excluded without explicit approval"
    if suffix not in TEXT_SUFFIXES:
        return "non-text or unsupported file type"
    return None


def load_inventory(path: Path) -> dict:
    if not path.exists():
        return {"schema_version": 1, "files": {}, "excluded": {}}
    with path.open(encoding="utf-8") as fh:
        data = json.load(fh)
    if not isinstance(data.get("files"), dict):
        raise ValueError("inventory 'files' must be a JSON object")
    return data


def write_json(path: Path, data: dict) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.NamedTemporaryFile(
        "w", encoding="utf-8", dir=path.parent, delete=False
    ) as tmp:
        json.dump(data, tmp, indent=2, sort_keys=True)
        tmp.write("\n")
        tmp_name = tmp.name
    os.replace(tmp_name, path)


# ---------------------------------------------------------------------------
# AST / symbol outline extraction
# ---------------------------------------------------------------------------

def extract_ast_outline(path: Path) -> dict | None:
    """Return a lightweight symbol outline for code files, or None."""
    suffix = path.suffix.lower()

    if suffix == ".py":
        try:
            content = path.read_text(encoding="utf-8")
            tree = ast.parse(content, filename=str(path))
            classes, functions = [], []
            for node in ast.iter_child_nodes(tree):
                if isinstance(node, ast.ClassDef):
                    methods = []
                    for item in node.body:
                        if isinstance(item, (ast.FunctionDef, ast.AsyncFunctionDef)):
                            methods.append({
                                "name": item.name,
                                "args": [a.arg for a in item.args.args],
                                "lines": f"L{item.lineno}-L{getattr(item, 'end_lineno', item.lineno)}",
                            })
                    classes.append({
                        "name": node.name,
                        "methods": methods,
                        "lines": f"L{node.lineno}-L{getattr(node, 'end_lineno', node.lineno)}",
                    })
                elif isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef)):
                    functions.append({
                        "name": node.name,
                        "args": [a.arg for a in node.args.args],
                        "lines": f"L{node.lineno}-L{getattr(node, 'end_lineno', node.lineno)}",
                    })
            if classes or functions:
                return {"classes": classes, "functions": functions}
        except Exception:
            return None

    elif suffix in _REGEX_OUTLINE_SUFFIXES:
        try:
            symbols = []
            for idx, line in enumerate(path.read_text(encoding="utf-8").splitlines(), start=1):
                m = _SYMBOL_RE.search(line)
                if m:
                    symbols.append({"name": m.group(5), "kind": m.group(4), "line": f"L{idx}"})
                    if len(symbols) == 30:   # cap early — skip the rest of the file
                        break
            if symbols:
                return {"symbols": symbols}
        except Exception:
            return None

    return None


# ---------------------------------------------------------------------------
# Archive TTL cleanup
# ---------------------------------------------------------------------------

def clean_expired_archive_files(root: Path, days: float = 7.0) -> list[str]:
    purged: list[str] = []
    now = datetime.now(timezone.utc)
    max_age = days * 86_400

    for archive_dir in root.rglob("_Archive"):
        if not archive_dir.is_dir():
            continue
        for fp in archive_dir.rglob("*.md"):
            if fp.name == "deletions.md":
                continue
            stat = fp.stat()   # single stat call reused for mtime check
            is_expired = (now.timestamp() - stat.st_mtime) > max_age

            if not is_expired:
                try:
                    for line in _read_head(fp, 20):
                        if line.startswith("expiration_date:"):
                            val = _strip_yaml_value(line)
                            if val:
                                is_expired = now > _parse_dt(val)
                            break
                        if line.startswith("archived_at:"):
                            val = _strip_yaml_value(line)
                            if val:
                                is_expired = (now - _parse_dt(val)).total_seconds() > max_age
                            break
                except Exception as exc:
                    print(f"[warn] archive frontmatter parse error {fp}: {exc}", file=sys.stderr)

            if is_expired:
                try:
                    purged.append(fp.relative_to(root).as_posix())
                    fp.unlink()
                except OSError as exc:
                    print(f"[warn] could not delete {fp}: {exc}", file=sys.stderr)

    return purged


def _read_head(path: Path, n: int) -> list[str]:
    """Read first n lines without loading the whole file into memory."""
    lines: list[str] = []
    with path.open(encoding="utf-8") as fh:
        for _ in range(n):
            line = fh.readline()
            if not line:
                break
            lines.append(line.rstrip())
    return lines


def _strip_yaml_value(line: str) -> str:
    return line.split(":", 1)[1].strip().strip('"').strip("'")


def _parse_dt(value: str) -> datetime:
    if value.lower() == "null":
        raise ValueError("null date")
    dt = datetime.fromisoformat(value)
    return dt if dt.tzinfo else dt.replace(tzinfo=timezone.utc)


# ---------------------------------------------------------------------------
# Main
# ---------------------------------------------------------------------------

def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", required=True, type=Path)
    parser.add_argument("--inventory", required=True, type=Path)
    parser.add_argument("--write", action="store_true", help="persist the reconciled inventory")
    parser.add_argument("--clean-archive", action="store_true",
                        help="purge _Archive files older than 7 days")
    args = parser.parse_args()

    root = args.root.resolve()
    inventory_path = args.inventory.resolve()

    purged_archive: list[str] = []
    if args.clean_archive:
        purged_archive = clean_expired_archive_files(root)

    previous = load_inventory(inventory_path)
    previous_files: dict = previous.get("files", {})
    files: dict = {}
    excluded_files: dict = {}
    new, changed, unchanged = [], [], []

    # Captured once — avoids repeated datetime.now() inside the hot loop
    scan_time = datetime.now(timezone.utc).isoformat()

    # rglob() is a generator — no sorted() wrapper so we never load all paths
    # into RAM at once. Critical for repos with thousands of files.
    for path in root.rglob("*"):
        if not path.is_file() or path == inventory_path:
            continue

        relative = path.relative_to(root)
        key = relative.as_posix()

        reason = excluded(relative)
        if reason:
            excluded_files[key] = reason
            continue

        old = previous_files.get(key, {})
        stat = path.stat()                   # one syscall, reused for size + mtime
        file_mtime = stat.st_mtime

        # ── Fast-path: trust cached digest+outline only when BOTH size AND mtime match.
        # Size-only matching is unreliable (same-byte-count edits exist).
        # mtime+size collision is practically impossible, so this is safe for indexing.
        cached_digest = old.get("sha256", "")
        cached_mtime = old.get("mtime", 0.0)
        if old and old.get("size") == stat.st_size and cached_mtime == file_mtime and cached_digest:
            # File is definitely unchanged — reuse everything from cache
            digest = cached_digest
            outline = old.get("ast_outline")
            content_changed = False
        else:
            # New file, size changed, or mtime changed — recompute sha256
            digest = sha256(path)
            content_changed = digest != cached_digest
            # Re-extract outline only when content actually differs
            outline = extract_ast_outline(path) if content_changed or not old else old.get("ast_outline")

        # Preserve any extra custom fields from the previous inventory entry
        entry = {k: v for k, v in old.items()
                 if k not in {"sha256", "size", "mtime", "last_seen", "ast_outline"}}
        if outline:
            entry["ast_outline"] = outline
        entry.update({
            "sha256": digest,
            "size": stat.st_size,
            "mtime": file_mtime,
            "last_seen": scan_time,
        })
        files[key] = entry

        if not old:
            new.append(key)
        elif content_changed:
            changed.append(key)
        else:
            unchanged.append(key)

    removed = sorted(set(previous_files) - set(files))
    result = {
        "schema_version": 1,
        "root": str(root),
        "updated_at": scan_time,
        "files": files,
        "excluded": excluded_files,
        "summary": {
            "new": new,
            "changed": changed,
            "unchanged": unchanged,
            "removed": removed,
            "purged_archive": purged_archive,
        },
    }

    if args.write:
        write_json(inventory_path, result)
    print(json.dumps(result["summary"], indent=2, sort_keys=True))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
