> 本文档一次性合并自社区 Skill [mojjiloel/antdui-migration-skill](https://github.com/mojjiloel/antdui-migration-skill)（Apache-2.0，编写基线 AntdUI 2.4.x），已并入本 Skill，不再与上游同步。成员名、事件签名以 [control-index.md](../control-index.md)、[api/](../api/)、[official/](../official/) 为准。

# 接入 AntdUI

这一层只做一次，做完再开始逐控件替换。目标是让项目能引用 AntdUI、有全局主题与 DPI 基线、窗体基类正确。

## 1. 安装

```powershell
dotnet add package AntdUI          # SDK 风格项目
# 或 Visual Studio 包管理器控制台
Install-Package AntdUI
```

- `AntdUI` 支持 `net40` / `net46` / `net48` / `net6.0-windows` / `net8.0-windows` / `net9.0-windows` / `net10.0-windows`。老项目（packages.config）用 VS 的 NuGet 界面安装，控件才会进工具箱。
- 没有网络、或不想改 NuGet 源时，老项目可以按 `packages.config` 的既有约定直接引本地包（版本与目标框架要对齐，别把 `net48` 的 DLL 塞给 `net40` 项目）：
  ```xml
  <Reference Include="AntdUI, Version=2.2.5.0, Culture=neutral, PublicKeyToken=0e24e5118ea3d6af, processorArchitecture=MSIL">
    <HintPath>..\packages\AntdUI.2.2.5\lib\net40\AntdUI.dll</HintPath>
  </Reference>
  ```
  同时在 `packages.config` 里补一行 `<package id="AntdUI" version="2.2.5" targetFramework="net40" />`。注意 `net40` 目标需要 `System.Design` 引用（AntdUI 的 net40 构建依赖它），否则运行期会缺类型。
- `AntdUI.EmojiFluentFlat` 是可选包，提供 Emoji 与命名图标集合。需要 Emoji 或想用 `IconSvg = "AppleFilled"` 这类名字时再装，并在启动时挂上：
  ```csharp
  AntdUI.SvgDb.Emoji = AntdUI.FluentFlat.Emoji;
  ```
- 工具箱里看不到 AntdUI 控件时：重新生成解决方案 → 重启 VS；仍不行就把 AntdUI 源码包的 `TargetFrameworks` 裁到项目用的那一个框架再生成。

## 2. csproj 关键属性

```xml
<PropertyGroup>
  <UseWindowsForms>true</UseWindowsForms>
  <!-- 需要"100% 缩放设计"时打开；2.2.10+ 已适配 AutoScaleMode.Dpi/Font，可不加 -->
  <ForceDesignerDpiUnaware>true</ForceDesignerDpiUnaware>
</PropertyGroup>
```

## 3. Program.cs 全局初始化

```csharp
[STAThread]
static void Main()
{
    Application.SetHighDpiMode(HighDpiMode.PerMonitorV2);   // 必须在创建任何窗口之前

    // ① 注册明暗两套配色（背景/前景）；这一步只是"注册"，Mode 仍是 Light
    AntdUI.Config.Theme()
        .Light("#ffffff", "#000000")
        .Dark("#000000", "#ffffff")
        .FormBorderColor();

    // ② 先确定当前模式（跟随系统，或固定某一种）
    AntdUI.Config.IsDark = !IsWindowsLightTheme();

    // ③ 再设置品牌色：它按"调用时的模式"生成整套色阶并写进全局色表，
    //    顺序反了会导致深色下选中行/下拉选中项等仍是浅色（详见 5.2）
    AntdUI.Style.SetPrimary(Color.FromArgb(22, 119, 255));

    AntdUI.Config.TextRenderingHighQuality = true;
    AntdUI.Config.TextRenderingHint = System.Drawing.Text.TextRenderingHint.AntiAliasGridFit;
    AntdUI.Config.SetCorrectionTextRendering("Microsoft YaHei UI", "宋体"); // 中文字体垂直居中偏差

    Application.Run(new MainForm());
}
```

> 顺序口诀：**注册配色 → 定模式 → 设品牌色**。而且每次运行中切换主题（`Config.IsDark = …`）之后都要**重新 `Style.SetPrimary(品牌色)`**，否则品牌色阶会停留在上一个模式（5.2 有实测对比与完整代码）。

`Config.Theme()` 返回 `IThemeConfig`，常用方法：`Light(back, fore)`、`Dark(back, fore)`、`Header(PageHeader, light, dark)`、`Button(btn)`（把某个按钮变成主题切换按钮）、`Call(dark => …)` / `CallBefore(...)`、`FormBorderColor()`、`FormBorderColorPrimary()`、`ClearFormBorderColor()`。颜色既能传 `Color` 也能传 `"#1677ff"` / `"fff"` 字符串。

**`Light(...)` / `Dark(...)` 是注册两套配色，不要指望"链式调用的最后一次决定当前模式"。** 实测 2.2.5：`.Light("#fff","#000").Dark("#141414","#fff")` 之后 `Config.Mode` 仍是 `Light`。要按系统主题启动（或固定某个模式），注册完颜色后显式赋值（注意**赋值语句要放在 `SetPrimary` 之前**）：

```csharp
AntdUI.Config.Theme().Light("#ffffff", "#000000").Dark("#141414", "#ffffff");
AntdUI.Config.IsDark = !IsWindowsLightTheme();   // 赋值后调色板与已打开窗体会一起切换
```

主题必须在**任何窗体创建之前**配置好；实测 `Application.EnableVisualStyles()` / `SetCompatibleTextRenderingDefault()` 放在它前面或后面都可以。

## 4. 窗体基类与标题栏

| 原窗体 | 换成 | 适用 |
|---|---|---|
| 想自定义标题栏（**推荐**） | `AntdUI.Window` | 无边框 + 原生窗口特性（DWM 阴影、贴边、Snap），配 `PageHeader` 做标题栏 |
| 想要圆角/GDI 阴影的无边框窗体 | `AntdUI.BorderlessForm` | 无边框 + 自绘阴影、圆角、边框 |
| 保留系统标题栏 | `AntdUI.BaseForm` | 固定尺寸工具窗口、或暂时不改造标题栏时的过渡选择 |

改法：基类声明通常在 `X.cs` 里（老项目也可能写在 `X.Designer.cs`），把

```csharp
public partial class MainForm : Form
```

改成

```csharp
public partial class MainForm : AntdUI.Window
```

要点：

- `BaseForm` 已开启双缓冲并接管主题，`Theme()` 配置后窗体背景/前景会随 `Config.IsDark` 自动切换。
- 只要基类换成 `Window` / `BorderlessForm`，就**必须**同时用 `PageHeader` 补上标题栏，否则窗口会既没有系统标题栏也没有自定义标题栏（见 4.1）。
- `BorderlessForm.UseDwm = true`（默认）时颜色/边框/圆角由系统接管；要自定义阴影与圆角就设 `UseDwm = false`，再调 `Shadow` / `ShadowColor` / `BorderWidth` / `Radius`。
- 原代码里的 `FormBorderStyle`、`MaximizeBox`、`MinimizeBox`、`ControlBox`、`Text` 等系统标题栏设置，换成无边框窗体后要么删掉，要么迁移到 `PageHeader` 的对应属性上。
- 保留缩放能力用 `Resizable = true`，边缘拖拽缩放由 `Window` / `BorderlessForm` 自己处理。

### 4.1 用 PageHeader 做统一标题栏

标题栏是"改完像不像 AntdUI"最直观的地方，统一交给 `PageHeader`：它自带标题、副标题、描述、图标、返回键、最小化/最大化/关闭按钮、拖动与底部线，并且跟随主题切换。

```csharp
public partial class MainForm : AntdUI.Window      // 或 AntdUI.BorderlessForm
{
    public MainForm()
    {
        InitializeComponent();

        // 标题栏随明暗主题切换
        Theme().Header(header1, Color.FromArgb(240, 242, 245), Color.FromArgb(18, 18, 18));
        // 全局统一标题栏颜色时，改在 Program.cs：Config.Theme().Header(light, dark)
    }
}
```

设计器里的典型配置（`header1` 是 `AntdUI.PageHeader`，`Dock = Top`）：

```csharp
header1.Dock = DockStyle.Top;
header1.Text = "订单管理";
header1.Description = "共 128 条记录";        // 也可用 SubText 放在标题右侧
header1.UseTitleFont = true;
header1.ShowIcon = true;
header1.IconSvg = "AppstoreOutlined";
header1.ShowButton = true;                    // 关键：打开最小化/最大化/关闭按钮组
header1.MaximizeBox = true;
header1.MinimizeBox = true;
header1.FullBox = false;                      // 需要全屏按钮时打开
header1.ShowBack = false;                     // 需要"返回上一级"时打开，配合 BackClick
header1.DragMove = true;                      // 拖动标题栏移动窗口
header1.DividerShow = true;                   // 标题栏与内容区之间画分割线
```

| 属性 | 默认值 | 说明 |
|---|---|---|
| `Text` / `SubText` / `Description` | `null` | 标题 / 副标题（标题右侧）/ 描述（下方） |
| `UseTitleFont` / `UseTextBold` | `false` / `true` | 用标题字号 / 加粗 |
| `ShowIcon` / `Icon` / `IconSvg` / `IconRatio` | `false` | 标题左侧图标 |
| `ShowButton` | `false` | **做标题栏必须设 `true`**，否则不显示窗口按钮 |
| `MinimizeBox` / `MaximizeBox` / `FullBox` | `true` / `true` / `false` | 三个按钮各自是否显示 |
| `ShowBack` / `BackIcon` / `BackClick` | `false` | 返回按钮及其事件 |
| `DragMove` | `true` | 拖动标题栏移动窗口 |
| `EnableDoubleClickMaximize` | `true` | 双击标题栏最大化/还原 |
| `CloseSize` | 自动（48） | 关闭按钮大小 |
| `MDI` | `false` | 是否只对父窗体生效 |
| `CancelButton` | `false` | 点击关闭时按取消处理，适合对话框 |
| `DividerShow` / `DividerColor` / `DividerThickness` | `false` | 底部线条 |

按钮的实际行为由 `PageHeader` 内部完成：最小化调用所属窗体的 `Min()`、最大化/还原调用 `MaxRestore()`、关闭调用 `Close()`，所以不要另外给这三个按钮写事件。

标题栏上的其他控件（主题切换按钮、搜索框、头像、通知铃铛等）直接 `header1.Controls.Add(...)`，`example/Demo` 就是这么放的。需要"一键切换明暗"时，把按钮交给主题配置：`Theme().Button(btnTheme)`。

对话框场景：把 `CancelButton = true`（关闭即取消），或者干脆保持 `FormBorderStyle = FixedDialog` 并把 `ShowButton` 留为 `false`，让系统标题栏负责窗口操作。

> 窗体是 `Window` / `BorderlessForm` 时 `FormBorderStyle` 已经是 `None`，不要再手动设成别的值，否则会出现双标题栏。若只是临时过渡、还没做标题栏，就先用 `BaseForm` 保留系统标题栏。

> ⚠️ **`Text` 不要留空串。** 实测 2.4.12：`PageHeader.Text = ""` 时整条标题栏**都不绘制**——`OnPaint` 里有个 `catch {}` 把异常吞掉了。表现是标题看不见，**更严重的是最小化/最大化/关闭按钮一起消失，鼠标也点不到**，用户会以为"右上角没有关闭按钮"。标题交给别的控件（左侧 Logo 区）显示时，给 `Text` 一个空格 `" "` 占位即可。

### 4.2 对话框要不要边框/阴影：`Window` vs `BorderlessForm`

**实测（AntdUI 2.2.5）**：`AntdUI.Window` 只是"无边框"，**既没有阴影也没有边框属性**（它的公开成员只有 `Resizable`/`Size`/`Location`/`IsMax` 等）。把窗口外的像素采样出来看，窗口边缘之外没有阴影渐变，浅色背景下白底对话框的边缘几乎不可见。

阴影/边框/圆角在 `AntdUI.BorderlessForm` 上，而且**必须 `UseDwm = false`**（文档原文：`使用DWM阴影后颜色、边框、圆角等不生效`）：

| 属性 | 默认值 | 说明 |
|---|---|---|
| `UseDwm` | `true` | 用系统阴影；此时 `Shadow`/`BorderColor`/`Radius` 都不生效 |
| `Shadow` | 10 | 自绘阴影大小 |
| `ShadowColor` | `100,0,0,0` | 阴影颜色（带 alpha） |
| `BorderWidth` | 1 | 自绘边框宽度 |
| `BorderColor` | `180,0,0,0` | 自绘边框颜色（深色主题下这个默认值几乎看不见） |
| `Radius` | 0 | 圆角 |

**约定（本项目采用）**：

- **主窗口 / 可缩放的大窗口**（`FormMain`、`FormSZ`、`FormPreview`、`FormBill`…）继续用 `AntdUI.Window`：保住 DWM 的原生阴影、贴边、Aero Snap。
- **固定尺寸的对话框**（设置框、选择框、确认框…）改成 `AntdUI.BorderlessForm` 并套一层"对话框外观"：圆角 + 1px 描边 + 柔和阴影，浅色背景下也能看清边界。

```csharp
/// 对话框外观：自绘阴影 + 1px 边框 + 圆角（UseDwm=false 才会生效）
public static void ApplyDialogChrome(AntdUI.BorderlessForm form)
{
    var dark = AntdUI.Config.IsDark;
    form.UseDwm = false;
    form.Shadow = 12;
    form.ShadowColor = dark ? Color.FromArgb(120, 0, 0, 0) : Color.FromArgb(28, 0, 0, 0);
    form.BorderWidth = 1;
    form.BorderColor = AntdUI.Style.Get(AntdUI.Colour.BorderColor);   // 跟随主题的描边色
    form.Radius = 6;                                                 // 与控件默认圆角一致
}
```

- 在对话框构造函数里 `InitializeComponent();` 之后调用一次；
- 这些是**快照值**，切主题后要重新调用（把它挂进 5.2 的 `RefreshTheme()` 遍历即可）；
- ⚠️ `BorderlessForm.FormBorderStyle` 是**只读**的，设计器里原来那行 `this.FormBorderStyle = ...None;` 必须删掉，否则编译报 `CS0200`；
- 固定尺寸对话框顺手 `Resizable = false`（否则阴影区会变成缩放手柄）。

**可缩放的数据对话框也适用**（如"票据关联" `FormBill`/`FormSZBill`）：保持 `Resizable = true`、照常调 `ApplyDialogChrome(this)` 即可。

- 实测最大化/还原正常（`PageHeader` 的最大化按钮 → `MaxRestore()`：1200×700 ↔ 1920×1040），缩放也正常（自绘阴影区就是缩放手柄）。
- **唯一代价**：`UseDwm = false` 之后失去 Windows 的贴边/Aero Snap。若更看重 Snap，可改成 `BorderlessForm` + `UseDwm = true`（只拿系统阴影，不画自定义边框/圆角）。
- 实测边界像素（浅色）：窗口外 `#1C1C1C → #1B1B1B`（阴影渐变）→ 描边 `#ECECEC` → 内容 `#FFFFFF`；深色：`#1B1B1B → #171717` → 描边 `#2C2C2C` → 内容 `#141414`。

**主窗体与对话框共用基类时**（本项目的 `AbstractBlackStoneForm` 同时是 SZ 主窗体和 `FormSZBill` 的基类）：

```csharp
// 基类统一用 BorderlessForm（它包含 Window 的全部能力，另外多了阴影/边框/圆角属性）
public class AbstractBlackStoneForm : AntdUI.BorderlessForm { ... }   // 注意删掉基类里的 FormBorderStyle = None（只读）

// 主窗体：什么都不用做 → UseDwm 保持 true，系统阴影 + 贴边 Snap 照旧
// 对话框：构造函数里再切成自绘样式
public FormSZBill(bool connected)
{
    InitializeComponent();
    UiHelper.ApplyDialogChrome(this);   // UseDwm=false + 圆角 + 描边 + 阴影
}
```

实测这样改完主窗体 `UseDwm=true / Resizable=true`、最大化还原正常，外观与改之前一致。

## 5. 主题与配色

```csharp
AntdUI.Config.IsDark = !AntdUI.Config.IsDark;   // 切换主题
AntdUI.Config.Mode = AntdUI.TMode.Light;        // 或直接设模式

AntdUI.Style.SetPrimary(Color.FromArgb(0, 173, 154));  // 推荐：自动生成整套色阶
AntdUI.Style.Set(Colour.Primary, Color.Red);           // 只改单个色值
AntdUI.Style.Set(Colour.Primary, Color.Red, "Button"); // 只对某控件生效
AntdUI.Style.LoadCustom(new Dictionary<string, string> { { "Primary", "#ED4192" } });

var p = AntdUI.Style.Db.Primary;   // 读当前色阶
```

需要"只有个别控件用另一套配色"时用控件级 `ColorScheme = TAMode.Dark/Light`，不要改全局 `Config.Mode`。

### 5.1 标题栏的"深色/浅色切换"按钮（只给主窗体加）

按官方 Demo（`example/Demo/Overview.Designer.cs` 的 `btn_mode`）的做法：`Dock = Right` 的 `Ghost` 按钮，自动落在最小化/最大化/关闭按钮左侧，浅色显示太阳、深色显示月亮。

```csharp
btnTheme.Dock = DockStyle.Right;
btnTheme.Ghost = true;
btnTheme.Radius = 0;
btnTheme.Width = 46;
btnTheme.WaveSize = 0;
btnTheme.IconSvg = "SunOutlined";            // Toggle = false（当前浅色）
btnTheme.ToggleIconSvg = "MoonOutlined";     // Toggle = true （当前深色）
btnTheme.Toggle = AntdUI.Config.IsDark;      // 与当前主题同步
btnTheme.Click += (s, e) => SwitchTheme();   // 见 5.2
```

> ⚠️ **不要给每个 `PageHeader` 都加**。只给**主窗体**（常驻窗口）加；`ShowDialog` 弹出的对话框/设置框/预览框不要加——它们标题栏窄、生命周期短，主题又是全局的，按钮只会挤占位置。实测中"弹窗标题栏也冒出月亮图标"就是漏了这个判断。

用一个小派生控件把按钮做成**默认关闭、主窗体打开**，比每个窗体手写一遍更省事：

```csharp
/// 支持主题切换按钮的标题栏；Designer 里代替 AntdUI.PageHeader
public class ThemedPageHeader : AntdUI.PageHeader
{
    public AntdUI.Button ThemeButton { get; private set; }

    bool _showThemeButton;
    [DefaultValue(false)]                       // 默认不加，只有主窗体设 true
    public bool ShowThemeButton
    {
        get { return _showThemeButton; }
        set { if (_showThemeButton == value) return; _showThemeButton = value;
              if (value) EnsureThemeButton(); else { Controls.Remove(ThemeButton); ThemeButton?.Dispose(); ThemeButton = null; } }
    }

    void EnsureThemeButton()
    {
        if (ThemeButton != null) return;
        ThemeButton = new AntdUI.Button
        {
            Name = "btnTheme", Dock = DockStyle.Right, Ghost = true, Radius = 0,
            Width = 46, WaveSize = 0, TabStop = false,
            IconSvg = "SunOutlined", ToggleIconSvg = "MoonOutlined",
            Toggle = AntdUI.Config.IsDark,
        };
        ThemeButton.Click += (s, e) => SwitchTheme();
        Controls.Add(ThemeButton);
    }

    protected override void OnCreateControl()
    {
        base.OnCreateControl();
        if (ThemeButton != null) ThemeButton.Toggle = AntdUI.Config.IsDark;
    }
}
```

Designer 里：所有窗体 `new AntdUI.PageHeader()` → `new ThemedPageHeader()`；**只有主窗体**再加一行 `this.header1.ShowThemeButton = true;`。

**版本差异（2.2.5 实测，很关键）：**

| 写法 | 2.2.5 实测结果 |
|---|---|
| `Config.Theme().Call(dark => …)` | 给 `Config.IsDark` 赋值时**不触发**（2.4.x 才可用于监听） |
| `Config.Theme().Button(btn)` | **空实现**，按钮属性毫无变化，不能拿来当开关 |
| 手动挂 `Click` + `Config.IsDark = !Config.IsDark` | ✅ 两种版本都可用，推荐 |

### 5.2 「深色下选中行 / 下拉选中项发白」的真正原因：`Style.SetPrimary` 的调用顺序

现象：深色主题下，**Table 的选中行**、**Select/SelectMultiple/Dropdown 下拉里的选中项**（还有 Tabs 激活项、Menu/Tree 选中项、DatePicker 选中日、Pagination 当前页、Radio/Switch 选中色等）底色是浅蓝/白，文字却按深色主题画成浅色 → 几乎看不清。因为它们用的是同一套色卡：`Colour.PrimaryBg` / `PrimaryBgHover` / `PrimaryBorder`。

**根因**：`Style.SetPrimary()` 内部是 `SetPrimaryCore()` → `primary.GenerateColors()`，**按调用那一刻的 `Config.Mode` 生成整套色阶，并写进一张与模式无关的全局色表**；而 `Style.Get(Colour.X, TAMode.Auto)` 会**优先命中这张色表**，不再走内置的明暗两套色值。于是：

```csharp
// ❌ 常见错法：注册主题（Mode 仍是 Light）→ 设品牌色 → 最后才切深色
AntdUI.Config.Theme().Light("#ffffff", "#000000").Dark("#141414", "#ffffff");
AntdUI.Style.SetPrimary(Color.FromArgb(22, 119, 255));   // 生成的是"浅色"色阶
AntdUI.Config.IsDark = true;                              // 切深色，但色表不动
```

实测（AntdUI 2.2.5）：

| 顺序 | 切到深色后的 `PrimaryBg` | 深色下选中行/下拉选中项 |
|---|---|---|
| `Theme().Light().Dark()` → `SetPrimary` → `IsDark = true` | `#E6F4FF`（浅色值！） | 浅底浅字，看不清 |
| 先 `IsDark = true` → 再 `SetPrimary` | `#111A2C` | 正常（深蓝底 + 白字） |

> 官方 Demo 从不调用 `Style.SetPrimary`（直接用内置品牌色），所以 Demo 里看不到这个问题；一旦自定义品牌色，就必须注意顺序。把 `PrimaryBg` 临时染成红色后，下拉框的选中项会跟着变红——可以直接验证"它读的就是这个色卡"。

**正确写法（三步）**：

```csharp
public static void InitializeTheme()                 // Program.Main，创建任何窗体之前
{
    AntdUI.Config.Theme().Light("#ffffff", "#000000").Dark("#141414", "#ffffff");
    AntdUI.Config.IsDark = !IsWindowsLightTheme();   // ① 先把模式定下来
    ApplyBrandColor();                               // ② 再按该模式生成品牌色阶
    AntdUI.Config.TextRenderingHighQuality = true;
    ...
}

static readonly Color BrandColor = Color.FromArgb(22, 119, 255);
public static void ApplyBrandColor() => AntdUI.Style.SetPrimary(BrandColor);

public static void ToggleTheme()                     // ③ 切主题时"切模式 → 重算品牌色 → 刷新"
{
    AntdUI.Config.IsDark = !AntdUI.Config.IsDark;
    ApplyBrandColor();                               // ← 少了这一步，来回切主题就会串色
    RefreshTheme();
}
```

**剩下的"快照色"才需要 `RefreshTheme()`**（AntdUI 控件自身会跟着主题重绘，但下面这些不会）：

- 自己在控件上写死过的 `BackColor` / `ForeColor`；
- `RowSelectedBg/Fore`、`SetRowStyle` 返回值这类主动赋过的颜色（**默认值不用管**，见下）；
- 原生控件的配色（`RichTextBox`、`DataGridView` 等）；
- 标题栏主题按钮的 `Toggle` 状态。

```csharp
public static void RefreshTheme()
{
    foreach (Form form in Application.OpenForms)
    {
        if (form == null || form.IsDisposed) continue;
        SyncTheme(form);
        form.Refresh();
    }
}

private static void SyncTheme(Control parent)
{
    foreach (Control c in parent.Controls)
    {
        if (c is AntdUI.PageHeader header && header.Controls["btnTheme"] is AntdUI.Button btn)
            btn.Toggle = AntdUI.Config.IsDark;
        if (c is RichTextBox rich) ApplyRichTextBoxTheme(rich);
        if (c.HasChildren) SyncTheme(c);
    }
}
```

> **不要**为了"保险"去硬编码 `RowSelectedBg/Fore`：只要 5.2 的顺序对了，表格选中行、下拉选中项等默认值就会自动跟随主题，且切主题后无需重设。`ApplyRowSelectedStyle(table)` 只在你想用**非品牌色**做高亮时才用，那时才需要在每次切主题后重新调用它。

### 5.3 同源排查清单：还有哪些地方会出现"选中色不对"

`Primary` / `PrimaryBg` / `PrimaryBgHover` / `PrimaryBorder` / `PrimaryHover` / `PrimaryActive` 这一族在库内被下面这些控件使用——**5.2 的顺序一旦写错，它们会一起变色**，不是各控件自己的毛病（本次实迁就是"表格 + 下拉 + Tabs 同时不对"）：

| 分类 | 控件 / 位置 |
|---|---|
| 表格与列表 | `Table` 选中行、`ColumnCheck/ColumnRadio/ColumnSwitch` 选中态、`Tree` 选中节点、`Menu` 选中项、`Segmented` 当前项、`Transfer` 选中项 |
| 下拉与弹层 | `Select`/`SelectMultiple`/`Dropdown` 下拉的选中项、`ContextMenuStrip` 选中项、`FloatButton`、`ImagePreview`、`Preview` |
| 日期时间 | `DatePicker`/`DatePickerRange`/`TimePicker`/`Calendar` 选中日期（含"今天/确定"按钮） |
| 表单选择 | `Radio`、`Checkbox`、`Switch`、`Slider` 滑块、`Rate` |
| 导航与反馈 | `Tabs` 激活项、`Pagination` 当前页、`Steps` 当前步、`Timeline`、`Collapse` 展开、`PageHeader` 返回键、`Progress`、`Spin`、`Message`/`Notification`、`Badge`、`Avatar`、`Tag`（Primary）、`Statistic`、`LabelLed`、`HyperlinkLabel`/`HyperlinkCheckbox`、`ColorPicker` |
| 输入与容器 | `Input`/`Select`/`DatePicker` 的聚焦边框、`Button`（Primary 的 hover/active）、`UploadDragger` 拖拽高亮、`Splitter` 分隔条 hover |

**另一类是控件自身的"快照色"属性**：可以单独设色，但**不会跟主题走**——设了就必须在切主题时重设，没设就跟随主题（推荐不设）：

| 控件 | 选中/交互态相关属性（2.2.5 实测清单） |
|---|---|
| `Table` | `RowSelectedBg`、`RowSelectedFore`、`RowHoverBg`、`CellFocusedBg`、`CellFocusedBorder`、`BorderColor`、`ColumnBack`、`ColumnFore` |
| `Tree` / `Menu` | `BackActive`、`BackHover`、`ForeActive` |
| `Tabs` | `Fill`、`FillHover`、`FillActive`、`ForeColor` |
| `Segmented` | `BackColor`、`BackHover`、`BackActive`、`ForeHover`、`ForeActive` |
| `Button` | `BackColor`/`BackHover`/`BackActive`、`ForeColor`/`ForeHover`/`ForeActive`、`DefaultBack`、`DefaultBorderColor`、`ToggleBack*`、`ToggleFore*` |
| `Input` / `Select` / `DatePicker` | `BackColor`、`BorderColor`、`BorderHover`、`BorderActive`、`ForeColor` |
| 其它 | `Progress.Back`/`Fill`、`Slider.Fill*`、`Switch.Fill*`、`Radio.Fill`、`Checkbox.Fill`、`Pagination.Fill`、`Tag.BackColor`、`Calendar.Back`、`UploadDragger.Back`/`BorderColor`、`Panel.Back`/`BorderColor`、`Splitter.SplitterBack*`、`Transfer.BackActive`/`ButtonBack*` |
| 项对象 | `SelectItem.BackActive`/`Fore`、`MenuItem`/`TreeItem` 的 `BackActive` 等 |

自查方法（比逐个界面肉眼比对快）：

1. **定位品牌色阶类**：临时 `Style.Set(Colour.PrimaryBg, Color.Red)`，然后逐个打开界面——凡"选中项变红"的控件都属于品牌色阶类，只要 5.2 的顺序和切主题重算做对了就不用管。
2. **定位快照类**：搜自己代码里的 `= Color.`、`Set(...)`、`ApplyRowSelectedStyle`、`FillActive`、`BackActive`、`BackColor` 等赋值，这些才需要在切主题时重新设一遍（或干脆不设，用主题色）。

### 5.4 默认按钮"没有边框"：`Button.BorderWidth` 默认是 0

现象：`Type = TTypeMini.Default` 的按钮在浅色主题下几乎看不出边界，像一排"图标 + 文字"；深色下略好一点。**不是 Panel 背景色的问题**（panel 加不加 `Back` 都一样）。

原因：`AntdUI.Button.BorderWidth` 默认 **0**，默认按钮压根不画边框。官方 Demo 的每个按钮都显式写了 `BorderWidth = 1F`（`example/Demo/Controls/Button.Designer.cs` 里几十处），所以 Demo 的按钮"有框、像按钮"。

做法（照 Demo）：

| 按钮类型 | 建议 |
|---|---|
| `Type = TTypeMini.Default`（白底按钮） | **必须** `BorderWidth = 1F`，否则没有边界 |
| `Type = Primary/Success/Error/Warn/Info`（实心按钮） | 可加可不加；加 1F 边缘更实（Demo 也这么做） |
| `Ghost = true`（标题栏主题按钮等纯图标按钮） | **不要**加边框 |

迁移时扫一遍 Designer，把 `new AntdUI.Button()` 创建的按钮统一补一行 `BorderWidth = 1F;` 即可（本次 13 个窗体共 63 个按钮，一次脚本批量补完）。

## 6. 字体与文本渲染

**AntdUI 自己不管字体。** `Config.Font` 在 2.4.x 已标 `[Obsolete]`、源码里没有任何引用；2.2.5 里属性还在但**设了不生效**（实测：`Config.Font = new Font("Microsoft YaHei UI", 9F)` 之后 `new AntdUI.Label().Font` 仍是宋体 9pt）。控件字体完全走 WinForms 的 `Control.DefaultFont` 继承链——`IControl` 里没有任何字体代码。

### 6.1 为什么改完还是"老界面"：默认字体是宋体

| 运行时 | `Control.DefaultFont` | 观感 |
|---|---|---|
| .NET Framework 4.x + 中文 Windows | **宋体 9pt**（`DEFAULT_GUI_FONT`） | 细横线、点阵味，就是"老 WinForms 程序"的样子 |
| .NET 6/8 Windows（官方 Demo 的运行环境） | Microsoft YaHei UI / Segoe UI 9pt | Demo 里的效果 |

实测（AntdUI 2.2.5 + net48 + zh-CN）：

```
Control.DefaultFont       : 宋体 9pt
new AntdUI.Label().Font   : 宋体 9pt
new AntdUI.Table().Font   : 宋体 9pt
new AntdUI.Window().Font  : 宋体 9pt
Config.Font = 雅黑 之后     : new AntdUI.Label().Font 仍是 宋体 9pt   ← 无效
窗体 Font = 雅黑 之后        : 子 AntdUI.Label / 原生 RichTextBox 都继承为 Microsoft YaHei UI ✅
```

所以"改完还是不像 AntdUI"的第二个常见原因（第一个是没换标题栏）就是**字体没换**：控件画得再干净，宋体 9pt 一铺上去还是老界面。老项目的 `AutoScaleDimensions = 6F, 12F` 正是宋体 9pt 设计基线的痕迹。

### 6.2 正确做法：Font 设在窗体上

子控件（包括放进 AntdUI 窗体的原生 `RichTextBox` / `TableLayoutPanel` / `DataGridView`）都会继承窗体的 `Font`，所以**每个 Form / UserControl 的 `InitializeComponent` 里加一行**：

```csharp
this.Font = new System.Drawing.Font("Microsoft YaHei UI", 9F);
```

这就是官方 Demo 的写法（`example/Demo/**/*.Designer.cs` 里普遍是 `Font = new Font("Microsoft YaHei UI", 12F);`，字号随窗体用途变）。要点：

- 正文基准 **9pt**，标题 12F，大标题 20F；需要加粗显式写 `FontStyle.Bold`。
- 统一用 **Microsoft YaHei UI**（Win8+ 的 UI 变体），不要和 `微软雅黑` 混用——两者度量不同，混排会让同一行的字基线不齐。
- 字体族不存在时 `new Font("...")` 不抛异常，GDI+ 自动退到别的族。要控制回退顺序就自己写 `Microsoft YaHei UI → 微软雅黑 → Segoe UI` 的选择器，在构造函数里赋给 `this.Font`（Win7 只有 `微软雅黑`）。
- **换字体不要动 `AutoScaleMode`**：迁移时已经移除 `AutoScaleMode/AutoScaleDimensions`，窗体和控件是像素级固定尺寸，换字体只改文字宽度、不重排；若还留着 `AutoScaleMode.Font`，改字体会让整个窗体重新缩放一次。
- `UserControl` 同样要设，否则它内部的原生控件仍是宋体。
- 原生控件（`RichTextBox` 等）不会跟随 AntdUI 主题，字号虽然会继承，但 `BackColor/ForeColor` 要按 `Config.IsDark` 自己补一次；能套 `AntdUI.Panel` 就套一层，边框/圆角/底色就都跟着主题走了。

### 6.3 文本渲染与垂直居中

```csharp
AntdUI.Config.TextRenderingHighQuality = true;                       // GraphicsPath.AddString 路径化抗锯齿
AntdUI.Config.TextRenderingHint = System.Drawing.Text.TextRenderingHint.AntiAliasGridFit;
AntdUI.Config.SetCorrectionTextRendering("Microsoft YaHei UI", "宋体"); // 垂直居中偏差修正
```

- `SetCorrectionTextRendering(params string[] families)` 会对**列出的字体族**在 20pt 下测一次"文字真实 Y 中心 vs 行框中心"的偏差，按 `font.Name` 存一个比例偏移；误差 1px 以内的不登记。所以**必须把界面实际用到的字体名列全**（换成雅黑后别只写宋体）。
- 渲染方式选型见 `doc/wiki/zh/BlurredFont.md`：`ClearTypeGridFit` 高 DPI 下更锐利，`AntiAliasGridFit` 更平滑；官方 Demo 用的是后者。
- 这几项都要在 `Program.cs` 里、**创建任何窗体之前**完成。

### 6.4 Emoji 与图标

- 2.2.x **没有** `Config.EmojiFont`（2.4.x 才有），也没有内置 emoji 字体；把 📥💾 之类写进 `Text` 会渲染成豆腐块方框（实测雅黑下就是空方框，宋体下直接不画）。
- 图标一律走 `IconSvg` / `PrefixSvg` / `Image`，不要在文本里塞 emoji。

## 7. DPI

- 必须启用 DPI 感知（`Application.SetHighDpiMode(HighDpiMode.PerMonitorV2)`；.NET Framework 走清单文件），否则高 DPI 下会被系统拉伸模糊。
- 必须继承 AntdUI 窗口基类，并保持 `AutoHandDpi = true`（默认）。
- 布局异常时，把每个 `.Designer.cs` 里的 `AutoScaleMode` / `AutoScaleDimensions` / `AutoScaleFactor` 移除（恢复默认）。
- 兜底：`AntdUI.Config.DpiMode = DpiMode.Compatible;`。
- 代码里凡是像素尺寸都能用 `Config.Dpi`（例如 `1.25f`）换算，或直接交给控件的 `AutoDpi`。
- ⚠️ **对话框高度不要在构造时写死**：表单行是绝对高度，高 DPI 下 AntdUI 会把行高整体放大（实测 48 → 60），而构造时给的 `ClientSize` 不跟着放大 → 多出来的空间被 `TableLayoutPanel` 全塞给最后一行，最后一个开关被拉成一条"蓝色圆弧"。做法是在 `Load` 里按"行样式 × `Config.Dpi`"重算一次 `ClientSize`，并让最后一行用 `SizeType.AutoSize` / `Percent`。

.NET Framework 项目没有 `Application.SetHighDpiMode`，要加应用清单并挂到 csproj 上：

```xml
<!-- csproj：<PropertyGroup> 里 -->
<ApplicationManifest>app.manifest</ApplicationManifest>
```

```xml
<!-- app.manifest -->
<application xmlns="urn:schemas-microsoft-com:asm.v3">
  <windowsSettings>
    <!-- 系统 DPI 感知：交给 AntdUI 的 AutoHandDpi 缩放控件，避免被系统拉伸模糊 -->
    <dpiAware xmlns="http://schemas.microsoft.com/SMI/2005/WindowsSettings">true</dpiAware>
  </windowsSettings>
</application>
```

注意 .NET Framework 4.x 的 WinForms 对 Per-Monitor V2 支持有限，`true`（系统 DPI 感知）比 `true/pm` 更稳。

## 8. 图标与图片

- `IconSvg` / `PrefixSvg` / `SuffixSvg` 接受三种值：整段 `<svg>…</svg>`、Ant Design 图标名（如 `"SearchOutlined"`、`"DeleteOutlined"`、`"UserOutlined"`）、或内置常量 `SvgDb.IcoDate` / `IcoSuccess` / `IcoClose` 等。命名图标来自 `SvgDb.Custom`，常见 Ant Design Outlined/Filled 名都可用。
- 原生 `Image.FromFile(...)` 图标（`Icon` / `Prefix` / `Image` 属性）在 AntdUI 里仍然有效，可渐进替换为 SVG。
- 表格/树/列表的"空数据"占位图：`Config.SetEmptyImageSvg(lightSvg, darkSvg)` 或 `Config.EmptyImage`；各控件也有 `EmptyText` / `EmptyImage`。

## 9. 线程与异步

- AntdUI 控件的 `Visible` / `Enabled` setter 已内部判断 `InvokeRequired` 并回到 UI 线程；其他属性不保证。
- 后台线程改 UI 一律 `control.Invoke(() => …)`（AntdUI 提供 `Invoke` 扩展），或 `BeginInvoke`。
- 耗时操作包 `Spin`，既避免界面假死也有统一加载态：
  ```csharp
  panel.Spin(config => { config.Text = "加载中…"; DoWork(); }, () => { /* 完成 */ });
  await AntdUI.Spin.open(this, "加载中…", async cfg => { await DoWorkAsync(); });
  ```
- ⚠️ **UI 线程上禁止 `task.GetAwaiter().GetResult()` / `task.Result` / `task.Wait()`**。`await` 的续体默认要排回 UI 线程，而 UI 线程正卡在等结果，两边互等 → 死锁。表现是"点了新增/编辑，窗口永远不出来"，整个程序失去响应。迁移期最常见的触发点是**对话框构造函数里同步拉数据**（父级列表、权限树）。两种改法：
  ```csharp
  // 统一封一个同步桥（推荐）
  public static class Sync
  {
      public static T Run<T>(Func<Task<T>> work) => Task.Run(work).GetAwaiter().GetResult();
  }
  // 用法：var parents = Sync.Run(() => api.GetTreeAsync());

  // 或者把取数挪进 Load / Shown，用 async void 事件处理
  protected override async void OnLoad(EventArgs e) { base.OnLoad(e); _parents = await api.GetTreeAsync(); }
  ```

## 10. 本地化

```csharp
AntdUI.Localization.DefaultLanguage = "zh-CN";
// 自定义字典：实现 ILocalization 并赋值
AntdUI.Localization.Provider = new MyLocalizer();
```

几乎每个显示文本的属性都有对应的 `Localization*` 版本（`LocalizationText` / `LocalizationPlaceholderText` / `LocalizationTitle` …）。原项目如果有自己的多语言方案，保留原方案即可，不必强行切到 AntdUI 本地化。
