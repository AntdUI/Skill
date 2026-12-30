> 本文档一次性合并自社区 Skill [mojjiloel/antdui-migration-skill](https://github.com/mojjiloel/antdui-migration-skill)（Apache-2.0，编写基线 AntdUI 2.4.x），已并入本 Skill，不再与上游同步。成员名、事件签名以 [control-index.md](../control-index.md)、[api/](../api/)、[official/](../official/) 为准。

# 迁移后怎么验证（Windows 桌面程序）

界面迁移"看不见就没法断言"，所以验证分三层走：**编译 → 启动抓图 → 交互回归**。前两层可以全自动，第三层至少要把清单过一遍并留下截图。

## 1. 编译

```powershell
# SDK 风格项目
dotnet build .\App.csproj -c Debug

# 老式 csproj（packages.config + HintPath）
& 'C:\Program Files (x86)\Microsoft Visual Studio\18\BuildTools\MSBuild\Current\Bin\MSBuild.exe' `
  .\App.csproj /t:Rebuild /p:Configuration=Debug /v:m /nologo
```

MSBuild 路径可以用 vswhere 找：

```powershell
& 'C:\Program Files (x86)\Microsoft Visual Studio\Installer\vswhere.exe' -latest -products * `
  -requires Microsoft.Component.MSBuild -find 'MSBuild\**\Bin\MSBuild.exe'
```

- `net40` 等老目标框架需要对应版本的 Reference Assemblies（装了 VS 就有；`Program Files (x86)\Reference Assemblies\Microsoft\Framework\.NETFramework` 下能看到 `v4.0`/`v4.8` 即可）。
- 老的 `packages.config` 项目不跑 restore，按 HintPath 引 `..\packages\...` 里的 DLL 就能离线编译。
- 编译通过只说明签名对得上，**不能说明画出来了**，必须继续第 2 步。

## 2. 启动抓图

三种取图方式表现不同，按需要选（脚本里同时抓前两种）：

| 方式 | 说明 | 局限 |
|---|---|---|
| `Control.DrawToBitmap` | 让控件自己画到 Bitmap，最真实地反映自绘结果 | 拿不到系统非客户区；AntdUI 的模态/分层窗口（`Modal`、下拉浮层）不在里面；**对部分 AntdUI 自绘控件会整块空白**（实测 2.4.12）——这时改用控件自己的 `DrawBitmap()`，或退回屏幕抓取 |
| `PrintWindow(hwnd, hdc, 2)` | 抓整个窗口（含标题栏） | 同样抓不到分层窗口；个别场景拿到的是上一次绘制的表面 |
| `Graphics.CopyFromScreen` | 抓真实屏幕像素，所见即所得 | 窗口必须在最前；会被其它窗口/远程桌面干扰 |

> 做**像素统计**（"这块区域是不是深色""有没有墨迹"）时，**必须按 Alpha 过滤**：半透明/抗锯齿像素不滤掉的话，整块区域都会被算成"深色"，断言永远是"通过"的假绿灯。

用 [../scripts/Capture-AntdUIWindow.ps1](../../scripts/Capture-AntdUIWindow.ps1) 一键完成"启动 → 等界面稳定 → 抓图 → 关闭"：

```powershell
.\Capture-AntdUIWindow.ps1 -Exe ..\bin\Debug\App.exe -Out .\shot.png -WaitSeconds 6
```

要点：

- 等界面稳定再抓：数据往往是后台加载的（`BackgroundWorker`/`Task`），要等加载完成、`Invoke` 回来的那次重绘之后。
- 深色/浅色两套都要验证：系统是深色时程序默认就是深色；想验证另一套可以改系统设置，或在探针里直接设 `AntdUI.Config.IsDark`（见第 3 节）。
- 脚本会 `Start-Process` 一个真实窗口并在几秒后 `Kill`，别在用户正在用的机器上反复弹窗。

## 3. 探针程序（probe）

需要"不点鼠标就走到某个界面状态"时，写一个临时探针 exe：**引用已编译出来的主程序集**（EXE 也能直接 `/r:` 引用），在里面构造数据、设状态、抓图。

```powershell
$csc = '<VS>\MSBuild\Current\Bin\Roslyn\csc.exe'
& $csc /target:exe /out:Probe.exe /r:System.dll /r:System.Windows.Forms.dll /r:System.Drawing.dll `
    /r:..\bin\Debug\AntdUI.dll /r:..\bin\Debug\App.exe Probe.cs
```

```csharp
[STAThread]
static void Main()
{
    Application.EnableVisualStyles();
    Application.SetCompatibleTextRenderingDefault(false);
    AntdUIExtensions.InitializeAntdUI();      // 和主程序用同一套初始化

    var form = new App.MainForm { StartPosition = FormStartPosition.Manual, Location = new Point(10, 10) };
    form.Show();
    Pump(1500);                               // 等后台数据加载完

    AntdUI.Config.IsDark = true;              // 想验证哪套主题就切到哪套
    form.Refresh();
    Pump(500);

    using (var bmp = new Bitmap(form.Width, form.Height))
    {
        form.DrawToBitmap(bmp, new Rectangle(0, 0, bmp.Width, bmp.Height));
        bmp.Save("shot.png", ImageFormat.Png);
    }
    Environment.Exit(0);                      // 探针里不要留模态消息循环
}

static void Pump(int ms)                      // 只调一次 DoEvents 往往还没布局完
{
    var end = DateTime.Now.AddMilliseconds(ms);
    while (DateTime.Now < end) { Application.DoEvents(); Thread.Sleep(20); }
}
```

常见用法：

- **反射驱动内部逻辑**：`typeof(MainForm).GetMethod("ShowXxx", BindingFlags.NonPublic | BindingFlags.Instance).Invoke(form, new object[] { ... })`，配合 `BeginInvoke` 打开会阻塞的模态弹窗；参数是私有嵌套类型时用 `GetNestedType(..., BindingFlags.NonPublic)` + `Activator.CreateInstance` 造。
- **等价对照**：怀疑"是不是某个控件画不出来"时，在同一进程里新建一个最小窗体做对照（`new AntdUI.BaseForm()` + 一个 Panel/Label），能快速区分是"进程级主题不对"还是"这个窗体的配置不对"。
- **探针运行目录**：探针 exe 旁边要有主程序的依赖（`AntdUI.dll` 等）。程序里用 `AppDomain.CurrentDomain.BaseDirectory` 读配置的，探针目录下要单独放一份配置文件。

## 4. 交互回归（人工过一遍，留下截图）

- 每个迁移过的窗体：打开、关闭、缩放、移动、最小化/最大化/还原。
- 主题：深色/浅色各截一张，重点看**表格文字与选中行**、标题栏、弹窗、空状态文字。
- 表格：勾选、单选、双击、排序、过滤后重新绑定、空数据文案。
- 表单：输入与校验态、下拉展开与过滤、勾选/单选联动、回车/ESC（`AcceptButton`/`CancelButton`）。
- 弹窗：`Modal` 的确定/取消返回值 `DialogResult` 是否和原 `MessageBox.Show` 的分支一致；`Message`/`Notification` 不阻塞、不吞逻辑。
- 后台任务：加载中按钮禁用/转圈、进度条百分比、完成提示、异常提示（异常必须在 UI 线程弹）。

## 5. 验证本身容易踩的坑

| 现象 | 原因 | 处理 |
|---|---|---|
| 截图里表格有行没字、控件没画完 | 布局或数据还没完成就抓了 | 用 `Pump()` 循环消息，等加载完成后的那次重绘再抓 |
| 模态弹窗在截图里完全看不到 | AntdUI 的模态是独立分层窗口，`PrintWindow`/`DrawToBitmap` 抓不到 | 用 `CopyFromScreen` 抓屏幕像素，并先 `SetForegroundWindow` |
| 抓到的内容和当前状态不一致 | `PrintWindow` 返回的是上一次绘制的表面 | 先 `Invalidate`/`Refresh` 再抓，或改用屏幕像素 |
| 探针跑完进程不退出 | 模态弹窗把线程卡在消息循环里 | 抓完图直接 `Environment.Exit(0)` |
| 探针里读不到配置/数据 | `AppDomain.CurrentDomain.BaseDirectory` 指向探针目录 | 把配置文件放到探针目录，或用绝对路径构造 |
| 截图里开关/动画控件只画了一半 | 两种完全不同的原因：动画还没跑完，或者控件被布局拉伸 | **先看控件树的实际 `Height`**：行高正常就是动画问题，多泵几轮消息；行高异常就是布局问题——这种情况改 `Pump` 次数是白改 |
| 缩略图里某个图标看起来像汉字/乱码/被裁 | 分辨率不足造成的误判 | 先把那块区域裁剪放大 4~8 倍再看，别凭缩略图下结论（曾把 ☰ 图标误判成"标题被裁"，白追三轮） |
| 自检/探针程序跑完了但没有任何输出 | `WinExe` 默认不带控制台 | `AttachConsole(ATTACH_PARENT_PROCESS)` 附着父控制台，同时把结果写一份到文件 |
| 自动化跑到弹窗就卡住不退出 | `AntdUI.Modal.open` 会跑**嵌套消息循环并阻塞调用方** | 自动化里用 `Timer` 定时把它关掉；探针抓完图直接 `Environment.Exit(0)` |

## 6. 把"看起来不对"变成可断言的检查

截图只能**给人看**，回归要靠**断言**。桌面程序同样可以自动化到"每次改动都跑一遍"，关键是别只截图，要把视觉问题翻译成可判定的条件。

**① 布局探针：读真实 `Bounds`，而不是看图。**
实例化主窗体 + 每一个页面（用假会话/假数据，不需要后端），在 `Pump()` 之后读控件树的实际 `Bounds`，断言：

- 标题栏 / 主体 / 状态栏三者不重叠、不越界；
- 导航与页签不交叉；侧栏折叠后宽度确实是预期的窄值（如 64px）；
- 切到 125% DPI 再跑一遍，所有尺寸同步放大；
- 页面里没有子控件超出父容器；
- 每个编辑对话框都能**构造出来**（构造本身不卡死——这条专门用来抓"UI 线程同步等异步"的死锁）。

这套断言比截图可靠得多：它不依赖人眼，而且能在 CI 里跑。

**② 墨迹断言：把"画没画出来"变成像素判断。**
对截图的指定区域判断"是否存在非背景像素"。典型用法：标题栏右侧 150px 区域必须有墨迹 —— 用来保证最小化/最大化/关闭按钮**真的被绘制了**（见 pitfalls 里 `PageHeader.Text` 空串那条）。

**③ 断言必须反向验证。**
写完断言后，**故意把代码改坏一次**（例如把标题改回空串），确认断言确实会 FAIL。没反向验证过的断言很可能恒为真，等于没写。

**④ 落成命令行开关。**
把上面三件事做成主程序的命令行模式（不需要后端的 `--probe`、连真实后端的 `--selftest`、只出图的 `--shot=目录`），各自返回退出码。这样每次改动后跑一遍就是一条命令，结果也能进 CI。

**⑤ 像素取证脚本。**
定位"哪里多了一块/少了一块"时，配套几个小脚本比肉眼翻图快：按坐标取色、找一行/一列里的墨迹区间、求某个区域的包围盒、裁剪并放大。
