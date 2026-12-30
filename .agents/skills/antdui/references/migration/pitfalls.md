> 本文档一次性合并自社区 Skill [mojjiloel/antdui-migration-skill](https://github.com/mojjiloel/antdui-migration-skill)（Apache-2.0，编写基线 AntdUI 2.4.x），已并入本 Skill，不再与上游同步。成员名、事件签名以 [control-index.md](../control-index.md)、[api/](../api/)、[official/](../official/) 为准。

# 迁移常见问题排查

## 编译期

| 现象 | 原因 | 处理 |
|---|---|---|
| `CS0104: "Button" 是"AntdUI.Button"和"System.Windows.Forms.Button"之间的不明确的引用` | 同名类型 | 全部写全限定名（`AntdUI.Button` / `System.Windows.Forms.Button`），或只 `using` 一个命名空间 |
| 找不到 `AntdUI.xxx` | 没引包 / 没 `using AntdUI;` | 引 NuGet 包；文件加 `using AntdUI;` |
| 事件处理方法签名不匹配 | AntdUI 的单值事件用 `VEventArgs<T>` | `checkBox1_CheckedChanged(object sender, AntdUI.BoolEventArgs e)`，值取 `e.Value` |
| `Progress.Value = 100` 无效或异常 | 取值域是 `0F–1F` 的 `float` | 改成 `Value = progress / 100f` |
| 给有返回值的事件挂无返回值的 lambda | `FilterChanged` 返回 `IList<object>?`、`CellEndEdit`/`SetRowStyle`/`ClosingPage` 返回 `bool`/`CellStyleInfo?` | lambda 里 `return` 值 |
| `Config.Font` 报警告 | 已标记 `[Obsolete]` | 用控件自身的 `Font` |
| `Radio`/`Checkbox` 找不到 | 类名是 `Radio`/`Checkbox`（不是 `RadioButton`/`CheckBox`） | 改类名 |
| `CheckState` 找不到 | 用的是 `System.Windows.Forms.CheckState` | 加 `using System.Windows.Forms;` |
| `MessageBox` 返回值改造后逻辑错乱 | `Message` 没有返回值 | 需要判断结果的地方用 `Modal.open(...)` |
| 事件签名对不上、或提示找不到某个 `AntdUI.xxx` 成员 | 抄了别的版本的签名。不同 AntdUI 版本的成员名与事件参数会变：2.2.x 的 `Select.SelectedIndexChanged` 是 `IntEventHandler`（取 `e.Value`），2.4.x 是 `int index`；2.2.x 没有 `Table.GetRow` / `Table.SelectedsReal` / `Table.SelectedIndexChanged` | 先用反射核对项目实际引用的那份 DLL，再照它写（见 SKILL.md「先核对版本，再动手」） |
| `CS0029: 无法将类型"AntdUI.TreeItem[]"隐式转换为"AntdUI.TreeItemCollection"` | `Tree.Items` / `Menu.Items` / `Steps.Items` / `Segmented.Items` / `TreeItem.Sub` / `MenuItem.Sub` 的 setter 只接受强类型集合，**不能赋数组** | 改用 `Add` / `AddRange` / `SetSub(...)`。官方 wiki 把这些属性记作数组类型，是文档与实现不一致 |
| `"GroupSelectItem"不包含采用 2 个参数的构造函数` | 它只有 `()` 和 `(string title)` | `new GroupSelectItem("分组").SetSub(new SelectItem("子项", 11))` |
| 树事件里写 `e.Value` 编译不过 | `SelectChanged` 的参数是 `VMEventArgs<TreeItem>`，节点在 **`e.Item`**；只有 `CheckedChanged`/`BeforeExpand`/`AfterExpand` 用 `e.Value` | 按事件区分。`Menu.SelectChanged` 是 `VEventArgs<MenuItem>` → `e.Value`，而 `Menu.ItemClick` 是 `VMEventArgs` → `e.Item` |

## 设计器

| 现象 | 处理 |
|---|---|
| 工具箱里没有 AntdUI 控件 | 重新生成解决方案 → 重启 VS；仍不行就把 AntdUI 源码项目的 `TargetFrameworks` 裁成项目用的单一框架再生成 |
| 设计器打开报错、控件消失 | `.Designer.cs` 里必须写 `new AntdUI.Input()` 这种全限定名；手写或改错类型会让设计器无法解析 |
| 改了控件大小没反应 | AntdUI 多数控件 `AutoSize` 默认 `false` 但 `AutoSizeMode` 可能是 `None`；确认 `Size` 与父容器布局（`Dock`/`Anchor`） |
| `FormBorderStyle` 设置无效 | `BorderlessForm`/`Window` 自己管理边框，改用 `Resizable`、`Shadow`、`Radius` |
| 设计期布局和高 DPI 下不一致 | `ForceDesignerDpiUnaware=true`（或 VS `/noScale`），保证 100% 缩放设计 |

## 运行期视觉

| 现象 | 原因 | 处理 |
|---|---|---|
| 深色模式下窗体还是白底 | 窗体没继承 AntdUI 窗口基类；或 `Config.Theme().Dark(back, fore)` 没给深色背景/前景；或主题在窗体创建之后才配置 | 继承 `Window` / `BorderlessForm`（或 `BaseForm`），在 `Program.cs` 里于创建窗体前配置 `Theme()`，并显式设置 `Config.IsDark` |
| **窗体已是深色但客户区仍按浅色绘制**（标题栏变深了，内容区还是白的） | 实测 2.2.5：用 `BaseForm` 保留系统标题栏时会出现——`Config.IsDark`、`Style.Db.BgBase`、窗体 `BackColor` 读出来都正确，同进程新建的窗体也是正常深色 | 改用 `Window` / `BorderlessForm` + `PageHeader`，别在 `Config.IsDark`/`Mode`/`Theme()` 上继续折腾（改基类立即生效） |
| **表格"有行没字"**：行和分隔线都画出来了，就是单元格没有文字 | `Table.RowHeight` 过小；实测 2.2.5 下 `< 40` 不绘制单元格文字 | 行高用默认值或 ≥ 40（弹窗里的小列表最容易漏配） |
| 表格右侧一大片留白，或底部冒出横向滚动条 | 列宽之和没铺满表格宽度；`Width = "auto"` 在 2.2.5 不会撑满剩余空间 | `table.AutoSizeColumnsMode = AntdUI.ColumnsMode.Fill`，并给需要的列显式 `Width` |
| **深色下"选中行 / 下拉选中项 / Tabs 激活项"发白、浅底浅字**（同一批控件一起出问题） | `Style.SetPrimary()` 按**调用那一刻的 `Config.Mode`** 生成整套品牌色阶并写进全局色表；如果它在"定模式"之前被调用（常见错法：`Theme().Light().Dark()` → `SetPrimary` → `IsDark = true`），深色下 `PrimaryBg` 仍是浅色值。表格选中行、Select 下拉选中项等都用这张色卡 | 顺序改成"注册配色 → 定模式 → 设品牌色"；运行中切主题后**重新 `Style.SetPrimary(品牌色)`** 再刷新（见 app-integration.md 5.2）。验证技巧：`Style.Set(Colour.PrimaryBg, Color.Red)` 后展开下拉，选中项会变红 |
| 想用 `ThemedTable` 之类硬编码 `RowSelectedBg/Fore` 绕过上面的问题 | 治标：默认值本来就取 `Colour.PrimaryBg`（随主题），硬编码反而覆盖了主题色阶，还要在每次切主题时重设 | 先修品牌色阶顺序；只有要用**非品牌色**做高亮时才显式设色，并在切主题后重设 |
| 想用 `Theme().Call(...)` 监听主题变化、用 `Theme().Button(btn)` 生成切换按钮，结果没反应 | 2.2.5 实测：`Call` 在给 `Config.IsDark` 赋值时**不触发**；`Button(btn)` 是**空实现**（2.4.x 才可用） | 自己挂 `Click`：`Config.IsDark = !Config.IsDark;` + 重算品牌色 + 刷新；或派生 `ThemedPageHeader`，用 `ShowThemeButton` 只给主窗体开（见 app-integration.md 5.1） |
| 弹窗/设置框的标题栏上也冒出了主题切换按钮 | 图省事把带按钮的 `PageHeader` 派生类用到了所有窗体 | **只有主窗体需要**；用 `ShowThemeButton` 开关（默认 false），弹窗保持不带 |
| **无边框对话框在浅色背景下看不出边界**（没有阴影、没有边框，白底贴在浅色主窗体上） | `AntdUI.Window` 只是无边框，**没有阴影/边框属性**；阴影与边框在 `BorderlessForm` 上，而且 `UseDwm = true`（默认）时"颜色、边框、圆角都不生效" | 对话框改用 `AntdUI.BorderlessForm`，并 `UseDwm = false; Shadow = 12; BorderWidth = 1; BorderColor = Style.Get(Colour.BorderColor); Radius = 6;`（见 app-integration.md 4.2）；主窗口保持 `Window` 以保留 DWM 阴影/Snap |
| 把窗体基类从 `Window` 改成 `BorderlessForm` 后编译报 `CS0200: FormBorderStyle 是只读的` | `BorderlessForm.FormBorderStyle` 是只读属性（它自己管理无边框），而设计器里（或**手写的基类 `InitializeComponent` 里**）通常有一行 `this.FormBorderStyle = ...None;` | 把那一行删掉（`Window` 才需要显式设 `None`）。主窗体与对话框共用基类时，记得两个地方都要清 |
| 对话框改成 `BorderlessForm` 后，拖动边缘能改变窗口大小（设置框被拉大） | `BorderlessForm.Resizable` 默认 `true`，阴影区同时充当缩放手柄 | 固定尺寸对话框设 `Resizable = false` |
| **默认按钮看不出边界**（浅色下尤其明显，像一排图标+文字），深色下只是稍好 | `Button.BorderWidth` 默认是 **0**，默认样式按钮根本不画边框；与所在 Panel 的背景色无关 | 照官方 Demo 给按钮补 `BorderWidth = 1F`：默认（白底）按钮必须加，实心 Primary 按钮可加，`Ghost = true` 的图标按钮不加（见 app-integration.md 5.4） |
| 换了一批控件后"选中色都不对"（表格/下拉/Tabs/日期/单选…），逐个改颜色改不完 | 这一批控件共用品牌色阶（`Primary*`），根因只有一个（见上一条 `Style.SetPrimary` 顺序） | 先修品牌色阶顺序，再用 `Style.Set(Colour.PrimaryBg, Color.Red)` 逐个界面验证"变红的都属于品牌色阶类"，不要逐控件硬编码；完整影响面清单见 app-integration.md 5.3 |
| 主题来回切换后，某些控件的选中色/自设颜色停留在旧主题 | 这些是"快照色"属性（`RowSelectedBg`、`FillActive`、`BackActive`、`BackColor`…），不跟主题走 | 能不设就不设；必须设的，在切主题回调里重新赋一次并 `Refresh()`（清单见 app-integration.md 5.3） |
| 想"显示加载遮罩 → 期间做别的事 → 再关掉"，找不到 `Spin.Show/Close` | 2.2.5 只公开了 `Spin.open(control, text, action, end)`（内部 `SpinForm` 不对外），没有手动显隐 API | 把整段工作包进 action：`Spin.open(this, "请等待...", cfg => { 后台查询… }, () => { 回填 UI… })`；原来的 `BackgroundWorker + 自绘进度控件` 可以整体替换掉 |
| `Spin.open` 的 `end` 回调里直接改控件，偶发"跨线程操作控件"异常 | `end` 由 `Task.Factory.StartNew(...).ContinueWith(...)` 触发，**不在 UI 线程** | `end`/`error` 里先 `if (InvokeRequired) BeginInvoke(...); else ...;`（见 api-cheatsheet「Spin」） |
| `Progress.Value = 50` 没反应/进度条几乎为空 | `AntdUI.Progress.Value` 是 `0F–1F`，不是 0–100 | `Value = 百分数 / 100F`；跑马灯（原 `ProgressBarStyle.Marquee`）用 `Loading = true` |
| **表格 1~2 万行时，最大化/缩放/"重新查询后首次显示"要卡几秒** | 非虚拟模式下每次布局都按"行 × 列"构建并绘制全部行；resize 会触发一次全量重建 | `table.RowHeight = 40; table.VirtualMode = true;`（虚拟模式只渲染可见行；实测 2 万行×18 列：首次最大化重绘 982ms → 70ms）。注意 `RowHeight` 必须显式设置 |
| 开了 `VirtualMode` 后担心选中/CellClick/自定义渲染失效 | 这些能力在虚拟模式下都保留（实测回归过） | `SelectedIndex`/`SelectedIndexs` 仍含表头偏移，`SetSelected(DataRow)`/`e.Record`/`Column.Render`/`ScrollLine` 行为不变；只有 `RowHeight` 是硬前提 |
| 大表格滚动/换数据源时仍偶发卡顿 | 逐行动画 + 中途反复布局 + `Render` 里做重活 | `Config.Animation = false`（或 `DisableAnimation("Table")`）；批量改数据时 `PauseLayout = true`；`Render` 保持轻量 |
| 斑马纹（交替行）在深色下特别亮/刺眼，或切主题后不跟随 | `SetRowStyle` 里返回了固定色（`Color.WhiteSmoke` 之类） | 在回调里取主题色板：`BackColor = Style.Get(Colour.FillTertiary)`（想更明显用 `FillSecondary`）——回调每次绘制都执行，所以切换主题后自动跟着变 |
| 想找 `AlternatingRowsDefaultCellStyle` 的等价属性 | `AntdUI.Table` 没有内置斑马纹属性 | 用 `SetRowStyle` 事件：奇数行返回 `CellStyleInfo{ BackColor = ... }`，偶数行返回 `null`（见 table-migration.md 5.6） |
| 点了主题按钮后界面"变了一半"：控件换肤了，表格选中行/自己赋过的颜色没变 | 只有 AntdUI 控件自身的配色随主题走，快照色不会 | 切换时重新套一遍快照色（表格选中行、`SetRowStyle` 返回值、直接赋过的 `BackColor/ForeColor`、原生 `RichTextBox`）再 `Refresh()` |
| 切主题后部分控件没变色 | 控件设了固定 `BackColor`/`ForeColor`，或用了快照型颜色（`RowSelectedBg`、`SetRowStyle` 返回值） | 改用 `Style.Db.*` 主题色或控件级 `ColorScheme`，快照型的颜色在切换回调里重设 |
| 控件挤成一团或过小 | 迁移后没给尺寸，AntdUI 默认尺寸与原生不同 | 补 `Size`/`MinimumSize`/`AutoSize` |
| 布局被放大/错位 | `.Designer.cs` 里残留 `AutoScaleMode`/`AutoScaleDimensions`/`AutoScaleFactor` | 清掉（恢复默认） |
| 字体在高 DPI 下模糊 | 没开 DPI 感知（.NET Framework 没加 `app.manifest`），或窗体没继承 AntdUI 窗口类 | `Application.SetHighDpiMode(HighDpiMode.PerMonitorV2)` 或 `app.manifest`（`dpiAware = true`）；继承窗口基类；开 `Config.TextRenderingHighQuality` |
| 圆角/阴影处出现方角或白边 | 父容器背景色盖不住 | `Panel.AutoContainerBgTransparent`、控件 `ColorScheme` 配合调整 |
| 控件背景透明后闪烁 | 重绘负担 | 父容器开双缓冲；避免在 `Paint` 里做重活 |
| 标题栏和内容区风格割裂（字号、配色、悬停效果不一致） | 还在用系统标题栏，或用普通 `Button` 自己拼最小化/最大化/关闭 | 窗体换 `AntdUI.Window`/`BorderlessForm`，顶部改用 `PageHeader { ShowButton = true }` |
| **控件全换了但界面还是"老程序"**：字是宋体、笔画细、有锯齿 | AntdUI 不管字体，控件字体取 `Control.DefaultFont`，.NET Framework + 中文 Windows 下是宋体 9pt；`Config.Font` 已过时且设了不生效 | 每个 Form / UserControl 的 `InitializeComponent` 加 `this.Font = new System.Drawing.Font("Microsoft YaHei UI", 9F);`，子控件（含原生控件）自动继承；详见 [app-integration.md](app-integration.md) 第 6 节 |
| 界面里中文和英文/数字的基线对不齐 | 同一界面混用了 `宋体` 与 `微软雅黑`/`Microsoft YaHei UI` 两种字体族 | 全项目统一到 `Microsoft YaHei UI`，不要按控件零散指定字体族，只改字号/加粗 |
| 文字里出现空心方框（豆腐块） | 文本里写了 emoji，而 2.2.x 没有 emoji 字体支持（`Config.EmojiFont` 是 2.4.x 的） | 去掉 `Text` 里的 emoji，图标改用 `IconSvg`/`PrefixSvg`/`Image` |
| 换了字体后整个窗体布局被重排/放大 | 窗体还留着 `AutoScaleMode = Font`（或 `AutoScaleDimensions`），改 `Font` 触发了一次自动缩放 | 移除 `AutoScaleMode`/`AutoScaleDimensions`（AntdUI 窗口的 `AutoHandDpi` 负责 DPI 缩放） |
| 换了 `Config.Font` 没反应 | 该属性在 2.4.x 标记 `[Obsolete]` 且源码无引用，2.2.5 实测也无效 | 改用窗体级 `Font`（子控件继承） |
| 窗口顶部出现两个标题栏 | 换成无边框窗体后 `FormBorderStyle` 又被设成了非 `None` | `Window`/`BorderlessForm` 已经是 `None`，删掉原设置 |
| 标题栏不随深色模式变色 | 没注册标题栏配色 | `Theme().Header(header, light, dark)`，或全局 `Config.Theme().Header(light, dark)` |
| 拖动标题栏不能移动窗口 | `DragMove = false`，或标题栏被自绘控件整块盖住 | 打开 `DragMove`；标题栏上的额外控件放进 `header.Controls`，不要覆盖整条标题栏 |
| **`PageHeader.Text` 是空串时，整条标题栏都不绘制**——标题看不见是小事，**最小化/最大化/关闭按钮会一起消失，鼠标也点不到**（实测 2.4.12） | `PageHeader.OnPaint` 里有 `catch {}`：空标题会走进抛异常的分支，异常被吞掉，于是整条标题栏直接跳过绘制 | 标题不由 `PageHeader` 承担时（常见于标题放在左侧 Logo 区），给 `Text` 一个**空格** `" "` 占位，不要留空串。回归办法：截图里断言"标题栏右侧 150px 区域有墨迹"（反向验证过——改回空串断言立刻 FAIL） |
| 标题放在侧边栏 Logo 区时文字被裁掉一半 | 11pt 粗体在 260px 侧栏里刚好放得下十几个汉字，再长就溢出 | 给 Logo 标签开 `AutoEllipsis`，或缩小字号；不要指望它自己换行 |
| `AntdUI.Panel` 设了 `Back` 却完全不上色 | `Back`（圆角背景）要配合 `BackColor` 才会真正填充（实测 2.4.12） | 两个都设：`panel.Back = …; panel.BackColor = …;` |
| 放进原生 `TableLayoutPanel` 的控件**整块不显示**（卡片里什么都没有，也不报错） | `RowCount` 不够：只声明了 1 行却 `Controls.Add` 了多行，多出来的行拿不到样式 → 静默不画 | 先把 `RowCount` / `ColumnCount` 给足，再 `Add`；并用 `RowStyles` 写明每行的 `SizeType` |
| 工具行**整行消失**（左边的复选框和说明文字不见了，只看得见右边的按钮） | `AutoSize` 列里又套了一层 `FlowLayoutPanel`：AutoSize 列的宽度由内容决定，而 `FlowLayoutPanel` 在这种情况下的首选宽度算成 0 | 工具行改成"百分比 + 两个固定宽度"的三列；或去掉 `AutoSize`，用 `Absolute` / `Percent` 显式给宽 |
| 高 DPI 下对话框**最后一个控件被拉得奇高**（开关被拉成一条"蓝色圆弧"） | 表单行是绝对高度，高 DPI 下 AntdUI 把行高整体放大（48 → 60），而构造时给的 `ClientSize` 不跟着放大 → 多出来的空间被 `TableLayoutPanel` 全塞给最后一行 | 对话框高度不要写死：`Load` 时按"行样式 × `Config.Dpi`"重算一次 `ClientSize`；最后一行用 `SizeType.AutoSize` / `Percent`，别让剩余空间全归它 |
| `TreeItem.Badge` 在小尺寸节点上被裁成一个字，还压住副标题 | Badge 的绘制宽度按固定字号算，节点窄的时候放不下 | 用 `SubTitle` 拼"类型 / 权限码 / 内置"这类短标记；`Badge` 只留给真正要强调的计数 |

## 运行期行为

| 现象 | 原因 | 处理 |
|---|---|---|
| 改 `List<T>` 后表格不刷新 | 普通 `List` 不通知 | 用 `BindingList<T>` + `table.Binding(list)`，或改完 `table.Refresh()` |
| 表格里改了对象属性不刷新 | 对象不通知 | 数据类继承 `AntdUI.NotifyProperty`（或实现 `INotifyPropertyChanged`） |
| 单选按钮不再互斥 | AntdUI 的 Radio 按**同一父容器**互斥 | 把互斥的 Radio 放进同一个容器 |
| 后台线程更新 UI 崩溃 | 只有 `Visible`/`Enabled` 自动回 UI 线程 | 其他属性用 `Invoke(() => ...)` |
| `Tooltip.open(...)` 不是悬停提示 | 它是立即弹出 | 悬停提示用 `TooltipComponent`、控件的 `ShowTooltip`（如 `Label`）/ `Table.ShowTip` |
| `Message`/`Notification` 不显示 | 传的 `Form` 为空，或 `ShowInWindow` 配置影响弹出位置 | 传一个已创建的 `Form`；在 `UserControl` 里用 `new AntdUI.Target(this)` 或 `FindForm()` |
| `Spin` 里界面卡死 | `Spin` 的 `action` 是同步委托，直接跑在 UI 线程 | 用 `Spin.open(...)` 的异步重载，或把耗时逻辑放 `Task` 里再回 UI |
| 控件点了没反应 | `Enabled=false`、被上层控件挡住、或 `Table.MouseClickPenetration` 影响 | 检查层级与启用状态 |
| 自定义绘制事件反复触发 | `Draw`/`DrawBg` 里又调用了会触发重绘的方法 | 只做绘制，不做状态修改 |
| 最小化/最大化/关闭点了没反应 | `ShowButton = false`，或窗体没继承 AntdUI 窗口类（`MaxRestore()` 依赖 `BaseForm`） | 继承 `BaseForm`/`Window`/`BorderlessForm`，并设 `ShowButton = true` |
| 无边框窗体无法缩放 | `Resizable = false`，或窗体没继承 AntdUI 窗口类 | 设 `Resizable = true` |
| 扩展方法/弹窗的 owner 参数编译不过（"无法从 Xxx 转换为 `AntdUI.Window`"） | `AntdUI.Window` 是 `BaseForm` 的子类，`BaseForm`（以及 `BorderlessForm` 之外的派生窗体）并不是 `Window` | owner 参数一律用 `System.Windows.Forms.Form`；`Modal.open` 也有 `Form` 重载 |
| 弹窗里的列表"有行没字" | 和运行期视觉里的表格问题同源：弹窗里的表格最容易漏配 `RowHeight`/列宽 | `RowHeight` ≥ 40、`AutoSizeColumnsMode = Fill`、必要时给列显式 `Width` |
| **点第 N 行，结果取到第 N+1 行的数据**；点最后一行取到越界索引（表现为"要点一两次才选中"） | 2.2.x 的 `Table.SelectedIndex` / `CellClickEventArgs.RowIndex` 含表头偏移，比数据索引大 1（表头占了一个索引位） | 取值只用 `e.Record`（数据对象），不要用 `SelectedIndex` 去回查列表 |
| 点击行中间/右侧"没反应"，只有点到文字附近才选中 | 该列设了 `Width`（`"auto"` 或固定值）时，2.2.x 的 `CellClick` 只在文字附近一小块触发 | 列不设 `Width`，用 `AutoSizeColumnsMode = ColumnsMode.Fill` 铺满；需要"点击整行选中"时尤其注意 |
| `Column.Render` 里拿到的 `rowIndex` 对不上业务行号 | 记错了索引口径 | `Render` 的 `rowIndex` 是 **0 基数据行索引**；而 `SelectedIndex`/`SelectedIndexs`/`ScrollLine 的行号`都含表头偏移（首行数据 = 1）。单元格高亮用前者，选中/滚动用后者 |
| `Cells[].Style.BackColor` 改完不起作用 / 找不到 `Cells` | `AntdUI.Table` 没有 Cell 集合 | 单元格级样式用 `Column.Render` 返回 `new CellText(text, fore) { Back = ... }`；整行样式用 `SetRowStyle` 事件 |
| 挂了 `Column.Render` 之后重新绑定数据，高亮又没了 | 重新绑定会重建 `ColumnCollection`，`Render` 随之丢失 | 把"绑定 + 挂 Render"封成一个方法，每次绑定后重新挂 |
| 调用 `table.OnValueYChanged(value)` 想让表滚到某个位置，但视图没动 | `OnValueYChanged` 只是"滚动位置已变化"的通知钩子，不负责滚动 | 真正滚动用 `table.ScrollLine(行号, true)`（行号含表头偏移）；像素换算 `row = round(valueY / RowHeight) + 1` |
| 两张行对齐的表滚动/选中不同步 | `DataGridView` 的 `Scroll`/`CurrentCellChanged` 在 AntdUI 里没有等价事件 | 继承 `AntdUI.Table` 重写 `OnValueYChanged` 暴露事件做滚动联动；`SelectIndexChanged`（程序化赋值也会触发）+ `SetSelected(DataRow, false)` 做选中联动，两边都要加防递归标志位 |
| 点了表头之后两张对齐的表错位 | AntdUI 允许点表头排序，`DataGridViewColumnSortMode.Programmatic` 的等价写法没搬过来 | `foreach (var c in table.Columns.ToArray()) c.SortMode = AntdUI.SortMode.NONE;` |
| 改了 `DataTable` 里的值，表格不刷新 | 数据源是普通 `DataTable`，不通知 | 重新绑定 `DataSource`，或 `table.Refresh()`（`List<T>` 同理，用 `BindingList<T>` + `Binding` 才自动刷新） |
| 表头排序/筛选后业务行号全乱 | 用行索引当业务标识 | 一律用 `e.Record`（行对象）或 `DataRow` 本身做标识；筛选用 `DataView.RowFilter` + 重新绑定，`DefaultView.Count` 才是筛选后的行数 |
| **点了"新增/编辑"按钮，窗口永远不出来，整个程序像卡死** | 对话框构造函数里在 UI 线程上同步等异步：`GetTreeAsync().GetAwaiter().GetResult()`。`await` 的续体要排回 UI 线程，而 UI 线程正卡在等结果，两边互等 → 死锁。编辑弹窗常常要拉父级列表/权限树，最容易踩 | 构造对话框时的同步取数一律包一层 `Task.Run(() => …).GetAwaiter().GetResult()`（异步链落在没有同步上下文的线程池），或把取数挪进 `Load`/`Shown` 里 `await`。建议统一封一个 `Sync.Run(Func<Task<T>>)`。**这条编译期查不出来，只有真的点开弹窗才炸** |
| 弹出的对话框不在主窗体之上 / 任务栏里多出一个窗口 | `ShowDialog()` 没传 owner | 统一 `ShowDialog(FindForm())`（在 UserControl 里尤其要 `FindForm()`） |

## 网上抄来的代码：这些 API 不存在

第三方 skill / 博客里的 AntdUI 示例错误率很高，很多写法"看起来很像真的"。下面这些成员在 **2.4.12 中不存在**，抄了必然编译不过（已用反射逐条核对）：

| 错误写法 | 正确写法 | 备注 |
|---|---|---|
| `button.ImageSvg = ...`、`menuItem.ImageSvg = ...` | `IconSvg` | `ImageSvg` 只有 `Avatar` 有 |
| `AntdUI.SvgDb.SearchOutlined`、`SvgDb.TagsFill`、`SvgDb.IcoUser` | `IconSvg = "SearchOutlined"`（图标名是**字符串**）；内置常量只有 `SvgDb.Ico*` 那一批 | `SvgDb` 只有 `IcoAppClose`…`IcoBorder` 约 30 个字段，外加 `Custom`/`Emoji` 字典 |
| `AntdUI.Config.Mode = TMode.Auto`（想跟随系统） | 自己读注册表 `AppsUseLightTheme`，见 `assets/AntdUIExtensions.cs` 的 `ApplySystemTheme()` | `TMode` 只有 `Light`/`Dark`，没有 `Auto` |
| `AntdUI.Modal.openAsync(...)` | `Modal.open(...)`，同步返回 `DialogResult` | 没有 async 版本 |
| `string key = AntdUI.Message.loading(this, "加载中")` | `Message.loading(this, "加载中", cfg => { ... })`，关闭用 `Message.close_id(id)`（id 用 `Config.ID` 指定） | `loading` 必须给回调、返回 `void`，也没有两参重载 |
| `AntdUI.Message.close(key)` | `Message.close_id(key)` | |
| `new AntdUI.Notification.Config(form, "标题", "内容")` | 简单场景直接用 `Notification.open(form, "标题", "内容")`；要用 `Config` 最少给五个参数：`new Notification.Config(form, "标题", "内容", TType.Info, TAlignFrom.TR)` | 没有 `(form, title, text)` 这个重载 |
| `Notification.Config { Duration = 4500 }` | `AutoClose = 4`，**单位是秒**，`0` 表示不自动关闭 | 没有 `Duration` |
| `new AntdUI.TabPage("首页")` | `new AntdUI.TabPage { Text = "首页" }` | `TabPage` 只有无参构造 |
| `table.RowDoubleClick` | `table.CellDoubleClick`，行对象取 `e.Record` | |
| `AntdUI.WindowBar` | `AntdUI.PageHeader` | `WindowBar` 已从库中移除 |
| `AntdUI.DefaultLocalizationProvider` | 实现 `AntdUI.ILocalization` 后赋给 `Localization.Provider` | 库里没有这个类型 |
| `input.Variant = TVariant.Underline / Filled / Borderless` | `TVariant.Outlined` 或 `TVariant.Underlined` | 只有两个值 |
| `ColumnsMode.None` / `ColumnsMode.Header` | `ColumnsMode.Auto` / `ColumnsMode.Fill` | 只有两个值 |
| `new GridPanel { Column = 2 }`、`new FlowPanel { Wrap = true }` | `GridPanel { Span = "50% 50%" }`；`FlowPanel { Align = TAlignFlow.Left }`（本来就自动换行） | 布局容器没有这些属性 |

结论：**任何来自第三方文章的 API，先用 SKILL.md 里的反射命令核对一遍再抄。**

## 逻辑等价性检查（容易静默改错）

1. **事件里的取值来源**：原来 `if (checkBox1.Checked)` 之类的判断，迁移后如果写进 `CheckedChanged`，语义可能变成"值已经变了"。用 `e.Value` 明确控制。
2. **表格行标识**：原来用 `RowIndex` 当业务 id，迁移后行会因排序/筛选变化，改用 `e.Record`。
3. **`MessageBox` 的取消分支**：`Modal.open` 返回 `DialogResult.OK`/`Cancel`/`None`，确认每个 `if` 都覆盖到。
4. **`Progress` 的 100 倍**：所有赋值和比较都要从 0–100 改成 0–1。
5. **`DateTimePicker.Value` 变成可空**：`DateTime?` 需要处理 `null`。
6. **`ComboBox.SelectedItem` 变成 `SelectedValue`**：原来存的是对象还是索引，迁移后要一致。
7. **窗口标题的载体变了**：原来 `this.Text = "xxx"` 在无边框窗体上不再显示，要改成 `header1.Text = "xxx"`；同理 `MaximizeBox`/`MinimizeBox`/`ControlBox` 的开关语义迁移到 `PageHeader` 的同名属性上。
8. **`MessageBox` 的阻塞语义丢了**：`MessageBox.Show` 会阻塞到用户点击为止，`AntdUI.Message.*` **不阻塞**。凡是"弹提示 → 紧接着执行后续逻辑"的地方，要么改用 `Modal`，要么把后续逻辑放进 `Message` 的配置回调；批量替换时优先用 `assets/AntdUIExtensions.cs` 里语义一一对应的 `ShowInfo/ShowConfirm`。
9. **"新增"和"编辑"两条分支要对称初始化**：两个分支共用一个构造/初始化函数时，新增分支创建的控件（例如只在 `if (isCreate)` 里 `new` 出来的输入框）在编辑分支也要创建，否则编辑时 `NullReferenceException`。这类错误**编译期和"点开新增"都测不出来**，只有点开编辑才炸——迁移完务必把每个弹窗的"新增"和"编辑"都各开一次。
