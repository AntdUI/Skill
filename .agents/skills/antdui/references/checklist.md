# 交付前检查清单

> 合并自四个上游 Skill 的验收项。交付前逐条过；每修完一个 Bug，把"导致问题的原因"转成一条新检查项追加到对应分类末尾。

## 1. 构建与设计器

- [ ] 目标框架与 AntdUI 包版本已确认，代码与该版本签名一致（无 `CS0104` 二义性、`CS0029` 转换错误、找不到成员）。
- [ ] 每个 Form / UserControl 都是 `.cs` + `.Designer.cs` + `.resx` 三件套；`InitializeComponent` 中没有流程控制、lambda、局部变量入集合、业务逻辑（见 `designer-contract.md`）。
- [ ] 设计器能打开、保存、关闭、重开；`InitializeComponent` 没被改成设计器无法解析的形式。
- [ ] 若用了 AOT：`PublishAot` 发布通过，`Table` 行数据用 `AntItem[]`，JSON 用源生成。

## 2. 窗口与标题栏

- [ ] 所有窗口继承 `AntdUI.Window` / `BorderlessForm` / `BaseForm`；主窗口用 `Window`，固定尺寸对话框用 `BorderlessForm`（`UseDwm = false`，圆角 + 1px 描边 + 阴影，浅色下边界可见、深色下描边不消失）。
- [ ] 每个窗口顶部是 `PageHeader`：标题、图标、最小化/最大化/关闭按钮风格统一；`Text` 不是空串（否则整条标题栏不绘制）；拖动可移动窗口；最大化/还原正常。
- [ ] **只有主窗体**标题栏有深浅色切换按钮；弹窗/设置框没有。
- [ ] 窗口尺寸与内部控件匹配，没有大面积空白；单一容器到窗口四边距离无明显差异；控件没有全部挤在一起。

## 3. 主题与颜色

- [ ] `Program.cs` 已调用 `Config.Theme().Dark(...).Light(...)`；窗口 `Theme()` 注册了页头、切换按钮、边框色。
- [ ] 深色/浅色来回切换后：无黑白重叠、无残留白底黑字或黑底黑字；标题栏随主题变化；原生控件也跟着变。
- [ ] `Style.SetPrimary` 在 `Config.Mode` 确定之后调用，且每次切换主题后重算。
- [ ] 深色下**表格选中行、Select 下拉选中项、Tabs 激活项、Pagination 当前页**为深色系（如 `#111A2C`），不是浅蓝 `#E6F4FF`；Tree/Menu/Segmented/日期选择/Radio/Switch/Collapse 等选中态抽查不发白。
- [ ] 自己缓存的快照色（`RowSelectedBg`、`FillActive`、`BackActive`、`BackColor`…）在切主题后已重设。
- [ ] 没有写死颜色；品牌色/语义色通过 `Style.SetPrimary` / `Style.LoadCustom` 配置。
- [ ] 配色克制：单页不超过 5 种颜色，主色占比 70% 以上，避免高对比高饱和。
- [ ] 默认样式按钮有可见边框（`BorderWidth = 1F`）；`Ghost` 图标按钮例外。

## 4. 字体与文本

- [ ] 每个 Form / UserControl 都设了 `Font = new Font("Microsoft YaHei UI", 9F)`（正文**不是宋体**），中英文基线一致，标题与正文有层级。
- [ ] `Config.TextRenderingHighQuality = true`；偏移字体已加入 `SetCorrectionTextRendering` 列表。
- [ ] 文本里没有 emoji 豆腐块，图标走 `IconSvg`；自定义 SVG 已移除固定 `fill`。
- [ ] 图标库版权合规（Icons8 不可商用）。

## 5. DPI 与布局

- [ ] 100% / 125% / 150% 缩放下布局不重叠、不裁切；跨屏拖动后正常。
- [ ] 无硬编码 `Location`/`Size` 摆放的业务界面；用 `Dock`/`Anchor` + 主体 `AutoScroll`；`GridPanel.Span`、`FlowPanel`、`StackPanel` 选型正确。
- [ ] 窗口缩小到 `< 768` 时菜单折叠、栅格切单列；小窗口内容不被截断。
- [ ] `Table` / `EditableTable` 开启 `ColumnsMode.Fill`，仅固定列设置 `Width` + `Fixed`。
- [ ] 对话框高度没有在构造时写死，高 DPI 下最后一个控件没被拉伸。
- [ ] 保留的原生 `TableLayoutPanel`：`RowCount` 足够；`AutoSize` 列里没再套 `FlowLayoutPanel`。
- [ ] `.NET 10+` 跟随系统主题时，`Application.SetColorMode(SystemColorMode.System)` 在首次访问 `AntdUI.Config` 之前。

