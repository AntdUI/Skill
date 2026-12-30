> 本文档一次性合并自社区 Skill [mojjiloel/antdui-migration-skill](https://github.com/mojjiloel/antdui-migration-skill)（Apache-2.0，编写基线 AntdUI 2.4.x），已并入本 Skill，不再与上游同步。成员名、事件签名以 [control-index.md](../control-index.md)、[api/](../api/)、[official/](../official/) 为准。

---
name: antdui-migration
description: 把既有 .NET WinForms 程序的原生 System.Windows.Forms 界面重构为 AntdUI（Ant Design 风格的 WinForm 控件库）时使用。覆盖控件替换映射、Designer/代码改写、窗体基类与主题/DPI 接入、表格与表单迁移、迁移后的编译与运行验证。不适用于 WPF/Avalonia/MAUI/Blazor，也不适用于修改 AntdUI 库自身源码。
---

# 用 AntdUI 重构 WinForms 界面

AntdUI 是纯 GDI 自绘的 WinForms 控件库，控件完全接管绘制与交互。它**不是换肤库**：控件类型、属性语义、事件参数、窗口基类都要真正替换，只把 `new` 后面的类名改掉通常编译不过或行为不对。

## 六条硬约束

1. **同名控件必须消歧。** AntdUI 中存在 `Button`、`Label`、`Panel`、`Checkbox`、`Radio`、`Tooltip`、`ContextMenuStrip`、`Table` 等与原生同名的类型。改写后的文件要么统一用 `AntdUI.Button` 这类全限定名，要么在文件头加 `using AntdUI;` 并把原生引用写成 `System.Windows.Forms.X`。Designer 文件由设计器生成，优先让代码里带 `AntdUI.` 前缀。
2. **窗口要换成 AntdUI 的基类，并按窗口类型选对基类。** 主题随全局自动切换、DPI 自适应、无边框与阴影这些能力只有继承 `AntdUI.Window` / `AntdUI.BorderlessForm`（下限是 `AntdUI.BaseForm`）才生效。选型：**主窗口/可缩放窗口用 `AntdUI.Window`**（DWM 原生阴影 + 贴边 + Snap）；**固定尺寸的对话框用 `AntdUI.BorderlessForm`** 并关掉 `UseDwm` 以启用自绘阴影/边框/圆角——`Window` 没有阴影和边框属性，浅色背景下白底对话框的边缘会看不清（见 [references/app-integration.md](app-integration.md) 4.2）。把 AntdUI 控件放进普通 `System.Windows.Forms.Form` 能显示，但拿不到这些能力，`PageHeader` 的最大化/还原按钮也无法与窗口状态同步。

   > 实测（AntdUI 2.2.5）：用 `BaseForm` 保留系统标题栏时，出现过"`Config.IsDark`、`Style.Db.BgBase`、窗体 `BackColor` 读出来都已是深色，客户区却仍按浅色绘制"的情况（同一进程里新建的窗体又是正常的深色）；改用 `Window`/`BorderlessForm` + `PageHeader` 后立即正常。所以除非确实要保留系统标题栏，优先用后两者；在 `Config.IsDark`/`Theme()`/`Mode` 上反复折腾通常解决不了这个问题。
3. **标题栏一律用 `PageHeader`，不要保留系统标题栏。** 窗口标题、图标、最小化/最大化/关闭按钮、拖动、返回键都交给 `AntdUI.PageHeader`：窗体用 `BorderlessForm`/`Window`（或 `FormBorderStyle = None`），顶部放 `PageHeader { Dock = DockStyle.Top, ShowButton = true, ShowIcon = true }`，再用 `Theme().Header(header, light, dark)` 注册标题栏配色。继续用系统标题栏、或用普通 `Button` 自己拼三个窗口按钮，都会让标题栏的字号、配色、悬停效果和深色模式与内容区脱节——这是"改完还是不像 AntdUI"的主要原因。只有确实不需要自定义标题栏的固定尺寸工具窗口才保留系统标题栏。

   深浅色切换按钮按官方 Demo 放在标题栏右上角（`Dock = Right` 的 Ghost 按钮 + Sun/Moon 双图标），但**只给主窗体加**：`ShowDialog` 弹出的对话框/设置框/预览框都不要加（主题是全局的，弹窗标题栏窄且生命周期短）。见 [references/app-integration.md](app-integration.md) 5.1。
4. **属性与事件语义不完全等价，必须逐个核对。** 例如 `Progress.Value` 是 `0F–1F`（不是 0–100）；`Checkbox`/`Radio`/`Switch` 的 `CheckedChanged` 参数是 `BoolEventArgs`，取值要用 `e.Value` 而不是读控件的 `Checked`；`Table.CellClick` 给的是 `TableClickEventArgs`（`e.Record` / `e.RowIndex` / `e.ColumnIndex`）；`Select.SelectedIndexChanged` 的参数是 `int index`。

5. **字体必须显式统一，不能吃系统默认。** AntdUI 不管字体（`Config.Font` 已过时且无效），控件字体走 WinForms 的 `Control.DefaultFont`：.NET Framework + 中文 Windows 下就是**宋体 9pt**，这就是"控件都换了但界面还是老程序"的第二个原因。做法是每个 Form / UserControl 的 `InitializeComponent` 里加 `this.Font = new System.Drawing.Font("Microsoft YaHei UI", 9F);`（子控件连同原生控件一起继承），并保留 `TextRenderingHighQuality` + `SetCorrectionTextRendering("Microsoft YaHei UI", "宋体")`。详见 [references/app-integration.md](app-integration.md) 第 6 节。

6. **`Style.SetPrimary` 必须在"模式确定之后"调用，并且切主题后要重算。** 它按调用时的 `Config.Mode` 生成整套品牌色阶、写进**与模式无关的全局色表**，之后切模式不会重算；而表格选中行、Select 下拉选中项、Tabs 激活项、Pagination 当前页等都用这张色卡。顺序写错（先 `SetPrimary` 再 `IsDark = true`）会让深色下这一大批控件"浅底浅字"。口诀：**注册配色 → 定模式 → 设品牌色**；运行中每次切主题后再 `SetPrimary(品牌色)` 一次。详见 [references/app-integration.md](app-integration.md) 5.2。

## 先核对版本，再动手

不同 AntdUI 版本的成员名与事件签名会变，**以项目实际引用的那一份 DLL 为准**，不要照抄本文档示例里的签名。已知差异举例：

- `Select.SelectedIndexChanged`：2.5.x 与 2.2.x 是 `IntEventHandler`（只有 2.4.x 一度是 `(object sender, int index)`） → `(object sender, IntEventArgs e)`，取 `e.Value`。
- `Table.GetRow(i)` / `Table.SelectedsReal()` / `Table.SelectedIndexChanged` / `Table.SetEmptyImageSvg(...)`：2.2.x 里不存在，行数据要靠自己的 `BindingList<T>` 维护。
- `Table.RowHeight`：2.2.x 下小于 40 时**不绘制单元格文字**（行与分隔线照常画，表现为"有行没字"）。
- `Table.SelectedIndex` / `CellClick 的 RowIndex`：2.2.x 含表头偏移，**比数据索引大 1**（点最后一行会得到越界索引）。行选择取值一律用 `e.Record`，不要用索引回查列表。
- `Table` 的列一旦设了 `Width`（`"auto"` 或固定值），2.2.x 下**点击只有文字附近一小块触发 `CellClick`**；整行可点的做法是**列不设 `Width`** + `AutoSizeColumnsMode = ColumnsMode.Fill`。

动手前先跑一条反射命令，把目标 DLL 的可用成员列出来：

```powershell
$dll = '..\packages\AntdUI.<版本>\lib\net40\AntdUI.dll'   # 或项目 bin\Debug\AntdUI.dll
$asm = [Reflection.Assembly]::LoadFrom((Resolve-Path $dll))
$t   = $asm.GetType('AntdUI.Table')
$t.GetProperties([Reflection.BindingFlags]'Public,Instance') | % { $_.PropertyType.Name + ' ' + $_.Name }
$t.GetEvents() | % { $_.Name + ' : ' + $_.EventHandlerType.Name }
$t.GetMethods([Reflection.BindingFlags]'Public,Instance') | % { $_.Name } | Sort-Object -Unique
```

事件是**嵌套委托类型**时（如 `Table.CheckEventHandler`、`Table.SetRowStyleEventHandler`），设计器里要写全名 `new AntdUI.Table.CheckEventHandler(...)`，处理函数的参数类型也要用对应的 `TableCheckEventArgs` / `TableSetRowStyleEventArgs`。

## 工作流

1. **侦察（只读）。** 先跑 `scripts/Scan-WinFormsToAntdUI.ps1 -Path <项目或解决方案目录>`，得到原生控件清单、出现次数、代表文件和高风险调用；再人工确认这次要覆盖哪些窗体/用户控件。这份清单同时作为后续替换和验收的基准。
2. **接入骨架。** 加 NuGet 包、改 `Program.cs` 全局初始化、把目标窗体基类换成 AntdUI 窗口类、把原标题栏换成 `PageHeader`、处理 DPI 相关设置。见 [references/app-integration.md](app-integration.md)。
3. **分批替换。** 顺序为：窗体基类 → 标题栏（`PageHeader`）→ 布局容器（`Panel` / `FlowLayoutPanel` / `TableLayoutPanel` / `SplitContainer` / `TabControl`）→ 基础控件（`Button` / `Label` / `TextBox` / `CheckBox` …）→ 数据显示（`DataGridView` / `ListView` / `TreeView`）→ 弹窗与提示（`MessageBox` / `ToolTip` / 对话框）。标题栏排在容器之前，因为它决定内容区的高度和配色基线；其余部分遵循先容器后子控件，让布局问题尽早暴露。

   换容器时顺手处理"写死的坐标"：AntdUI 控件的默认尺寸和原生不同，逐个 `Location`/`Size` 摆出来的界面换完控件就会错位。要跟随窗口缩放的窗体改成 `Dock`/`Anchor` + 主体 `AutoScroll`（见 [references/responsive-layout.md](responsive-layout.md)），固定尺寸的对话框保持原样即可。**改布局比换控件风险高，一次只改一个窗体并立即运行验证。**
4. **逐控件映射改写。** 用 [references/control-mapping.md](control-mapping.md) 查替换目标与差异点，用 [references/api-cheatsheet.md](api-cheatsheet.md) 写 AntdUI 侧代码。`DataGridView` / `ListView` 这类大改见 [references/table-migration.md](table-migration.md)。
5. **主题、字体与 DPI。** 配置全局明暗方案与品牌色，让每个窗体随全局主题切换（顺序：注册配色 → 定模式 → `SetPrimary`，切主题后重算品牌色）；给每个窗体/用户控件设统一字体（`Microsoft YaHei UI`，见 [references/app-integration.md](app-integration.md) 第 6 节）；给主窗体标题栏加深浅色切换按钮；补齐 DPI 处理。
6. **验证。** 编译 → 运行 → 逐项过下面的验证清单。桌面程序"看不见就断言不了"，自动抓图与探针手法见 [references/verification.md](verification.md)；想把视觉问题变成可重复执行的断言（布局 `Bounds` 探针、墨迹断言、命令行自检模式），看该文档第 6 节。

按窗体（或用户控件）分批推进，每批都保证可编译可运行，比整仓一次性替换更容易定位问题。遇到编译报错、界面异常、事件不触发、刷新不及时，查 [references/pitfalls.md](pitfalls.md)。

## 参考文件

| 文件 | 何时读 |
|---|---|
| [references/app-integration.md](app-integration.md) | 开始接入时：安装、`Program.cs` 初始化、窗体基类、主题、字体与文本渲染、DPI、线程与本地化 |
| [references/control-mapping.md](control-mapping.md) | 做替换时：原生控件 → AntdUI 控件/属性/事件映射，含没有对应项时的处理 |
| [references/api-cheatsheet.md](api-cheatsheet.md) | 写 AntdUI 代码时：常用控件属性、集合类型、事件、弹窗 API 速查 |
| [references/table-migration.md](table-migration.md) | 迁移 `DataGridView` / `ListView` / `TreeView` 等数据展示控件时 |
| [references/pitfalls.md](pitfalls.md) | 排查编译错误、布局异常、事件签名、刷新与设计器问题时 |
| [references/verification.md](verification.md) | 迁移后验证时：编译、启动抓图、探针程序、交互回归的具体做法 |
| [references/responsive-layout.md](responsive-layout.md) | 界面用了写死坐标、窗口缩放/最大化后错位、低分辨率被截断时：`Dock`/`Anchor` 改法、容器选型、响应式断点 |
| [assets/AntdUIExtensions.cs](../../assets/AntdUIExtensions.cs) | 需要现成的封装时直接复制进目标项目（改命名空间）：全局初始化、跟随系统主题、主题切换按钮、表格明暗配色、`MessageBox` 替换方法 |

参考文件按 AntdUI 2.4.x（本仓库 `2.4.12`）整理。若目标项目能访问 AntdUI 源码仓库，`doc/wiki/zh/` 里按控件拆分的文档是最新权威说明；出现冲突时以源码和官方文档为准。

## 提交前验证

- 编译通过，没有 `CS0104`（类型二义性）、`CS0029`（类型转换）、找不到成员这类错误。
- 每个迁移过的窗体都能打开、关闭、缩放；100% / 125% / 150% 缩放下布局不重叠、不裁切。
- 每个窗体顶部是 `PageHeader`：标题、图标、最小化/最大化/关闭按钮风格统一，拖动标题栏能移动窗口，深色模式下标题栏随主题一起变化。没有残留系统标题栏。
- 对话框（含"票据关联"这类可缩放的数据对话框）都有清晰边界：圆角 + 1px 描边 + 柔和阴影，浅色背景下也能看出窗口范围，深色下描边不会消失（`BorderlessForm` + `UseDwm=false`，见 app-integration.md 4.2）；同时确认最大化/还原、缩放仍正常。
- 字体已统一：正文 **不是宋体**（`Microsoft YaHei UI`，每个窗体/用户控件都设了 `Font`），中英文基线一致；标题字号与正文有明确层级；文本里没有 emoji 豆腐块（图标走 `IconSvg`）。
- 深色/浅色切换后，控件与窗体背景一致，没有残留的白底黑字或黑底黑字。
- **只有主窗体**的标题栏有主题切换按钮（弹窗/设置框不应有）；点击后整个窗体跟着变（含原生控件），来回切换不残留旧配色。
- 切主题不串色：深色下**表格选中行、Select 下拉选中项、Tabs 激活项**等底色应为深色系（如 `#111A2C`），而不是浅蓝 `#E6F4FF`。出现"浅底浅字"先查 `Style.SetPrimary` 的调用顺序与"切主题后是否重算"（app-integration.md 5.2）。
- 按 app-integration.md 5.3 的清单抽查过其它"选中态"控件（Tree/Menu/Segmented/日期选择/Radio/Switch/Pagination/Collapse…）：深色下都不发白；自己写过的快照色（`RowSelectedBg`、`FillActive`、`BackActive`、`BackColor`…）在切主题后已重设。
- 默认样式的按钮都有可见边框（`BorderWidth = 1F`，见 app-integration.md 5.4）；`Ghost` 图标按钮例外。
- 耗时操作有加载反馈：原来"自绘的请等待/进度控件"已删除，改用 `AntdUI.Spin` 遮罩（`Spin.open`），遮罩期间点不到底下的按钮；`end`/`error` 回调里改控件已做 `InvokeRequired` 判断。
- 表格在两种主题下都**看得见内容**：每行文字正常绘制（注意 `RowHeight` 过小会导致"有行无字"）、列宽填满没有异常留白、选中行的高亮与文字颜色对比足够。
- 单元格级高亮（`Column.Render` + `CellText.Back`）与整行高亮（`SetRowStyle`）在深色主题下都清晰；**重新绑定数据后高亮仍在**（`Render` 会随列重建丢失，要在绑定后重挂）。
- 行对齐的两张表：滚动其中一张，另一张同步到同一行；选中其中一张，另一张同步选中同一行；点表头不会排序打乱对齐（`SortMode = NONE`）。
- **大数据量表格已开 `VirtualMode`**（`RowHeight` 显式设置）：1~2 万行时最大化/缩放/重新加载不卡顿（实测首次最大化重绘 982ms → 70ms）。
- 交替行（斑马纹）在浅色/深色下都可见、对比柔和，**运行中切换主题后自动跟随**（用 `SetRowStyle` + `Style.Get(Colour.FillTertiary)`，见 table-migration.md 5.6）。
- `DataGridView.Rows.Count` 这类判断已换成 `DataTable.DefaultView.Count`，`RowFilter` 之后的数量仍然正确。
- 交互逐项回归：按钮点击、输入与校验、下拉选择、勾选/单选联动、分页、表格增删改与选中、弹窗返回值（`DialogResult`）、右键菜单。
- 原代码里所有 `MessageBox.Show` 的返回值判断，在换成 `Modal` / `Message` 后依然成立。
- 事件签名改写后业务分支没有被静默改变，尤其是 `CheckedChanged`、`SelectedIndexChanged`、`CellClick` 的取值来源。
- 设计器仍能正常打开，`InitializeComponent` 没被改成设计器无法解析的形式。
- **每个弹窗的"新增"和"编辑"都各打开过一次。** 编辑分支常见两类只在运行时才炸的问题：只在新增分支创建的控件导致空引用；构造函数里同步等异步导致死锁（窗口永远不出来）。只测"新增"测不出来。
- UI 线程上没有 `task.GetAwaiter().GetResult()` / `.Result` / `.Wait()`，对话框构造时的同步取数已包 `Task.Run`（见 app-integration.md 第 9 节）。
- `PageHeader.Text` **不是空串**（空串会让整条标题栏连同最小化/最大化/关闭按钮一起不绘制）；标题不放在 `PageHeader` 上时用空格占位。
- 保留原生 `TableLayoutPanel` 的地方：`RowCount` 已给足（不够时控件静默不显示）、`AutoSize` 列里没有再套 `FlowLayoutPanel`（会算成 0 宽，整行消失）。
- 对话框高度没有在构造时写死，高 DPI 下最后一个控件没有被拉伸（见 app-integration.md 第 7 节）。
- 至少有一条**不依赖人眼**的自动化回归（布局 `Bounds` 探针、标题栏墨迹断言等），并且**反向验证过**（故意改坏一次，确认断言真的会 FAIL）。做法见 [references/verification.md](verification.md) 第 6 节。
