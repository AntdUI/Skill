<#
.SYNOPSIS
    扫描 .NET WinForms 项目，列出原生控件使用情况并给出 AntdUI 迁移建议。

.DESCRIPTION
    迁移 AntdUI 之前的侦察步骤。只读扫描 .cs 文件，统计 System.Windows.Forms 原生控件、
    高风险调用（MessageBox / DataGridView / TreeView 等）以及已经使用 AntdUI 的位置，
    输出可直接当作迁移清单使用的报告。

.PARAMETER Path
    解决方案目录、项目目录、.csproj 或 .sln 路径。

.PARAMETER Format
    输出格式：Markdown（默认）、Text、Csv。

.PARAMETER OutputFile
    可选。把报告写到指定文件，同时仍输出到控制台。

.PARAMETER IncludeGenerated
    同时扫描 obj/bin 等目录（默认排除）。

.EXAMPLE
    ./Scan-WinFormsToAntdUI.ps1 -Path C:\src\MyApp

.EXAMPLE
    ./Scan-WinFormsToAntdUI.ps1 -Path C:\src\MyApp\MyApp.csproj -Format Csv -OutputFile report.csv
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true, Position = 0)]
    [string]$Path,

    [ValidateSet('Markdown', 'Text', 'Csv')]
    [string]$Format = 'Markdown',

    [string]$OutputFile,

    [switch]$IncludeGenerated
)

$ErrorActionPreference = 'Stop'

# 原生控件 -> 建议的 AntdUI 目标 + 备注
$Map = [ordered]@{
    'Button'              = @('AntdUI.Button', 'Click 同名；补 Type/Shape/IconSvg')
    'Label'               = @('AntdUI.Label', 'TextAlign 默认 MiddleLeft；AutoSize 默认 false')
    'LinkLabel'           = @('AntdUI.HyperlinkLabel', '')
    'TextBox'             = @('AntdUI.Input', 'Multiline/PlaceholderText/PasswordChar 都在')
    'MaskedTextBox'       = @('AntdUI.Input + VerifyChar', '用 VerifyChar/VerifyKeyboard 做输入拦截')
    'RichTextBox'         = @('（无对应）', '富文本保留原生；纯多行用 Input.Multiline')
    'ComboBox'            = @('AntdUI.Select', 'Items 用 SelectItem；事件参数变为 int/object')
    'CheckBox'            = @('AntdUI.Checkbox', 'CheckedChanged 参数是 BoolEventArgs，取 e.Value')
    'RadioButton'         = @('AntdUI.Radio', '同一父容器内自动互斥')
    'CheckedListBox'      = @('AntdUI.SelectMultiple / Table+ColumnCheck', '无 1:1 对应')
    'ListBox'             = @('AntdUI.Table / VirtualPanel', '无 ListBox 等价物')
    'NumericUpDown'       = @('AntdUI.InputNumber', 'Value 是 decimal')
    'DomainUpDown'        = @('AntdUI.InputNumber / Select', '')
    'DateTimePicker'      = @('AntdUI.DatePicker / DatePickerRange / TimePicker', 'Value 变为 DateTime?/DateTime[]?/TimeSpan?')
    'MonthCalendar'       = @('AntdUI.Calendar / DatePicker', '')
    'ProgressBar'         = @('AntdUI.Progress', 'Value 由 0-100 变为 0F-1F')
    'TrackBar'            = @('AntdUI.Slider / SliderRange', 'Value 是 int')
    'TabControl'          = @('AntdUI.Tabs', 'Pages.Add(new TabPage{Text=...})')
    'SplitContainer'      = @('AntdUI.Splitter', '继承自 SplitContainer，属性兼容')
    'DataGridView'        = @('AntdUI.Table', '大改：对象+列定义模型，见 table-migration.md')
    'ListView'            = @('AntdUI.Table / VirtualPanel', 'Details 视图最直接')
    'TreeView'            = @('AntdUI.Tree', 'Items 是 TreeItem[]，不是 Nodes')
    'MenuStrip'           = @('AntdUI.Menu / PageHeader', '水平模式或页头')
    'StatusStrip'         = @('AntdUI.Panel + Label', '无对应类')
    'ToolStrip'           = @('AntdUI.Button + StackPanel/FlowPanel', '无对应类')
    'ContextMenuStrip'    = @('AntdUI.ContextMenuStrip（静态 API）', 'ContextMenuStrip.open(control, call, items)')
    'ToolTip'             = @('AntdUI.Tooltip / TooltipComponent', 'open() 是立即弹出，不是悬停')
    'ErrorProvider'       = @('AntdUI.Input.Status = TType.Error', '校验态内建')
    'ColorDialog'         = @('AntdUI.ColorPicker', '')
    'FontDialog'          = @('（无对应）', '保留原生')
    'FolderBrowserDialog' = @('AntdUI.FolderBrowserDialog', '同名冲突，注意全限定名')
    'OpenFileDialog'      = @('（无对应）', '保留原生；上传用 UploadDragger')
    'SaveFileDialog'      = @('（无对应）', '保留原生')
    'Panel'               = @('AntdUI.Panel', '支持 Radius/Border/Shadow')
    'GroupBox'            = @('AntdUI.Panel + Divider/Label', '无 GroupBox 等价物')
    'FlowLayoutPanel'     = @('AntdUI.FlowPanel', 'Align 用 TAlignFlow，Gap 是 int')
    'TableLayoutPanel'    = @('System.Windows.Forms.TableLayoutPanel 或 AntdUI.GridPanel', '')
    'PictureBox'          = @('AntdUI.Avatar / Preview / Panel.BackgroundImage', '按用途选')
    'WebBrowser'          = @('（无对应）', '保留原生')
    'PropertyGrid'        = @('（无对应）', '保留原生')
    'UserControl'         = @('（保留）', '内部控件逐个替换')
}

