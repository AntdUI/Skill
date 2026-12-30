<#
.SYNOPSIS
    Regenerate the generated parts of the AntdUI Skill from the AntdUI git submodule.

.DESCRIPTION
    The Skill repository links https://github.com/AntdUI/AntdUI as a submodule in "AntdUI/" (maintainers only;
    people who merely use the Skill never need it). This script turns that checkout into Skill content:

      1. (-Pull) Move the submodule to the latest commit of its tracked branch (main).
      2. Copy AntdUI/doc/wiki/zh/**/*.md and CONTRIBUTING.zh.md into references/official/.
      3. Regenerate references/control-index.md and references/api/<Class>.md from src/AntdUI
         by calling Build-ControlIndex.ps1.

    Everything this script writes is generated content: commit the result together with the new submodule
    pointer shown by "git status". Hand-written guides under references/ are never touched.

    Path layout:
        <SkillRepo>/.agents/skills/antdui/scripts/Update-Skill.ps1   <- this script
        <SkillRepo>/.agents/skills/antdui/                           <- SkillDir (default)
        <SkillRepo>/AntdUI/                                          <- AntdUI submodule (default)

.PARAMETER SkillDir
    Skill folder. Defaults to the script's parent folder.

.PARAMETER AntdUIDir
    AntdUI checkout to read from. Defaults to the "AntdUI" submodule next to the Skill repository root.

.PARAMETER Pull
    First update the submodule to the newest commit on its tracked branch (needs network).

.PARAMETER Check
    Dry run: report what would change (after fetching with -Pull), write nothing.

.PARAMETER NoIndex
    Skip regenerating references/control-index.md and references/api/.

.PARAMETER NoFetch
    Never touch the network; use the submodule as currently checked out (fails if it is not initialized).

.EXAMPLE
    pwsh -File .agents/skills/antdui/scripts/Update-Skill.ps1
    pwsh -File .agents/skills/antdui/scripts/Update-Skill.ps1 -Pull
    pwsh -File .agents/skills/antdui/scripts/Update-Skill.ps1 -Pull -Check
#>
[CmdletBinding()]
param(
    [string]$SkillDir = "",
    [string]$AntdUIDir = "",
    [switch]$Pull,
    [switch]$Check,
    [switch]$NoIndex,
    [switch]$NoFetch
)

