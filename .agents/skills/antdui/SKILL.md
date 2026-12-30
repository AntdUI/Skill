---
name: antdui
description: >-
  AntdUI（Ant Design 风格的纯 GDI 自绘 WinForms UI 库）专家技能。API 索引与官方文档由脚本从 AntdUI 官方仓库生成，指南整合了官方规范与社区实战经验。
  触发场景：使用 AntdUI 新建 WinForms 桌面应用（控件、主题、DPI、布局、SVG、Modal/Popover/Drawer）；把原生 System.Windows.Forms 程序迁移/重构为 AntdUI；为 AntdUI 库本身开发新控件（继承 IControl、Canvas 绘制、ILayeredForm、EventHub、AnimationTask）或贡献 PR；排查 AntdUI 的编译错误、设计器、深色模式黑白重叠、字体、DPI、Table 等问题。
  Use when the user mentions AntdUI, Ant Design WinForms, PageHeader, GridPanel, AntdUI.Table, IControl, OnDraw, Canvas, or wants to build / migrate / contribute to an AntdUI-based desktop app.
---

# AntdUI 专家技能

基于 [Ant Design](https://ant-design.antgroup.com/components/overview-cn) 设计语言的 WinForms UI 库：纯 GDI 矢量绘制、无图片资源、深浅主题、高 DPI、原生 AOT。
支持 `.NET Framework 4.0 / 4.6 / 4.8` 与 `.NET 6 / 8 / 9 / 10 / 11`（以 `src/AntdUI/AntdUI.csproj` 的 `TargetFrameworks` 为准）。

- 官方仓库：Gitee `https://gitee.com/AntdUI/AntdUI`（主）・GitHub `https://github.com/AntdUI/AntdUI`（镜像）・NuGet 包 `AntdUI`・Apache 2.0
- 本 Skill 当前基线：**见 [`references/control-index.md`](references/control-index.md) 头部的版本号**（由脚本从本地仓库自动生成，社区文档的版本基线可能更旧）

---

## 0. 信息权威顺序（冲突时按此裁决）

| 优先级 | 来源 | 位置 | 说明 |
|:--:|:---|:---|:---|
| 1 | **本地源码** | `src/AntdUI/**/*.cs`、`src/AntdUI/AntdUI.csproj` | 成员名、事件签名、默认值的最终事实 |
| 2 | **官方 wiki** | `references/official/`（同步自 `doc/wiki/zh/`） | 每个控件的属性/方法/默认值表，`Config` / `Theme` / `DPI` / `AOT` / `SVG` |
| 3 | **本 Skill 指南** | `references/*.md`、`references/migration/` | 重要提示、模板、场景代码、迁移坑点。其中部分文档一次性并入自社区 Skill（编写基线 2.4.x，文件头有来源说明），与 1/2 冲突时以 1/2 为准 |

> 社区文档里的 API 示例可能已改名或移除（例如 `WindowBar` 已移除 → 用 `PageHeader`；`Config.Font` 已过时；`Modal.Config.Form` 已废弃 → 用 `Target`）。写代码前先查 `references/api/<控件名>.md` 或 `references/official/Control/<控件名>.md` 核对。

---

## 1. 先判断任务类型，再走对应流程

| 任务 | 识别信号 | 必读 | 流程 |
|:---|:---|:---|:---|
| **A. 新建 AntdUI 应用** | "用 AntdUI 做/生成一个 WinForms 应用/界面" | §2 铁律、§3 快速开始、[`checklist.md`](references/checklist.md) | 装包 → `Program.cs` 初始化 → 窗口基类 + `PageHeader` → 三文件骨架 → 布局容器 → 填控件 → 验证 |
| **B. 迁移原生 WinForms → AntdUI** | 已有 `System.Windows.Forms` 项目要"换成 AntdUI / 重构成 AntdUI 风格" | [`migration/README.md` 六条硬约束](references/migration/README.md)、`migration/*.md` | 侦察扫描 → 接入骨架 → 分批替换（基类→标题栏→容器→控件→数据→弹窗）→ 主题/字体/DPI → 验证 |
| **C. 开发库内控件 / 贡献 PR** | 要在 `src/AntdUI/` 里新增或修改控件、"继承 IControl"、"Canvas 绘制"、"分层窗口"、提 PR | [`control-development.md`](references/control-development.md)、`references/official/CONTRIBUTING.zh.md` | 选基类 → `OnDraw` 绘制 → 色卡取色 → DPI → 属性特性 → 事件/动画 → 示例 → 多框架编译 |
| **D. 排错** | 编译错误、设计器打不开、深色模式异常、字体/模糊、Table 不刷新、事件不触发 | §4 重要提示、[`migration/pitfalls.md`](references/migration/pitfalls.md)、[`designer-contract.md`](references/designer-contract.md) | 按症状表定位 → 单点修复 → 窄验证 → 构建 |

任何任务开始前：**读取项目 `.csproj` 确认目标框架与 AntdUI 包版本**，不要假设是现代 .NET，也不要照抄与版本不符的签名。

---

## 2. 全局铁律（四家合并，A/B 类任务必须遵守）

### 2.1 窗口与标题栏

1. **窗口必须继承 AntdUI 窗口类**，这是 DPI 适配与主题联动的前提：主窗口/可缩放窗口用 `AntdUI.Window`；固定尺寸对话框用 `AntdUI.BorderlessForm`（关闭 `UseDwm` 得到自绘阴影/边框/圆角，避免白底对话框边界看不清）；确实要保留系统标题栏时才用 `AntdUI.BaseForm`。不要直接继承 `System.Windows.Forms.Form`。
2. **标题栏一律用 `AntdUI.PageHeader`**（`Dock = Top`、`ShowIcon = true`、`ShowButton = true`、`DragMove = true`），不要用普通 `Button` 拼窗口按钮。`PageHeader.Text` 不能为空串，否则整条标题栏连同窗口按钮都不绘制；不需要标题时用空格占位。
3. **深浅色切换按钮只放在主窗体**标题栏右上角（`Dock = Right` 的 `Ghost` 按钮 + Sun/Moon 双图标）；`ShowDialog` 弹出的对话框/设置框不要加（主题是全局的）。
4. 用 `Mode = TAMode.Auto / Light / Dark` 控制窗口主题，`Dark` 属性已过时。

### 2.2 工程结构：WinForms 标准三文件 + 设计器契约

- 每个窗体/用户控件 = `Xxx.cs`（业务逻辑、事件、数据绑定）+ `Xxx.Designer.cs`（`InitializeComponent()` 静态控件树）+ `Xxx.resx`。**禁止**把全部界面硬编码在单个 `.cs` 的 `BuildUI()` 里（用户明确要求单文件演示时例外）。完整模板见 [`patterns.md` 第 0 节](references/patterns.md)。
- `InitializeComponent()` 是设计器序列化格式，不是普通代码：只用类级字段、命名事件处理函数、简单属性赋值；**不能有** `if`/循环/`await`/lambda/业务逻辑。细则与症状表见 [`designer-contract.md`](references/designer-contract.md)。
- AntdUI 与原生存在同名类型（`Button`、`Label`、`Panel`、`Checkbox`、`Radio`、`Tooltip`、`ContextMenuStrip`、`Table`…）。同一文件混用时：要么统一写 `AntdUI.Xxx`，要么 `using AntdUI;` + 把原生写成 `System.Windows.Forms.Xxx`。迁移项目的 Designer 文件优先带 `AntdUI.` 前缀。

### 2.3 自适应（DPI + 窗口缩放）

- **禁止硬编码绝对坐标**（`Location = new Point(120, 240)`）。用 `Dock` / `Anchor` / `Margin` / `Padding`；主体容器 `DockStyle.Fill` + `AutoScroll = true`。
- 容器选型：表单/卡片栅格 `GridPanel`（`Span = "50% 50%;50% 50%"`）；流式排版 `FlowPanel`；线性堆叠 `StackPanel`；大量卡片/瀑布流 `VirtualPanel`；IDE 多面板 `DockPanel`；可拖拽切分 `Splitter`。
- 表格：`AutoSizeColumnsMode = ColumnsMode.Fill`，仅 ID/状态/操作列设 `Width = "80"`（字符串）+ `Fixed = true`。
- 响应式断点：`SizeChanged` 中宽度 `< 768` 时 `menu.Collapsed = true`、`GridPanel.Span` 切为 `"100%"`。
- DPI 配置见 §4 提示 4。

### 2.4 字体

AntdUI 不管字体（`Config.Font` 已过时且无效），控件走 WinForms `Control.DefaultFont`；.NET Framework + 中文系统下默认是**宋体 9pt**。每个 Form / UserControl 的 `InitializeComponent` 里加 `this.Font = new Font("Microsoft YaHei UI", 9F);`，并开启 `Config.TextRenderingHighQuality = true` + `Config.SetCorrectionTextRendering("Microsoft YaHei UI", "宋体")`。

### 2.5 主题：必须完整切换，不能只改 Mode

- **口诀：注册配色 → 定模式 → 设品牌色**。`Style.SetPrimary` 按调用时的 `Config.Mode` 生成整套色阶并写入与模式无关的全局色表，之后切模式不会重算；运行中每次切换主题后要再调一次 `Style.SetPrimary(品牌色)`，否则深色下表格选中行、Select 下拉选中项、Tabs 激活项、Pagination 当前页会"浅底浅字"。
- 不要写死颜色。需要固定色（品牌色、语义色）就做成公开属性，默认值取色卡 `Colour.Xxx.Get(ColorScheme, nameof(控件), Name)`。
- 深色模式下的"选中态"应使用深色系（如 `#111A2C`）而非浅蓝 `#E6F4FF`；自己缓存的快照色（`RowSelectedBg`、`FillActive`、`BackColor`…）切主题后必须重设。

### 2.6 代码风格与版本

- 类、公共属性、方法用 XML 注释并写全参数含义；私有字段与逻辑分块用 `//` 注释；代码块内按逻辑分块，禁止成片代码堆叠；命名英文、见名知意；禁止对已有类超过 3 层封装。详见 [`code-style.md`](references/code-style.md)。
- 修 Bug 后：把原因转成一条审查建议追加到 [`checklist.md`](references/checklist.md)；交付应用的版本号按 [`code-style.md`](references/code-style.md) 迭代（`V主.次.修.月年日`）。
- 不改用户项目的目标框架 / 语言版本 / 包策略，除非需求明确要求。

---

## 3. 快速开始（A 类任务模板）

### 3.1 安装

```powershell
Install-Package AntdUI      # VS 包管理器
dotnet add package AntdUI   # dotnet CLI
```

> 源码编译需 **Visual Studio 2022+**；看不到工具箱时把 `AntdUI.csproj` 的 `TargetFrameworks` 只保留自己用的那一个框架，重新生成并重启 VS。

### 3.2 Program.cs（合并官方 Config / Theme / DPI 要点）

```csharp
[STAThread]
static void Main()
{
    // .NET 6+ 项目若已用 ApplicationConfiguration.Initialize()（内含 PerMonitorV2），可省略下一行
    Application.SetHighDpiMode(HighDpiMode.PerMonitorV2);   // 每个进程只能设置一次，必须在创建任何窗体之前
    Application.EnableVisualStyles();
    Application.SetCompatibleTextRenderingDefault(false);

    // .NET 10+ 跟随系统深浅色：必须在首次访问 AntdUI.Config 之前（Config 静态构造函数会读取系统颜色模式作为初值）
    // Application.SetColorMode(SystemColorMode.System);

    AntdUI.Config.TextRenderingHighQuality = true;
    AntdUI.Config.SetCorrectionTextRendering("Microsoft YaHei UI", "宋体");

    // 主题切换配置：只改 Config.Mode/IsDark 不会更新窗口背景/文字/页头，必须同时配置
    AntdUI.Config.Theme()
        .Light("#ffffff", "#000000")
        .Dark("#141414", "#ffffff")
        .Header("#f5f5f5", "#1f1f1f");

    AntdUI.Config.Mode = AntdUI.TMode.Light;              // 先定模式
    AntdUI.Style.SetPrimary(Color.FromArgb(22, 119, 255)); // 再设品牌色（自动生成完整色阶）

    Application.Run(new MainForm());
}
```

### 3.3 主窗口骨架（业务在 .cs，骨架在 Designer.cs）

```csharp
public partial class MainForm : AntdUI.Window
{
    public MainForm()
    {
        InitializeComponent();
        Mode = AntdUI.TAMode.Auto;

        // PageHeader 放 Designer.cs；这里只做主题联动与运行时数据
        Theme()
            .Light("#ffffff", "#000000")
            .Dark("#141414", "#ffffff")
            .Header(pageHeader, Color.FromArgb(245, 245, 245), Color.FromArgb(31, 31, 31))
            .Button(btnTheme)
            .FormBorderColorPrimary();

        LoadDataAsync();                                   // 运行时数据绑定放在 InitializeComponent 之后
    }
}
```

### 3.4 常用控件速查

见 [`controls-quickstart.md`](references/controls-quickstart.md)（Button / Input / Select / Table / Modal / Message / Notification / Drawer / Spin / Menu / Tree / Tabs / Chart）与 [`controls.md`](references/controls.md) 与 [`migration/api-cheatsheet.md`](references/migration/api-cheatsheet.md)。属性/事件以 `references/api/<控件名>.md` 为准。高频易错点：

- `Progress.Value` 范围是 `0F–1F`，不是 0–100。
- `Checkbox` / `Radio` / `Switch` 的 `CheckedChanged` 参数是 `BoolEventArgs`，取 `e.Value`。
- `Table.CellClick` 参数是 `TableClickEventArgs`（`e.Record` / `e.RowIndex` / `e.ColumnIndex`），行数据取值用 `e.Record`，不要用索引回查列表。
- `Select` / `SelectMultiple` 的 `Items` 是 `BaseCollection`，用 `Items.Add` / `AddRange`，不能直接赋 `object[]`。
- `Message` / `Notification` / `Modal` / `Drawer` / `Popover` 是静态 API，不是拖放控件。
- SVG 三种传法：内置图标名字符串（`"SearchOutlined"`）、`SvgDb.IcoXxx` 常量、完整 `<svg>` 字符串；自定义 SVG 必须移除固定 `fill` 属性，否则无法跟随配色。图标库注意版权（Icons8 不可商用）。
- 耗时操作用 `Button.Loading` / `Spin.open` / `Progress` 给反馈，不要自绘"请等待"控件；回调里改控件先判 `InvokeRequired`。
- 大数据量表格开 `VirtualMode` 并显式设置 `RowHeight`；1~2 万行不卡顿。

### B. 迁移专用硬约束（B 类任务）

1. 先跑只读侦察：`scripts/Scan-WinFormsToAntdUI.ps1 -Path <项目目录>`，得到原生控件清单与高风险调用，作为替换与验收基准。
2. 分批顺序：窗体基类 → `PageHeader` → 布局容器 → 基础控件 → 数据展示（`DataGridView`/`ListView`/`TreeView`）→ 弹窗提示。**一次只改一个窗体并立即运行验证**，改布局比换控件风险高。
3. 事件签名逐个核对：`Select.SelectedIndexChanged` 在 2.5.x / 2.2.x 是 `IntEventHandler`（取 `e.Value`），只有 2.4.x 一度是 `(object sender, int index)`；`Select.SelectedValueChanged` 是 `ObjectNEventHandler`（取 `e.Value`）。`Table.RowHeight` 过小会"有行无字"；2.2.x 的 `SelectedIndex` 含表头偏移。拿不准时用反射列出目标 DLL 的成员（命令见 [`migration/README.md`](references/migration/README.md) 的"先核对版本，再动手"一节）。
4. `MessageBox.Show` 换成 `Modal` / `Message` 后，原有返回值判断必须依然成立（`assets/AntdUIExtensions.cs` 提供了可直接复制的 `ShowConfirm` / `ShowModal` 封装）。
5. 保留原生 `TableLayoutPanel` 的地方：`RowCount` 给足；`AutoSize` 列里不要再套 `FlowLayoutPanel`。
6. 验证时把"看起来不对"变成可断言的检查（布局 `Bounds` 探针、墨迹断言），并反向验证过断言真的会 FAIL。手法见 [`migration/verification.md`](references/migration/verification.md) 与 `scripts/Capture-AntdUIWindow.ps1`。

---

## 4. 来自官方文档的重要提示 🔴

1. **窗口黑白重叠 / 文字与背景对比异常** → 几乎都是没有配置主题切换。先检查是否调用 `Config.Theme().Dark(...).Light(...)`，再核对窗口 `Theme()`。
2. **.NET 10 跟随系统颜色模式**：`Application.SetColorMode(SystemColorMode.System)` 必须在**首次访问 `AntdUI.Config`（或任何 AntdUI 控件）之前**调用；之后设置 `Config.Mode` / `Config.IsDark` 会同步调用 `Application.SetColorMode`。
3. **`SetPrimary` 的调用顺序**：先 `Config.Mode`，后 `Style.SetPrimary`；切主题后重算。
4. **DPI**：① 窗体必须继承 AntdUI 窗口类（`AutoHandDpi = true`）；② .NET Core/5+ 用 `.csproj` 的 `<ApplicationHighDpiMode>PerMonitorV2</ApplicationHighDpiMode>` 或在创建窗体前 `Application.SetHighDpiMode`；.NET Framework 4.7+ 用 `App.config` 的 `System.Windows.Forms.ApplicationConfigurationSection`（manifest 会覆盖 app.config）；③ AntdUI 2.2.10+ 已适配 `AutoScaleMode.Dpi/Font`，无需强制 100% 缩放设计。布局异常排查顺序：确认基类 → 确认 DPI 感知 → 移除 `.Designer.cs` 中的 `AutoScaleMode` → `Config.DpiMode = DpiMode.Compatible`。
5. **字体模糊 / 垂直不居中**：`Config.TextRenderingHighQuality = true`；宋体等字体偏移用 `Config.SetCorrectionTextRendering("Microsoft YaHei UI", "宋体")`。
6. **Modal / Drawer / Popover 内容控件**：浮层会先离屏渲染再淡入，控件构造函数和 `UserControl.Load` 时尺寸/位置/DPI 尚未稳定。让 `Content` 的 UserControl 实现 `AntdUI.ControlEvent`，把启动 `Spin`、动态加子控件、算布局放到 `LoadCompleted()`；关闭释放放在 `Dispose(bool)`。只有 `Content` 本身实现该接口才会被回调。
7. **Popover 嵌套**：让内容控件实现 `AntdUI.ControlPopup`，子级浮层打开期间 `Locked = true` 可阻止外层被误关；子级全部关闭后务必改回 `false`，否则外层永远关不掉。多色彩单行文本用 `Popover.TextRow[]`。
8. **`Modal.Config`**：`Target` 必填（`Form` 已废弃，为空无法使用遮罩）；`OnOk` 回调返回 `false` 可阻止关闭；`Width` 默认 416、`Padding` 默认 24,20、`BtnHeight` 默认 38。
9. **表格单元格焦点样式**全局默认 `TableCellFocusedStyle.None`；可设 `Config.DefaultCellFocusedStyle`。
10. **Modal / Spin / Message 回调异常默认被内部 catch 吞掉**；调试时开启 `Config.ApplicationThreadException = true` 让异常回到 UI 线程重新抛出。
11. **阴影**：`Config.ShadowEnabled`、`ShadowSize`（默认 10）、`ShadowOpacity`（默认 0.2）、`ShadowModeCompatible`（多色阴影兼容模式）。
12. **触屏**：`TouchEnabled`、`TouchThreshold`（默认 20）、`TouchClickEnabled`（把 `WM_POINTER*` 翻译为一次点击；开启后不要再手动投递鼠标消息，否则重复触发 Click）、`TouchKeyboard`。
13. **AOT**：`Table` 对 POCO 行通过 `TypeDescriptor` 反射取值，AOT 下会空白；用 `AntItem[]` / `AntList<AntItem[]>` 行数据（零反射）。`Column` 没有 `GetValue` / `SetValue`。详见 `references/official/AOT.md`。

---

## 5. 开发库内控件（C 类任务摘要）

完整规范与模板见 [`control-development.md`](references/control-development.md)；权威来源是 `references/official/CONTRIBUTING.zh.md` 第 2 章。

- **只做 UI**：库内禁止 HTTP、文件传输、数据库、业务计算；不引入浏览器内核/ORM/日志框架；新增 `PackageReference` 需先与维护者确认；多框架兼容用 `#if`。
- **继承**：`public class MyControl : IControl`，构造函数 `base(ControlType.Default | Select | Button)`。
- **绘制入口**：背景在 `OnDrawBg(DrawEventArgs e)`，内容在 `OnDraw(e)`，用 `e.Canvas` 与 `e.Rect`；**不要在 `OnPaint` 里画业务内容**（会被 `OnDraw` 覆盖）。含 Emoji 的文本用 `MeasureText` / `DrawText`（只接受 `FormatFlags`）。
- **取色**：`Colour.Text.Get(ColorScheme, nameof(MyControl), Name)`；所有像素尺寸乘 `Dpi`；圆角控件重写 `RenderRegion`，否则 Spin 遮罩显示成矩形。
- **滚动 + 触屏**：鼠标事件先用 `&&` 把 `ScrollBar.MouseDownX/Y`、`OnTouchMove`、`OnTouchUp` 串起来，返回 `false` 表示已被滚动消费，业务不再响应。
- **悬停**：`CanMouseMove = true` + 重写 `OnMouseHover`，不要在 `OnMouseMove` 里自己判断悬停并 `Invalidate()`。
- **全局事件**：`IEventListener` + `this.AddListener()`，响应 `EventType.DPI / THEME / LANG / THEME_PRIMARY / WINDOW_STATE`。
- **动画**：`AnimationTask`，打断用 `Dispose()`，控件销毁时必须释放。
- **浮层**：`ILayeredFormOpacity / OpacityDown / ILayeredShadowForm / ILayeredShadowFormOpacity`，实现 `PrintBit()`，刷新用 `Print()`，仅移动用 `PrintCache()`，关闭走 `IClose()`；多级子菜单实现 `SubLayeredForm` 并开启安全三角区。
- **资源**：`Bitmap` / `Brush` / `Pen` / `GraphicsPath` 用完即释放；缓存在 `Dispose(bool)` 释放。新控件放 `src/AntdUI/Controls/`，并在 `example/Demo/` 补示例。

---

## 6. 交付前验证

按 [`checklist.md`](references/checklist.md) 逐项过，并在最终回复末尾给出验证记录：

```
Build:   <精确命令> → 结果
Runtime UI: <实际操作过的行为> / not run（原因）
Designer round trip: <打开/修改/保存/关闭/重开过的窗体> / not run（原因）
Preserved: <刻意未改动的项目策略 / 生成文件>
```

构建成功不等于设计器能打开；没实际打开过就不要声称"设计器已验证"。

---

## 7. 参考文件索引

| 文件 | 何时读 |
|:---|:---|
| [`references/control-index.md`](references/control-index.md) | **自动生成**：当前版本全部公共控件/配置类的清单、源码位置、官方文档链接、属性数量 |
| `references/api/<类名>.md` | **自动生成**：单个类的属性表（说明 / 类型 / 默认值），写代码前核对成员用 |
| `references/official/` | **自动同步**自 `doc/wiki/zh/`：`Config` / `Theme` / `DPI` / `Install` / `SVG` / `AOT` / `UpdateLog`、`Control/*.md`、`Form/*.md`、`CONTRIBUTING.zh.md` |
| [`references/control-development.md`](references/control-development.md) | C 类任务：IControl / Canvas / 滚动条 / 触屏 / 分层窗口 / 事件 / 动画的可复制模板 |
| [`references/designer-contract.md`](references/designer-contract.md) | 写或改 `*.Designer.cs` 时：序列化安全规则与症状修复表 |
| [`references/checklist.md`](references/checklist.md) | 交付前检查；修完 Bug 追加新条目 |
| [`references/controls-quickstart.md`](references/controls-quickstart.md) | 高频控件正确写法：Button / Input / Select / Table / Modal / Message / Notification / Drawer / Spin / Menu / Tree / Tabs / Chart |
| [`references/controls.md`](references/controls.md) | 60+ 控件分类属性参考（属性、方法、枚举） |
| [`references/patterns.md`](references/patterns.md) | 19 个可运行场景模板：登录、后台骨架、CRUD、表单、上传、Tree、主题切换、AOT 绑定、跨线程、EditableTable、Chart、Markdown 对话、AxisChart、TreeSelect |
| [`references/adaptation.md`](references/adaptation.md) | DPI 与响应式布局完整指南 |
| [`references/migration/README.md`](references/migration/README.md) 及同目录 | B 类任务：硬约束、接入、控件映射、API 速查、表格迁移、坑点、响应式、验证 |
| [`references/design.md`](references/design.md) | 界面设计准则（布局、配色、字体、间距） |
| [`references/code-style.md`](references/code-style.md) | 注释方式、命名与封装约束、`V主.次.修.月年日` 版本号规则 |
| [`references/winforms-fundamentals.md`](references/winforms-fundamentals.md) | 通用 WinForms 规则（英文）：异步、数据绑定、可访问性、设计器序列化 |
| `assets/AntdUIExtensions.cs` | 可直接复制进目标项目：全局初始化、跟随系统主题、主题切换按钮、表格明暗配色、MessageBox 替换 |
| `scripts/Scan-WinFormsToAntdUI.ps1` | 迁移前只读侦察扫描 |
| `scripts/Capture-AntdUIWindow.ps1` | 启动并抓取窗口截图，用于视觉验证 |


### 更新本 Skill（仓库维护者）

生成的部分（`references/official/`、`references/api/`、`references/control-index.md`）全部来自仓库根目录的 `AntdUI/` 子模块。在 Skill 仓库根目录执行：

```powershell
pwsh -File .agents/skills/antdui/scripts/Update-Skill.ps1                # 用当前子模块提交重新生成官方文档副本 + API 索引（离线）
pwsh -File .agents/skills/antdui/scripts/Update-Skill.ps1 -Pull          # 先把子模块更新到 AntdUI main 最新提交，再重新生成
pwsh -File .agents/skills/antdui/scripts/Update-Skill.ps1 -Pull -Check   # 只报告会有哪些变化，不写入
```

生成结果与子模块指针一起提交。手写指南（上表中的其它文件）不随脚本变化；上游社区 Skill 已一次性并入，不再同步。

### 来源

官方文档与 API 索引来自 AntdUI 仓库；手写指南中带来源说明的文档一次性并入自 XCool-603/Antd-Skill、mojjiloel/antdui-migration-skill、hekaimeng123/antdui-skill 与 dotnet/skills（winforms-expert），完整署名见仓库根目录 `NOTICE.md`。