# 需要单独提醒的高风险调用
$Risky = [ordered]@{
    'MessageBox\.Show'              = @('AntdUI.Modal.open / Message.*', '需要返回值时必须用 Modal')
    'Application\.Run'              = @('（保留）', '在 Program.cs 里补 AntdUI.Config 初始化')
    'AutoScaleMode'                 = @('（删除）', 'DPI 适配要求移除 AutoScaleMode/AutoScaleDimensions')
    'this\.(?:ControlBox|MaximizeBox|MinimizeBox|FormBorderStyle)\s*='        = @('AntdUI.Window / BorderlessForm + PageHeader', '窗体级标题栏设置：改用无边框窗体，标题与窗口按钮迁到 PageHeader')
    '(?<![\w.])(?:ControlBox|MaximizeBox|MinimizeBox|FormBorderStyle)\s*='   = @('AntdUI.Window / BorderlessForm + PageHeader', '窗体级标题栏设置：改用无边框窗体，标题与窗口按钮迁到 PageHeader')
    'System\.Windows\.Forms\.Timer' = @('（保留）', 'AntdUI 不替换 Timer')
}

# ---------- 解析输入路径 ----------
$resolved = (Resolve-Path -LiteralPath $Path).Path

if (Test-Path -LiteralPath $resolved -PathType Leaf) {
    $root = Split-Path -Parent $resolved
    Write-Verbose "输入是文件，改用所在目录：$root"
}
else {
    $root = $resolved
}

if (-not (Test-Path -LiteralPath $root -PathType Container)) {
    throw "找不到目录：$root"
}

$excludePattern = '\\(bin|obj|packages|\.vs|\.git|node_modules|TestResults)\\|\\Reference Assemblies\\'

$files = Get-ChildItem -LiteralPath $root -Recurse -File -Filter *.cs |
    Where-Object {
        if ($IncludeGenerated) { return $true }
        return ($_.FullName -notmatch $excludePattern)
    }

if (-not $files -or $files.Count -eq 0) {
    throw "在 $root 下没有找到 .cs 文件。"
}

Write-Verbose "扫描 $($files.Count) 个 .cs 文件"

$fq = 'new\s+System\.Windows\.Forms\.(?<t>[A-Za-z_][A-Za-z0-9_]*)'
$short = 'new\s+(?<ns>AntdUI\.)?(?<t>[A-Za-z_][A-Za-z0-9_]*)\b'
$decl = 'private\s+System\.Windows\.Forms\.(?<t>[A-Za-z_][A-Za-z0-9_]*)\s+'

$native = @{}     # type -> @{ Count; Files = HashSet }
$antd = @{}
$riskyHits = @{}
$filesWithNative = New-Object 'System.Collections.Generic.HashSet[string]'
$filesWithAntd = New-Object 'System.Collections.Generic.HashSet[string]'