$ErrorActionPreference = "Stop"
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
if (-not $SkillDir) { $SkillDir = Split-Path -Parent $scriptDir }
$SkillDir = (Resolve-Path $SkillDir).Path.TrimEnd('\', '/')
$repoRoot = (Resolve-Path (Join-Path $SkillDir "../../..")).Path.TrimEnd('\', '/')

$projectFile = "src/AntdUI/AntdUI.csproj"       # presence of this file marks an initialized checkout
$docDirRel   = "doc/wiki/zh"
$docDestRel  = "references/official"
$extraDocs   = @(@{ src = "CONTRIBUTING.zh.md"; dst = "CONTRIBUTING.zh.md" })
$apiDirRel   = "references/api"
$indexFile   = "references/control-index.md"

if (-not $AntdUIDir) { $AntdUIDir = Join-Path $repoRoot "AntdUI" }
$csproj = Join-Path $AntdUIDir $projectFile

$script:stats = @{ Added = 0; Updated = 0; Unchanged = 0; Removed = 0; IndexChanged = 0; Failed = 0 }

function Get-TextHash([string]$path) {
    # Hash of the decoded text with LF line endings, so checkouts with different core.autocrlf settings compare equal.
    if (-not (Test-Path -LiteralPath $path -PathType Leaf)) { return "" }
    $bytes = [System.IO.File]::ReadAllBytes($path)
    $text = [System.Text.Encoding]::UTF8.GetString($bytes) -replace "`r`n", "`n"
    $sha = [System.Security.Cryptography.SHA256]::Create()
    try { return ([System.BitConverter]::ToString($sha.ComputeHash([System.Text.Encoding]::UTF8.GetBytes($text)))).Replace('-', '') }
    finally { $sha.Dispose() }
}

function Write-LfText([string]$source, [string]$target) {
    $bytes = [System.IO.File]::ReadAllBytes($source)
    $hasBom = $bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF
    $text = [System.IO.File]::ReadAllText($source, [System.Text.Encoding]::UTF8) -replace "`r`n", "`n"
    $dir = Split-Path -Parent $target
    if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
    [System.IO.File]::WriteAllText($target, $text, (New-Object System.Text.UTF8Encoding $hasBom))
}

function Sync-Doc([string]$source, [string]$relTarget) {
    $target = Join-Path (Join-Path $SkillDir $docDestRel) $relTarget
    $newHash = Get-TextHash $source
    $oldHash = Get-TextHash $target
    if ($newHash -eq $oldHash) { $script:stats.Unchanged++; return }
    $verb = $(if ($oldHash) { "update" } else { "add" })
    if ($Check) { Write-Host "  [would $verb] $docDestRel/$relTarget" }
    else { Write-Host "  [$verb] $docDestRel/$relTarget"; Write-LfText $source $target }
    if ($oldHash) { $script:stats.Updated++ } else { $script:stats.Added++ }
}

Write-Host "== Skill repo : $repoRoot"
Write-Host "== AntdUI     : $AntdUIDir"
if ($Check) { Write-Host "== MODE       : CHECK ONLY (nothing will be written)" }

# ---------- 1. submodule ----------
$moved = $false
if (-not (Test-Path -LiteralPath $csproj)) {
    if ($NoFetch) { throw "AntdUI submodule is not initialized ($csproj missing) and -NoFetch was given." }
    Write-Host "`n[1/3] Initializing submodule"
    & git -C $repoRoot submodule update --init --recursive
    if ($LASTEXITCODE -ne 0) { throw "git submodule update --init failed (exit $LASTEXITCODE)." }
}
if ($Pull -or $Check) {
    $before = (& git -C $AntdUIDir rev-parse --short=12 HEAD 2>$null | Out-String).Trim()
    Write-Host "`n[1/3] Submodule (checked out $before)"
    if (-not $NoFetch) {
        & git -C $repoRoot submodule update --remote --recursive AntdUI 2>&1 |
            ForEach-Object { $_.ToString() } | Where-Object { $_ -notmatch '^(From |remote:|\s*$)' } | ForEach-Object { Write-Host "  $_" }
        if ($LASTEXITCODE -ne 0) { throw "git submodule update --remote failed (exit $LASTEXITCODE)." }
        $after = (& git -C $AntdUIDir rev-parse --short=12 HEAD 2>$null | Out-String).Trim()
        if ($before -ne $after) { Write-Host "  moved $before -> $after"; $moved = $true }
        else { Write-Host "  already up to date ($after)" }
    }
}
else { Write-Host "`n[1/3] Submodule: using current checkout (pass -Pull to update)" }
if ($moved -and $Check) { Write-Host "  NOTE: the submodule working tree was moved; run without -Check and commit, or 'git submodule update' to undo." }
if (-not (Test-Path -LiteralPath $csproj)) { throw "AntdUI checkout still incomplete: $csproj not found." }

# ---------- 2. official docs ----------
Write-Host "`n[2/3] Official docs -> $docDestRel/"
$docDir = Join-Path $AntdUIDir $docDirRel
$docDest = Join-Path $SkillDir $docDestRel
$expected = New-Object System.Collections.Generic.List[string]
if (Test-Path -LiteralPath $docDir) {
    foreach ($d in (Get-ChildItem -LiteralPath $docDir -Recurse -Filter *.md -File | Sort-Object FullName)) {
        $rel = $d.FullName.Substring($docDir.Length + 1) -replace '\\', '/'
        $expected.Add($rel)
        Sync-Doc $d.FullName $rel
    }
}
else { Write-Warning "Doc dir not found: $docDir (skipped doc sync)" }
foreach ($x in $extraDocs) {
    $src = Join-Path $AntdUIDir $x.src
    if (Test-Path -LiteralPath $src) { $expected.Add($x.dst); Sync-Doc $src $x.dst }
    else { Write-Warning "Missing doc: $($x.src)" }
}
if (Test-Path -LiteralPath $docDest) {
    foreach ($f in (Get-ChildItem -LiteralPath $docDest -Recurse -Filter *.md -File)) {
        $rel = $f.FullName.Substring($docDest.Length + 1) -replace '\\', '/'
        if ($expected.Contains($rel)) { continue }
        if ($Check) { Write-Host "  [would remove] $docDestRel/$rel" }
        else { Write-Host "  [remove] $docDestRel/$rel"; Remove-Item -LiteralPath $f.FullName -Force }
        $script:stats.Removed++
    }
}

# ---------- 3. API index ----------
$indexScript = Join-Path $scriptDir "Build-ControlIndex.ps1"
if ($NoIndex) { Write-Host "`n[3/3] API index: skipped (-NoIndex)" }
elseif ($Check) {
    Write-Host "`n[3/3] API index: comparing with a freshly generated copy"
    $tmp = Join-Path ([System.IO.Path]::GetTempPath()) ("antdui-skill-check-" + [Guid]::NewGuid().ToString("N"))
    try {
        & $indexScript -AntdUIDir $AntdUIDir -SkillDir $tmp | Out-Null
        $fresh = @(Get-ChildItem -LiteralPath (Join-Path $tmp $apiDirRel) -Filter *.md -File | ForEach-Object { "$apiDirRel/$($_.Name)" })
        $live = @(Get-ChildItem -LiteralPath (Join-Path $SkillDir $apiDirRel) -Filter *.md -File -ErrorAction SilentlyContinue | ForEach-Object { "$apiDirRel/$($_.Name)" })
        foreach ($rel in (@($indexFile) + $fresh)) {
            $livePath = Join-Path $SkillDir $rel
            if (-not (Test-Path -LiteralPath $livePath)) { $script:stats.IndexChanged++; Write-Host "  [would add] $rel" }
            elseif ((Get-TextHash $livePath) -ne (Get-TextHash (Join-Path $tmp $rel))) { $script:stats.IndexChanged++; Write-Host "  [would update] $rel" }
        }
        foreach ($rel in ($live | Where-Object { $fresh -notcontains $_ })) { $script:stats.IndexChanged++; Write-Host "  [would remove] $rel" }
        Write-Host "  $($fresh.Count) files compared"
    }
    finally { if (Test-Path -LiteralPath $tmp) { Remove-Item -LiteralPath $tmp -Recurse -Force } }
}
else {
    Write-Host "`n[3/3] Regenerate API index"
    & $indexScript -AntdUIDir $AntdUIDir -SkillDir $SkillDir
}

# ---------- summary ----------
$label = $(if ($Check) { "Would change" } else { "Summary" })
$indexNote = $(if ($NoIndex) { "API index skipped" } elseif ($Check) { "$($script:stats.IndexChanged) API index files changed" } else { "API index regenerated" })
Write-Host ""
Write-Host ("== {0}: {1} added, {2} updated, {3} unchanged, {4} removed, {5}" -f $label, $script:stats.Added, $script:stats.Updated, $script:stats.Unchanged, $script:stats.Removed, $indexNote)
if ($script:stats.Failed -gt 0) { exit 1 }