## 6. 表格

- [ ] 两种主题下都**看得见内容**：每行文字正常绘制（`RowHeight` 不过小），列宽填满无异常留白，选中行对比足够。
- [ ] 大数据量已开 `VirtualMode` 并显式设置 `RowHeight`；1~2 万行最大化/缩放/重载不卡顿。
- [ ] 单元格级高亮（`Column.Render` + `CellText.Back`）与整行高亮（`SetRowStyle`）在深色下清晰；**重新绑定数据后高亮仍在**（`Render` 随列重建丢失，绑定后重挂）。
- [ ] 交替行在两种主题下可见且运行中切换主题后自动跟随。
- [ ] 行对齐的多张表：滚动同步、选中同步；表头点击不排序（`SortMode = NONE`）。
- [ ] 行数判断用 `DataTable.DefaultView.Count`（`RowFilter` 后仍正确），不用 `DataGridView.Rows.Count`。
- [ ] 行数据取值用 `e.Record`，不用索引回查列表。

## 7. 交互、异步与弹窗

- [ ] 交互逐项回归：按钮、输入与校验、下拉、勾选/单选联动、分页、表格增删改与选中、弹窗返回值（`DialogResult`）、右键菜单。
- [ ] 事件签名改写后业务分支未被静默改变，尤其 `CheckedChanged`（`e.Value`）、`SelectedIndexChanged`、`CellClick` 的取值来源。
- [ ] 所有原 `MessageBox.Show` 的返回值判断在换成 `Modal` / `Message` 后依然成立。
- [ ] **每个弹窗的"新增"和"编辑"各打开过一次**（编辑分支常见空引用、构造函数同步等异步导致死锁）。
- [ ] UI 线程无 `task.GetAwaiter().GetResult()` / `.Result` / `.Wait()`；对话框构造时的取数已包 `Task.Run`。
- [ ] 耗时操作有加载反馈（`Button.Loading` / `Spin.open` / `Progress`）；遮罩期间点不到底下按钮；回调改控件已判 `InvokeRequired`。
- [ ] `Modal` / `Drawer` / `Popover` 的内容 UserControl 实现 `ControlEvent`，`Spin`、动态子控件、布局计算放在 `LoadCompleted()`。
- [ ] 嵌套 `Popover` 的内容实现 `ControlPopup`，子级关闭后 `Locked` 已复位为 `false`。
- [ ] `Modal.Config.Target` 已赋值（`Form` 已废弃）。

## 8. 库内控件开发（贡献 PR 时）

- [ ] 只做 UI，无 HTTP / 数据库 / 业务逻辑；无新增 `PackageReference`；多框架 API 用 `#if`。
- [ ] 继承 `IControl`，`ControlType` 选对；内容画在 `OnDraw`、背景在 `OnDrawBg`，没在 `OnPaint` 画业务。
- [ ] 取色用 `Colour.Xxx.Get(ColorScheme, nameof(控件), Name)`；像素尺寸乘 `Dpi`；圆角控件重写了 `RenderRegion`。
- [ ] 公开属性有 `[Description]` / `[Category]` / `[DefaultValue]`，setter 判等后 `Invalidate()` + `OnPropertyChanged()`。
- [ ] 列表类控件鼠标事件先用 `&&` 串联 `ScrollBar.MouseXxxX/Y` 与 `OnTouchMove/Up`；悬停用 `OnMouseHover` 而非 `OnMouseMove`。
- [ ] `Bitmap` / `Brush` / `Pen` / `GraphicsPath` / `Font` 用完即释放；缓存在 `Dispose(bool)` 释放；`AnimationTask` 在控件销毁时 `Dispose`。
- [ ] 含 Emoji 文本用 `MeasureText` / `DrawText`；分层窗口实现 `PrintBit()`，关闭走 `IClose()`。
- [ ] 全部 `TargetFrameworks` 编译通过；`example/Demo` 已补示例；浅色/深色、多 DPI 下检查过。
- [ ] 类、公共成员有 XML 注释；代码按逻辑分块；命名见名知意；封装不超过 3 层。
- [ ] 修复类变更已按 `V主.次.修.月年日` 规则更新版本号。

## 9. 验证记录（附在最终回复末尾）

```
Build:            <命令> → 结果
Runtime UI:       <演练过的行为> / not run（原因）
Designer round trip: <打开/修改/保存/关闭/重开过的窗体> / not run（原因）
Preserved:        <刻意未改动的项目策略 / 生成文件>
```

至少有一条**不依赖人眼**的自动化回归（布局 `Bounds` 探针、墨迹断言等），并且反向验证过（故意改坏一次确认断言会 FAIL）。