foreach ($file in $files) {
    $text = Get-Content -LiteralPath $file.FullName -Raw
    if ([string]::IsNullOrWhiteSpace($text)) { continue }

    $rel = $file.FullName.Substring($root.Length).TrimStart('\', '/')

    if ($text -match 'AntdUI') { [void]$filesWithAntd.Add($rel) }

    $foundNative = $false
    foreach ($m in [regex]::Matches($text, $fq)) {
        $t = $m.Groups['t'].Value
        if (-not $Map.Contains($t)) { continue }
        $foundNative = $true
        if (-not $native.ContainsKey($t)) { $native[$t] = @{ Count = 0; Files = New-Object 'System.Collections.Generic.HashSet[string]' } }
        $native[$t].Count++
        [void]$native[$t].Files.Add($rel)
    }

    foreach ($m in [regex]::Matches($text, $short)) {
        $isAntd = $m.Groups['ns'].Success
        $t = $m.Groups['t'].Value
        if ($isAntd) {
            if (-not $antd.ContainsKey($t)) { $antd[$t] = @{ Count = 0; Files = New-Object 'System.Collections.Generic.HashSet[string]' } }
            $antd[$t].Count++
            [void]$antd[$t].Files.Add($rel)
            continue
        }
        if (-not $Map.Contains($t)) { continue }
        $foundNative = $true
        if (-not $native.ContainsKey($t)) { $native[$t] = @{ Count = 0; Files = New-Object 'System.Collections.Generic.HashSet[string]' } }
        $native[$t].Count++
        [void]$native[$t].Files.Add($rel)
    }

    foreach ($m in [regex]::Matches($text, $decl)) {
        $t = $m.Groups['t'].Value
        if (-not $Map.Contains($t)) { continue }
        if ($native.ContainsKey($t)) { continue }   # 已有 new 记录，避免重复计数
        $foundNative = $true
        $native[$t] = @{ Count = 1; Files = (New-Object 'System.Collections.Generic.HashSet[string]') }
        [void]$native[$t].Files.Add($rel)
    }

    foreach ($key in $Risky.Keys) {
        $count = ([regex]::Matches($text, $key)).Count
        if ($count -gt 0) {
            if (-not $riskyHits.ContainsKey($key)) { $riskyHits[$key] = @{ Count = 0; Files = New-Object 'System.Collections.Generic.HashSet[string]' } }
            $riskyHits[$key].Count += $count
            [void]$riskyHits[$key].Files.Add($rel)
        }
    }

    if ($foundNative) { [void]$filesWithNative.Add($rel) }
}

# ---------- 生成报告 ----------
$label = @{
    'MessageBox\.Show'              = 'MessageBox.Show'
    'Application\.Run'              = 'Application.Run'
    'AutoScaleMode'                 = 'AutoScaleMode'
    'this\.(?:ControlBox|MaximizeBox|MinimizeBox|FormBorderStyle)\s*='        = 'this.ControlBox/MaximizeBox/MinimizeBox/FormBorderStyle ='
    '(?<![\w.])(?:ControlBox|MaximizeBox|MinimizeBox|FormBorderStyle)\s*='   = 'ControlBox/MaximizeBox/MinimizeBox/FormBorderStyle ='
    'System\.Windows\.Forms\.Timer' = 'System.Windows.Forms.Timer'
}

$lines = New-Object 'System.Collections.Generic.List[string]'

if ($Format -eq 'Markdown') {
    $lines.Add('# WinForms → AntdUI 迁移扫描报告')
    $lines.Add('')
    $lines.Add("- 扫描目录：``$root``")
    $lines.Add("- .cs 文件：$($files.Count) 个")
    $lines.Add("- 含原生控件的文件：$($filesWithNative.Count) 个")
    $lines.Add("- 已含 AntdUI 的文件：$($filesWithAntd.Count) 个")
    $lines.Add('')

    $lines.Add('## 原生控件清单（按出现次数排序）')
    $lines.Add('')
    if ($native.Count -eq 0) {
        $lines.Add('没有发现需要迁移的原生控件。')
    }
    else {
        $lines.Add('| 原生控件 | 次数 | 文件数 | 建议替换 | 备注 | 代表文件 |')
        $lines.Add('|---|---|---|---|---|---|')
        foreach ($entry in ($native.GetEnumerator() | Sort-Object { -$_.Value.Count })) {
            $t = $entry.Key
            $info = $Map[$t]
            $fileList = @($entry.Value.Files)
            $sample = if ($fileList.Count -gt 0) { $fileList[0] } else { '' }
            $lines.Add("| $t | $($entry.Value.Count) | $($fileList.Count) | $($info[0]) | $($info[1]) | $sample |")
        }
    }
    $lines.Add('')

    $lines.Add('## 高风险 / 需要额外处理的调用')
    $lines.Add('')
    if ($riskyHits.Count -eq 0) {
        $lines.Add('未发现。')
    }
    else {
        $lines.Add('| 调用 | 次数 | 处理建议 | 说明 | 代表文件 |')
        $lines.Add('|---|---|---|---|---|')
        foreach ($entry in ($riskyHits.GetEnumerator() | Sort-Object { -$_.Value.Count })) {
            $k = $entry.Key
            $info = $Risky[$k]
            $fileList = @($entry.Value.Files)
            $sample = if ($fileList.Count -gt 0) { $fileList[0] } else { '' }
            $lines.Add("| $($label[$k]) | $($entry.Value.Count) | $($info[0]) | $($info[1]) | $sample |")
        }
    }
    $lines.Add('')

    $lines.Add('## 已在使用的 AntdUI 控件')
    $lines.Add('')
    if ($antd.Count -eq 0) {
        $lines.Add('该项目尚未使用 AntdUI。')
    }
    else {
        $lines.Add('| AntdUI 控件 | 次数 | 文件数 |')
        $lines.Add('|---|---|---|')
        foreach ($entry in ($antd.GetEnumerator() | Sort-Object { -$_.Value.Count })) {
            $lines.Add("| $($entry.Key) | $($entry.Value.Count) | $(@($entry.Value.Files).Count) |")
        }
    }
    $lines.Add('')

    $lines.Add('## 建议迁移顺序')
    $lines.Add('')
    $order = @(
        '1. Program.cs / csproj：引 NuGet，补 Config 初始化与 HighDpiMode。',
        '2. 窗体基类：Form → AntdUI.Window / BorderlessForm（要保留系统标题栏时用 BaseForm）。',
        '3. 标题栏：顶部加 AntdUI.PageHeader（ShowButton = true），承接原标题与最小化/最大化/关闭按钮。',
        '4. 容器：Panel / FlowLayoutPanel / SplitContainer / TabControl。',
        '5. 基础控件：Button / Label / TextBox / CheckBox / RadioButton / ComboBox。',
        '6. 数据显示：DataGridView / ListView / TreeView（改动最大，单独一轮）。',
        '7. 弹窗与提示：MessageBox / ToolTip / ContextMenuStrip。',
        '8. 收尾：主题、DPI、深色模式、交互回归。'
    )
    foreach ($o in $order) { $lines.Add($o) }
}
elseif ($Format -eq 'Csv') {
    $lines.Add('原生控件,次数,文件数,建议替换,备注,代表文件')
    foreach ($entry in ($native.GetEnumerator() | Sort-Object { -$_.Value.Count })) {
        $t = $entry.Key
        $info = $Map[$t]
        $fileList = @($entry.Value.Files)
        $sample = if ($fileList.Count -gt 0) { $fileList[0] } else { '' }
        $lines.Add(('{0},{1},{2},"{3}","{4}","{5}"' -f $t, $entry.Value.Count, $fileList.Count, $info[0], $info[1], $sample))
    }
}
else {
    $lines.Add("扫描目录: $root")
    $lines.Add(".cs 文件: $($files.Count)，含原生控件: $($filesWithNative.Count)，已含 AntdUI: $($filesWithAntd.Count)")
    $lines.Add('')
    $lines.Add('原生控件                次数  文件数  建议替换')
    $lines.Add('--------------------  ----  ------  --------------------------------------------')
    foreach ($entry in ($native.GetEnumerator() | Sort-Object { -$_.Value.Count })) {
        $info = $Map[$entry.Key]
        $lines.Add(('{0,-20}  {1,4}  {2,6}  {3}' -f $entry.Key, $entry.Value.Count, @($entry.Value.Files).Count, $info[0]))
    }
    if ($riskyHits.Count -gt 0) {
        $lines.Add('')
        $lines.Add('高风险调用:')
        foreach ($entry in ($riskyHits.GetEnumerator() | Sort-Object { -$_.Value.Count })) {
            $lines.Add(('{0,-32}  {1,4}  {2}' -f $label[$entry.Key], $entry.Value.Count, $Risky[$entry.Key][0]))
        }
    }
}

$report = $lines -join [Environment]::NewLine
$report

if ($OutputFile) {
    $report | Set-Content -LiteralPath $OutputFile -Encoding UTF8
    Write-Host "报告已写入：$OutputFile"
}
