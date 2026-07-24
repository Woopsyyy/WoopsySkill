param(
  [string]$VaultPath,
  [switch]$SkipAgentDetect,
  [switch]$DryRun
)

$ErrorActionPreference = "Stop"
$RepoRoot = Split-Path -Parent $PSCommandPath

function Find-Vault {
  if ($VaultPath) { return $VaultPath }
  $configPath = Join-Path $env:APPDATA "Obsidian\vault.json"
  if (Test-Path $configPath) {
    try {
      $config = Get-Content $configPath -Raw | ConvertFrom-Json
      foreach ($entry in $config.PSObject.Properties) {
        $candidate = $entry.Value.path
        if ($candidate -and (Test-Path (Join-Path $candidate "Knowledge Vault"))) { return $candidate }
      }
    } catch {}
  }
  foreach ($candidate in @("$env:USERPROFILE\Documents\Obsidian Vault", "$env:USERPROFILE\Obsidian", "$env:USERPROFILE\Documents\Obsidian")) {
    if (Test-Path (Join-Path $candidate "Knowledge Vault")) { return $candidate }
  }
  return "$env:USERPROFILE\Documents\Obsidian Vault"
}

function Copy-NativeSkill([string]$Target) {
  if ($DryRun) { Write-Host "Would install native knowledge-vault to $Target"; return }
  New-Item -ItemType Directory -Force -Path "$Target\reference", "$Target\templates" | Out-Null
  Copy-Item "$RepoRoot\skills\knowledge-vault\SKILL.md" "$Target\SKILL.md" -Force
  Copy-Item "$RepoRoot\skills\knowledge-vault\reference\*" "$Target\reference\" -Force
  Copy-Item "$RepoRoot\skills\knowledge-vault\templates\*" "$Target\templates\" -Force
}

$resolvedVault = Find-Vault
if (-not $DryRun) {
  New-Item -ItemType Directory -Force -Path "$resolvedVault\.obsidian", "$resolvedVault\Knowledge Vault\SecondaryBrain\_Indexes", "$resolvedVault\Knowledge Vault\SecondaryBrain\_Archive" | Out-Null
  $global = "$resolvedVault\Knowledge Vault\SecondaryBrain\GLOBAL-PROJECT-MEMORY.md"
  if (-not (Test-Path $global)) { Set-Content $global "# GLOBAL PROJECT MEMORY`r`n`r`n## Projects`r`n`r`n## Shared Components`r`n`r`n## Cross-Project Relationships`r`n`r`n## Graph Health" }
  foreach ($index in @("global-index.md", "components-index.md", "projects-index.md")) {
    $indexPath = "$resolvedVault\Knowledge Vault\SecondaryBrain\_Indexes\$index"
    if (-not (Test-Path $indexPath)) { Set-Content $indexPath "# $($index -replace '.md$','')" }
  }
  @{ vaultPath = $resolvedVault; repoRoot = $RepoRoot; environment = "windows"; installedAt = (Get-Date -Format o) } | ConvertTo-Json | Set-Content "$RepoRoot\skills\knowledge-vault\brain-config.json"
}

if (-not $SkipAgentDetect) {
  if (Test-Path "$env:USERPROFILE\.claude") { Copy-NativeSkill "$env:USERPROFILE\.claude\skills\knowledge-vault" }
  if (Test-Path "$env:USERPROFILE\.codex") { Copy-NativeSkill "$env:USERPROFILE\.codex\skills\knowledge-vault" }
  if (Test-Path "$env:USERPROFILE\.config\opencode") { Copy-NativeSkill "$env:USERPROFILE\.config\opencode\skills\knowledge-vault" }
  if (Test-Path "$env:USERPROFILE\.gemini") { Copy-NativeSkill "$env:USERPROFILE\.gemini\skills\knowledge-vault" }
  if (Test-Path "$env:USERPROFILE\.cursor") {
    if (-not $DryRun) {
      New-Item -ItemType Directory -Force -Path "$env:USERPROFILE\.cursor\rules" | Out-Null
      $content = Get-Content "$RepoRoot\skills\knowledge-vault\SKILL.md" -Raw
      Set-Content "$env:USERPROFILE\.cursor\rules\knowledge-vault.mdc" "---`r`ndescription: BrainDead portable knowledge vault`r`nglobs: **/*`r`n---`r`n`r`n$content"
    }
  }
}

Write-Host "BrainDead installed. Vault: $resolvedVault"
