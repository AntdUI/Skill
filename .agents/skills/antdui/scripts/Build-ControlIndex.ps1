<#
.SYNOPSIS
    Generate references/control-index.md and references/api/<Class>.md from the AntdUI source tree.

.DESCRIPTION
    Scans src/AntdUI/Controls and src/AntdUI/Forms for public classes carrying [Description] attributes
    and produces one markdown file per class (property table: description / type / default) plus a
    table-of-contents index. Read-only against the AntdUI checkout; writes only inside the Skill folder.

    Path layout (default):
        <SkillRepo>/.agents/skills/antdui/     <- SkillDir   (this script lives in its scripts/ folder)
        <SkillRepo>/AntdUI/                    <- AntdUIDir  (git submodule of https://github.com/AntdUI/AntdUI)

.PARAMETER AntdUIDir
    Root of an AntdUI source checkout. Defaults to the "AntdUI" folder next to the Skill repository root,
    falling back to "../../AntdUI" relative to this script (Skill placed inside an AntdUI checkout).

.PARAMETER SkillDir
    Skill folder. Defaults to the script's parent folder.

.PARAMETER Clean
    Remove stale generated files in references/api that no longer correspond to a class.

.EXAMPLE
    pwsh -File .agents/skills/antdui/scripts/Build-ControlIndex.ps1
    pwsh -File .agents/skills/antdui/scripts/Build-ControlIndex.ps1 -AntdUIDir D:\src\AntdUI
#>
[CmdletBinding()]
param(
    [string]$AntdUIDir = "",
    [string]$SkillDir = "",
    [switch]$Clean = $true
)

$ErrorActionPreference = "Stop"
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
if (-not $SkillDir) { $SkillDir = Split-Path -Parent $scriptDir }

$projectFile = "src/AntdUI/AntdUI.csproj"                       # read for <Version> / <TargetFrameworks>
$sourceDirs  = @("src/AntdUI/Controls", "src/AntdUI/Forms")     # scanned for public classes
$docDirRel   = "doc/wiki/zh"                                    # official wiki used for doc links
$apiDirRel   = "references/api"                                 # output: one file per class
$indexFile   = "references/control-index.md"                    # output: table of contents

if (-not $AntdUIDir) {
    $repoRoot = (Resolve-Path (Join-Path $SkillDir "../../..")).Path
    $candidates = @((Join-Path $repoRoot "AntdUI"), (Join-Path $SkillDir "../../AntdUI"))
    $AntdUIDir = ($candidates | Where-Object { Test-Path -LiteralPath (Join-Path $_ $projectFile) } | Select-Object -First 1)
    if (-not $AntdUIDir) {
        throw "AntdUI source not found. Run 'git submodule update --init' in the Skill repository, or pass -AntdUIDir <path to an AntdUI checkout>."
    }
}
$AntdUIDir = (Resolve-Path $AntdUIDir).Path.TrimEnd('\', '/')
if (-not (Test-Path -LiteralPath (Join-Path $AntdUIDir $projectFile))) { throw "Not an AntdUI checkout: $AntdUIDir" }

$utf8 = New-Object System.Text.UTF8Encoding $false
$bt = [string][char]96   # markdown inline-code delimiter; backtick is the PowerShell escape char so it is never typed literally

function Write-Utf8([string]$path, [string]$text) {
    $dir = Split-Path -Parent $path
    if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
    [System.IO.File]::WriteAllText($path, $text, $utf8)
}

# ---------- 1. version / frameworks / commit ----------
$csproj = Join-Path $AntdUIDir $projectFile
$csprojText = [System.IO.File]::ReadAllText($csproj, [System.Text.Encoding]::UTF8)
$version = "unknown"
if ($csprojText -match '<Version>\s*([^<]+?)\s*</Version>') { $version = $Matches[1] }
$tfms = @()
if ($csprojText -match '<TargetFrameworks>\s*([^<]+?)\s*</TargetFrameworks>') {
    $tfms = $Matches[1] -split ';' | Where-Object { $_ } | ForEach-Object { $_.Trim() }
}
$commit = ""
try { $commit = (git -C $AntdUIDir rev-parse --short HEAD 2>$null | Out-String).Trim() } catch { $commit = "" }
if ($commit -and $commit.Length -gt 12) { $commit = $commit.Substring(0, 12) }

# ---------- 2. regexes ----------
# Attribute lines are matched as whole lines ("[...]" possibly with nested "))]"), one per line.
# Attribute / doc-comment lines are matched as whole lines (each iteration carries its own indent and ends at a newline,
# which keeps the pattern unambiguous and avoids backtracking blow-ups on large files).
$rxClass = [regex]'(?m)^(?<indent>[ \t]*)(?<doc>(?:[ \t]*///[^\r\n]*\r?\n)+)?[ \t]*(?<attrs>(?:[ \t]*\[[^\r\n]*\][ \t]*\r?\n)+)?[ \t]*public[ \t]+(?:(?:sealed|abstract|partial|static)[ \t]+)*class[ \t]+(?<name>\w+)[ \t]*(?::[ \t]*(?<bases>[^\{]*?))?[ \t]*(?:\r?\n[ \t]*)?\{'
$rxProp  = [regex]'(?m)^[ \t]*(?<doc>(?:[ \t]*///[^\r\n]*\r?\n)+)?[ \t]*(?<attrs>(?:[ \t]*\[[^\r\n]*\][ \t]*\r?\n)+)?[ \t]*public[ \t]+(?:(?:new|virtual|override|static)[ \t]+)*(?<type>[\w\.\?<>\[\], ]+?)[ \t]+(?<name>\w+)[ \t]*(?:\{|=>|\r?$)'
$rxDesc  = [regex]'Description\("((?:[^"\\]|\\.)*)"\)'
$rxDef   = [regex]'DefaultValue\(([^()]*(?:\([^()]*\)[^()]*)*)\)'
$rxObs   = [regex]'\[Obsolete'

function Get-Summary([string]$docBlock) {
    # Flatten "/// <summary>..." XML doc comments into one plain line (first paragraph).
    if (-not $docBlock) { return "" }
    $parts = @()
    foreach ($line in ($docBlock -split '\r?\n')) {
        $l = ($line -replace '^\s*///\s?', '')
        $l = ($l -replace '</?summary>', '').Trim()
        if (-not $l) { continue }
        if ($l -match '^</?(param|returns|remarks|value|exception|inheritdoc|see|example|para)\b') { continue }
        $parts += $l
    }
    $s = (($parts -join ' ') -replace '\s+', ' ').Trim()
    $s = ($s -replace '<[^>]+>', '').Trim()   # drop inline XML tags such as <see cref="..."/>
    if ($s.Length -gt 160) { $s = $s.Substring(0, 160) + '...' }
    return $s
}

$docDir = Join-Path $AntdUIDir $docDirRel
$classes = New-Object System.Collections.Generic.List[object]

foreach ($rel in $sourceDirs) {
    $dir = Join-Path $AntdUIDir $rel
    if (-not (Test-Path -LiteralPath $dir)) { Write-Warning "Missing source dir: $dir"; continue }
    $files = Get-ChildItem -LiteralPath $dir -Recurse -Filter *.cs -File |
        Where-Object { $_.FullName -notmatch '[\\/](obj|bin)[\\/]' } | Sort-Object FullName
    foreach ($f in $files) {
        $text = [System.IO.File]::ReadAllText($f.FullName, [System.Text.Encoding]::UTF8)
        $decls = @()
        foreach ($m in $rxClass.Matches($text)) {
            $ws = $m.Groups['indent'].Value
            $depth = ($ws -replace "`t", "    ").Length / 4
            $decls += [pscustomobject]@{ Index = $m.Index; Name = $m.Groups['name'].Value; Bases = $m.Groups['bases'].Value; Attrs = $m.Groups['attrs'].Value; Doc = $m.Groups['doc'].Value; Depth = [int][math]::Floor($depth); Props = (New-Object System.Collections.Generic.List[object]) }
        }
        if ($decls.Count -eq 0) { continue }
        foreach ($p in $rxProp.Matches($text)) {
            $owner = $null
            for ($i = $decls.Count - 1; $i -ge 0; $i--) { if ($decls[$i].Index -lt $p.Index) { $owner = $decls[$i]; break } }
            if (-not $owner) { continue }
            $attrs = $p.Groups['attrs'].Value
            $docLine = $p.Groups['doc'].Value
            if ($attrs -notmatch 'Description\(' -and -not $docLine) { continue }   # keep properties that carry [Description] or a /// summary
            $d = $rxDesc.Match($attrs)
            $def = $rxDef.Match($attrs)
            $descText = ""
            if ($d.Success) { $descText = $d.Groups[1].Value } else { $descText = Get-Summary $docLine }
            if (-not $descText) { continue }
            $owner.Props.Add([pscustomobject]@{
                Name    = $p.Groups['name'].Value
                Type    = ($p.Groups['type'].Value -replace '\s+', ' ').Trim()
                Desc    = $descText
                Default = $(if ($def.Success) { $def.Groups[1].Value.Trim() } else { "" })
                Obsolete = $rxObs.IsMatch($attrs)
            })
        }
        $topName = ""
        foreach ($d in $decls) {
            if ($d.Depth -le 1) { $topName = $d.Name }
            $cd = $rxDesc.Match($d.Attrs)
            $classDesc = ""
            if ($cd.Success) { $classDesc = $cd.Groups[1].Value } else { $classDesc = Get-Summary $d.Doc }
            if (-not $classDesc -and $d.Props.Count -eq 0) { continue }
            $isControl = $d.Bases -match '\bIControl\b'
            $isForm = ($d.Bases -match '\b(BaseForm|Window|BorderlessForm|ILayeredForm|ILayeredFormOpacity|ILayeredFormOpacityDown|ILayeredShadowForm|ILayeredShadowFormOpacity)\b') -or ($rel -match '/Forms$')
            $isToolbox = $d.Attrs -match 'ToolboxItem\(true\)'
            $classes.Add([pscustomobject]@{
                Name = $d.Name; FullName = $(if ($d.Depth -ge 2 -and $topName) { "$topName.$($d.Name)" } else { $d.Name })
                Outer = $(if ($d.Depth -ge 2) { $topName } else { "" })
                Desc = $classDesc; Bases = ($d.Bases -replace '\s+', ' ').Trim(); Toolbox = $isToolbox
                Kind = $(if ($isControl) { "control" } elseif ($isForm) { "form" } else { "other" })
                Props = $d.Props; File = $f.FullName.Substring($AntdUIDir.Length + 1).Replace('\', '/')
            })
        }
    }
}

# ---------- 3. per-class api files ----------
$apiDir = Join-Path $SkillDir $apiDirRel
if (-not (Test-Path -LiteralPath $apiDir)) { New-Item -ItemType Directory -Path $apiDir -Force | Out-Null }
$generated = New-Object System.Collections.Generic.List[string]
$seen = @{}

foreach ($c in ($classes | Sort-Object FullName)) {
    $fileName = $c.FullName
    if ($seen.ContainsKey($fileName)) { $n = 2; while ($seen.ContainsKey("$fileName-$n")) { $n++ }; $fileName = "$fileName-$n" }
    $seen[$fileName] = $true
    $generated.Add("$fileName.md")
    $docLink = ""
    if (-not $c.Outer) {
        foreach ($sub in @("Control", "Form")) {
            $candidate = Join-Path $docDir "$sub/$($c.Name).md"
            if (Test-Path -LiteralPath $candidate) { $docLink = "../official/$sub/$($c.Name).md"; break }
        }
    }
    $sb = New-Object System.Text.StringBuilder
    [void]$sb.AppendLine("# $($c.FullName)")
    [void]$sb.AppendLine()
    [void]$sb.AppendLine("> Auto-generated from $bt$($c.File)$bt (AntdUI $version). Do not edit by hand; rerun scripts/Build-ControlIndex.ps1.")
    if ($c.Desc) { [void]$sb.AppendLine("> $($c.Desc)") }
    [void]$sb.AppendLine()
    [void]$sb.AppendLine("| | |")
    [void]$sb.AppendLine("|:---|:---|")
    if ($c.Outer) { [void]$sb.AppendLine("| Nested in | $bt$($c.Outer)$bt |") }
    [void]$sb.AppendLine("| Kind | $($c.Kind)$(if ($c.Toolbox) { ' (toolbox)' }) |")
    $basesMd = "-"; if ($c.Bases) { $basesMd = "$bt$($c.Bases)$bt" }
    [void]$sb.AppendLine("| Base / implements | $basesMd |")
    [void]$sb.AppendLine("| Source | $bt$($c.File)$bt |")
    if ($docLink) { [void]$sb.AppendLine("| Official doc | [$($c.Name).md]($docLink) |") }
    [void]$sb.AppendLine("| Described properties | $($c.Props.Count) |")
    [void]$sb.AppendLine()
    if ($c.Props.Count -gt 0) {
        [void]$sb.AppendLine("## Properties")
        [void]$sb.AppendLine()
        [void]$sb.AppendLine("| Property | Type | Description | Default |")
        [void]$sb.AppendLine("|:---|:---|:---|:---|")
        foreach ($p in $c.Props) {
            $t = $p.Type; $dn = ""
            if ($p.Default) { $dn = "$bt$($p.Default)$bt" }
            if ($p.Obsolete) { $t = "~~$t~~ *(obsolete)*" }
            $pd = $p.Desc -replace '\|', '\|'
            [void]$sb.AppendLine("| $bt$($p.Name)$bt | $bt$t$bt | $pd | $dn |")
        }
    }
    else {
        [void]$sb.AppendLine("_No properties with [Description] were found on this class (it may be a container, event-args type, or nested helper). See the source file._")
    }
    Write-Utf8 (Join-Path $apiDir "$fileName.md") $sb.ToString()
}

if ($Clean) {
    Get-ChildItem -LiteralPath $apiDir -Filter *.md -File | Where-Object { $generated -notcontains $_.Name } | ForEach-Object {
        Write-Verbose "Removing stale $($_.Name)"; Remove-Item -LiteralPath $_.FullName -Force
    }
}

# ---------- 4. index ----------
$controls = @($classes | Where-Object Kind -eq 'control' | Sort-Object Name)
$forms    = @($classes | Where-Object Kind -eq 'form' | Sort-Object Name)
$others   = @($classes | Where-Object Kind -eq 'other' | Sort-Object Name)
$withDoc = @($classes | Where-Object { (Test-Path -LiteralPath (Join-Path $docDir "Control/$($_.Name).md")) -or (Test-Path -LiteralPath (Join-Path $docDir "Form/$($_.Name).md")) })

function Row($c) {
    $doc = ""
    if (-not $c.Outer) {
        if (Test-Path -LiteralPath (Join-Path $docDir "Control/$($c.Name).md")) { $doc = "[doc](official/Control/$($c.Name).md)" }
        elseif (Test-Path -LiteralPath (Join-Path $docDir "Form/$($c.Name).md")) { $doc = "[doc](official/Form/$($c.Name).md)" }
    }
    $tb = $(if ($c.Toolbox) { "yes" } else { "" })
    $desc = $c.Desc; if ($desc -eq $c.Name) { $desc = "" }; $desc = $desc.Replace('|', '\|')
    return "| [$($c.FullName)](api/$($c.FullName).md) | $desc | $($c.Props.Count) | $tb | $bt$($c.File)$bt | $doc |"
}

$ix = New-Object System.Text.StringBuilder
[void]$ix.AppendLine("# AntdUI API index (auto-generated)")
[void]$ix.AppendLine()
[void]$ix.AppendLine("| | |")
[void]$ix.AppendLine("|:---|:---|")
[void]$ix.AppendLine("| AntdUI version | **$version** |")
[void]$ix.AppendLine("| Target frameworks | $($tfms -join ', ') |")
[void]$ix.AppendLine("| Commit | $bt$commit$bt |")
[void]$ix.AppendLine("| Classes | $($classes.Count) total: $($controls.Count) controls (IControl), $($forms.Count) forms / layered windows, $($others.Count) other public types ($($withDoc.Count) with an official doc page) |")
[void]$ix.AppendLine()
[void]$ix.AppendLine("Read api/<Class>.md for the property table of a class before using it. Kind follows the base list in source; nested types are named Outer.Inner (best effort). The hand-written guides under references/ were last revised against AntdUI 2.4.x-2.5.x; when they disagree with this index or official/, the repository wins.")
[void]$ix.AppendLine()
[void]$ix.AppendLine("## Controls (IControl)")
[void]$ix.AppendLine()
[void]$ix.AppendLine("| Class | Description | Props | Toolbox | Source | Doc |")
[void]$ix.AppendLine("|:---|:---|--:|:---:|:---|:---|")
foreach ($c in $controls) { [void]$ix.AppendLine((Row $c)) }
[void]$ix.AppendLine()
[void]$ix.AppendLine("## Forms and layered windows")
[void]$ix.AppendLine()
[void]$ix.AppendLine("| Class | Description | Props | Toolbox | Source | Doc |")
[void]$ix.AppendLine("|:---|:---|--:|:---:|:---|:---|")
foreach ($c in $forms) { [void]$ix.AppendLine((Row $c)) }
[void]$ix.AppendLine()
[void]$ix.AppendLine("## Other public types (config objects, items, columns, event args, helpers)")
[void]$ix.AppendLine()
[void]$ix.AppendLine("| Class | Description | Props | Toolbox | Source | Doc |")
[void]$ix.AppendLine("|:---|:---|--:|:---:|:---|:---|")
foreach ($c in $others) { [void]$ix.AppendLine((Row $c)) }
Write-Utf8 (Join-Path $SkillDir $indexFile) $ix.ToString()

Write-Host ("Index: AntdUI {0} | {1} classes ({2} controls, {3} forms, {4} other) -> {5}" -f $version, $classes.Count, $controls.Count, $forms.Count, $others.Count, $indexFile)
