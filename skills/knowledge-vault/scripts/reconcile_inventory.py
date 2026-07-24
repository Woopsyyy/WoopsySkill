#!/usr/bin/env python3
"""Create a non-secret SHA-256 file inventory for incremental BrainDead scans."""

from __future__ import annotations

import argparse
import hashlib
import json
import os
import tempfile
from datetime import datetime, timezone
from pathlib import Path

EXCLUDED_DIRS = {".git", ".hg", ".svn", "node_modules", "vendor", "dist", "build", "coverage", ".next", ".cache", "__pycache__"}
SECRET_NAMES = {".env", ".npmrc", ".pypirc", "id_rsa", "id_ed25519"}
SECRET_SUFFIXES = {".pem", ".key", ".p12", ".pfx"}
TEXT_SUFFIXES = {".c", ".cc", ".cpp", ".cs", ".css", ".go", ".h", ".html", ".java", ".js", ".json", ".jsx", ".kt", ".md", ".mjs", ".php", ".py", ".rb", ".rs", ".sh", ".sql", ".svg", ".toml", ".ts", ".tsx", ".txt", ".vue", ".xml", ".yaml", ".yml"}


def sha256(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as source:
        for chunk in iter(lambda: source.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def excluded(relative: Path) -> str | None:
    parts = relative.parts
    if any(part in EXCLUDED_DIRS for part in parts[:-1]):
        return "dependency, generated, cache, or VCS directory"
    name = relative.name.lower()
    if name in SECRET_NAMES or name.startswith(".env."):
        return "secret-bearing file excluded without explicit approval"
    if relative.suffix.lower() in SECRET_SUFFIXES:
        return "credential file excluded without explicit approval"
    if relative.suffix.lower() not in TEXT_SUFFIXES:
        return "non-text or unsupported file type"
    return None


def load_inventory(path: Path) -> dict:
    if not path.exists():
        return {"schema_version": 1, "files": {}, "excluded": {}}
    with path.open(encoding="utf-8") as source:
        data = json.load(source)
    if not isinstance(data.get("files"), dict):
        raise ValueError("inventory files must be an object")
    return data


def write_json(path: Path, data: dict) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.NamedTemporaryFile("w", encoding="utf-8", dir=path.parent, delete=False) as target:
        json.dump(data, target, indent=2, sort_keys=True)
        target.write("\n")
        temp_name = target.name
    os.replace(temp_name, path)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", required=True, type=Path)
    parser.add_argument("--inventory", required=True, type=Path)
    parser.add_argument("--write", action="store_true", help="persist the reconciled inventory")
    args = parser.parse_args()

    root = args.root.resolve()
    inventory_path = args.inventory.resolve()
    previous = load_inventory(inventory_path)
    previous_files = previous.get("files", {})
    files, excluded_files = {}, {}
    new, changed, unchanged = [], [], []

    for path in sorted(root.rglob("*")):
        if not path.is_file() or path == inventory_path:
            continue
        relative = path.relative_to(root)
        key = relative.as_posix()
        reason = excluded(relative)
        if reason:
            excluded_files[key] = reason
            continue
        digest = sha256(path)
        old = previous_files.get(key, {})
        entry = {key: value for key, value in old.items() if key not in {"sha256", "size", "last_seen"}}
        entry.update({"sha256": digest, "size": path.stat().st_size, "last_seen": datetime.now(timezone.utc).isoformat()})
        files[key] = entry
        if not old:
            new.append(key)
        elif old.get("sha256") == digest:
            unchanged.append(key)
        else:
            changed.append(key)

    removed = sorted(set(previous_files) - set(files))
    result = {
        "schema_version": 1,
        "root": str(root),
        "updated_at": datetime.now(timezone.utc).isoformat(),
        "files": files,
        "excluded": excluded_files,
        "summary": {"new": new, "changed": changed, "unchanged": unchanged, "removed": removed},
    }
    if args.write:
        write_json(inventory_path, result)
    print(json.dumps(result["summary"], indent=2, sort_keys=True))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
