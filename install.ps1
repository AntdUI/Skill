<#
.SYNOPSIS
    Install the AntdUI Skill into a skill directory of an AI coding assistant.

.DESCRIPTION
    Copies ".agents/skills/antdui" from this repository to "<target>/antdui".
    The whole folder (including references/) is copied; the AntdUI submodule is not needed.

.PARAMETER Agent
    Assistant to install for. One of: agents (default), claude, codex, cursor, workbuddy, antigravity.
    Skill directories differ per tool and may change; use -Target when the default does not match
    your tool's current documentation.

.PARAMETER Target
    Explicit skill directory to copy into (overrides -Agent).

.PARAMETER Force
    Replace an existing "antdui" folder in the target (removed and copied again).

.EXAMPLE
    ./install.ps1 -Agent claude
    ./install.ps1 -Agent workbuddy -Force
    ./install.ps1 -Target "D:\tools\skills"
#>
[CmdletBinding()]
param(
    [ValidateSet("agents", "claude", "codex", "cursor", "workbuddy", "antigravity")]
    [string]$Agent = "agents",
    [string]$Target = "",
    [switch]$Force
)

$ErrorActionPreference = "Stop"
$repoRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$source = Join-Path $repoRoot ".agents/skills/antdui"
if (-not (Test-Path -LiteralPath (Join-Path $source "SKILL.md"))) { throw "Skill source not found: $source" }

$home2 = $env:USERPROFILE
if (-not $home2) { $home2 = $env:HOME }
$dirs = @{
    agents      = Join-Path $home2 ".agents/skills"
    claude      = Join-Path $home2 ".claude/skills"
    codex       = Join-Path $home2 ".codex/skills"
    cursor      = Join-Path $home2 ".cursor/skills"
    workbuddy   = Join-Path $home2 ".workbuddy/skills"
    antigravity = Join-Path $home2 ".gemini/config/skills"
}
if (-not $Target) { $Target = $dirs[$Agent] }
$dest = Join-Path $Target "antdui"

if (Test-Path -LiteralPath $dest) {
    if (-not $Force) { throw "Already installed: $dest (pass -Force to replace)" }
    Remove-Item -LiteralPath $dest -Recurse -Force
}
New-Item -ItemType Directory -Path $Target -Force | Out-Null
Copy-Item -LiteralPath $source -Destination $dest -Recurse

$count = (Get-ChildItem -LiteralPath $dest -Recurse -File | Measure-Object).Count
Write-Host "Installed AntdUI Skill ($count files) -> $dest"
Write-Host "Restart your assistant or start a new session so it picks up the skill."
