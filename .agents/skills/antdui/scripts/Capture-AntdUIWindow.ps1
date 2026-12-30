<#
.SYNOPSIS
    启动目标 WinForms 程序，等界面稳定后抓图（PrintWindow + 屏幕像素各一张），然后关闭进程。

.DESCRIPTION
    迁移 AntdUI 后用于视觉验证：编译通过的界面不一定画得对，需要实际渲染出来看。
    - PrintWindow 抓整个窗口（含标题栏），但抓不到 AntdUI 的分层窗口（Modal/下拉浮层）。
    - 屏幕像素抓真实所见，但要求窗口在最前。
    两者都会输出，便于对照。窗口句柄会重试等待，避免启动慢时抓空。

.EXAMPLE
    .\Capture-AntdUIWindow.ps1 -Exe ..\bin\Debug\App.exe -Out .\shot.png -WaitSeconds 8

.EXAMPLE
    # 只抓屏幕像素、并保留进程（自己手动操作后再关）
    .\Capture-AntdUIWindow.ps1 -Exe .\App.exe -Out .\shot.png -ScreenOnly -NoKill
#>
param(
    [Parameter(Mandatory = $true)][string]$Exe,
    [Parameter(Mandatory = $true)][string]$Out,
    [int]$WaitSeconds = 6,
    [int]$WindowTimeoutSeconds = 15,
    [switch]$ScreenOnly,
    [switch]$NoKill,
    [switch]$Hide
)

Add-Type -AssemblyName System.Drawing
Add-Type -Namespace AntdUICapture -Name Win -MemberDefinition @'
[DllImport("user32.dll")] public static extern bool PrintWindow(IntPtr hWnd, IntPtr hdcBlt, uint nFlags);
[DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr hWnd, out RECT lpRect);
[DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr hWnd);
[StructLayout(LayoutKind.Sequential)] public struct RECT { public int Left; public int Top; public int Right; public int Bottom; }
'@

function Get-WindowRect([IntPtr]$handle) {
    $rect = New-Object AntdUICapture.Win+RECT
    [void][AntdUICapture.Win]::GetWindowRect($handle, [ref]$rect)
    return $rect
}

$exePath = (Resolve-Path -LiteralPath $Exe).Path
$startArgs = @{ FilePath = $exePath; PassThru = $true }
if ($Hide) { $startArgs['WindowStyle'] = 'Hidden' }
$process = Start-Process @startArgs

# 等主窗口出现（有句柄且窗口大小有效）
$handle = [IntPtr]::Zero
$deadline = (Get-Date).AddSeconds($WindowTimeoutSeconds)
while ((Get-Date) -lt $deadline) {
    Start-Sleep -Milliseconds 400
    $process.Refresh()
    if ($process.HasExited) { Write-Output ('EXITED code=' + $process.ExitCode); exit 1 }
    if ($process.MainWindowHandle -ne [IntPtr]::Zero) {
        $probe = Get-WindowRect $process.MainWindowHandle
        if (($probe.Right - $probe.Left) -gt 0 -and ($probe.Bottom - $probe.Top) -gt 0) {
            $handle = $process.MainWindowHandle
            break
        }
    }
}

if ($handle -eq [IntPtr]::Zero) {
    Write-Output 'NO_WINDOW_HANDLE（窗口没出现，可能弹了模态框或启动失败）'
    if (-not $NoKill -and -not $process.HasExited) { $process.Kill() }
    exit 1
}

# 等界面稳定（后台数据加载 + 重绘）
Start-Sleep -Seconds $WaitSeconds

$rect = Get-WindowRect $handle
$width = $rect.Right - $rect.Left
$height = $rect.Bottom - $rect.Top
Write-Output ("WINDOW {0}x{1}" -f $width, $height)

if (-not $ScreenOnly) {
    try {
        $bmp = New-Object System.Drawing.Bitmap($width, $height)
        $graphics = [System.Drawing.Graphics]::FromImage($bmp)
        $hdc = $graphics.GetHdc()
        $ok = [AntdUICapture.Win]::PrintWindow($handle, $hdc, 2)
        $graphics.ReleaseHdc($hdc)
        $graphics.Dispose()
        $bmp.Save($Out, [System.Drawing.Imaging.ImageFormat]::Png)
        $bmp.Dispose()
        Write-Output ("PRINTWINDOW={0} -> {1}" -f $ok, $Out)
    } catch {
        Write-Output ('PRINTWINDOW_FAILED: ' + $_.Exception.Message)
    }
}

# 屏幕像素一张（所见即所得，能抓到分层窗口/模态）
try {
    [void][AntdUICapture.Win]::SetForegroundWindow($handle)
    Start-Sleep -Milliseconds 800
    $rect2 = Get-WindowRect $handle
    $bmp2 = New-Object System.Drawing.Bitmap(($rect2.Right - $rect2.Left), ($rect2.Bottom - $rect2.Top))
    $graphics2 = [System.Drawing.Graphics]::FromImage($bmp2)
    $graphics2.CopyFromScreen($rect2.Left, $rect2.Top, 0, 0, $bmp2.Size)
    $graphics2.Dispose()
    $screenOut = [System.IO.Path]::ChangeExtension($Out, $null) + '-screen.png'
    $bmp2.Save($screenOut, [System.Drawing.Imaging.ImageFormat]::Png)
    $bmp2.Dispose()
    Write-Output ('SCREEN -> ' + $screenOut)
} catch {
    Write-Output ('SCREEN_FAILED: ' + $_.Exception.Message)
}

if (-not $NoKill -and -not $process.HasExited) {
    $process.Kill()
    Write-Output 'KILLED'
}
