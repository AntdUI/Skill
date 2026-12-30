> 本文档一次性合并自社区 Skill [mojjiloel/antdui-migration-skill](https://github.com/mojjiloel/antdui-migration-skill)（Apache-2.0，编写基线 AntdUI 2.4.x），已并入本 Skill，不再与上游同步。成员名、事件签名以 [control-index.md](../control-index.md)、[api/](../api/)、[official/](../official/) 为准。

# 原生 WinForms → AntdUI 控件映射

所有 AntdUI 控件在 `AntdUI` 命名空间下，基类是 `AntdUI.IControl`（继承 `System.Windows.Forms.Control`）。

## 1. 先消歧：与原生同名的类型

下面这些类型在 `AntdUI` 与 `System.Windows.Forms` 中同名，两个 using 同时在作用域内会 `CS0104`：

| 冲突类型 | 说明 |
|---|---|
| `Button`、`Label`、`Panel` | 最常撞，逐处改成 `AntdUI.Xxx` |
| `ContextMenuStrip` | **AntdUI 里是静态类**，不是控件（见第 5 节） |
| `FolderBrowserDialog` | AntdUI 自己实现了一个选目录对话框 |

另外有三个只是大小写/单词不同、不会报错但极易写错的：

| 原生 | AntdUI |
|---|---|
| `CheckBox` | `Checkbox` |
| `RadioButton` | `Radio` |
| `ToolTip` | `Tooltip` / `TooltipComponent` |

## 2. 主映射表

| 原生控件 | AntdUI 控件 | 迁移要点 |
|---|---|---|
| 系统标题栏（`Text` + 最小化/最大化/关闭按钮） | `AntdUI.PageHeader` | 优先项：窗体换 `Window`/`BorderlessForm` 去掉系统标题栏，顶部放 `PageHeader { Dock = Top, ShowButton = true }`，见下面"窗口标题栏"一节 |
| `Button` | `AntdUI.Button` | 事件同名；加 `Type`（`TTypeMini.Primary`/`Success`/`Error`/`Warn`/`Info`）、`Shape`（`TShape.Round`/`Circle`）、`Ghost`、`IconSvg`、`Radius`。**`BorderWidth` 默认 0，默认样式按钮没有边框（浅色下几乎看不见），要显式 `BorderWidth = 1F`**（Demo 里每个按钮都这么写）。仍实现 `IButtonControl`，`DialogResult` 可用 |
| `Label` | `AntdUI.Label` | 默认 `TextAlign = MiddleLeft`、`TextMultiLine = true`；`AutoSize` 默认 false，靠设计器尺寸或显式设置 |
| `LinkLabel` | `AntdUI.HyperlinkLabel` | 链接文本/超链接复选框分别用 `HyperlinkLabel` / `HyperlinkCheckbox` |
| `TextBox` | `AntdUI.Input` | `Multiline`、`WordWrap`、`PlaceholderText`、`ReadOnly`、`MaxLength`、`PasswordChar`、`UseSystemPasswordChar` 都在；`TextChanged` 同名 |
| `TextBox`（带前缀/后缀/清除） | `AntdUI.Input` | 用 `PrefixSvg`/`SuffixSvg`/`Prefix`/`Suffix`、`AllowClear`，不用再拼 Panel |
| `RichTextBox`（富文本/RTF） | ❌ 无对应 | 保留原生控件；若只是多行纯文本，换成 `Input.Multiline = true` |
| `MaskedTextBox` | `AntdUI.Input` + `VerifyChar` | 用 `VerifyChar`/`VerifyKeyboard` 事件做输入拦截与替换 |
| `ComboBox`（`DropDownList`） | `AntdUI.Select` | `Items` 元素用 `new SelectItem(text, tag)` 或 `new SelectItem(text, svg)`；`SelectedIndex` / `SelectedValue`；行内搜索用 `FilterChanged` |
| `ComboBox`（可输入） | `AntdUI.Select` | `Select` 继承 `Input`，可输入 + 下拉；纯下拉建议加 `DropDownArrow`、`List` 样式 |
| `CheckBox` | `AntdUI.Checkbox` | `Checked` / `CheckState` / `AutoCheck`；`CheckedChanged` 参数是 `BoolEventArgs`（读 `e.Value`） |
| `RadioButton` | `AntdUI.Radio` | **同一父容器内的 Radio 自动互斥**（源码行为），不需要 `GroupBox` 包裹即可互斥 |
| `CheckedListBox` | `AntdUI.SelectMultiple`（`CheckMode = true`）或 `Table` + `ColumnCheck` | 无一一对应 |
| `ListBox` | `AntdUI.Table`（或 `VirtualPanel`） | 无 `ListBox` 等价物；见 [table-migration.md](table-migration.md) |
| `NumericUpDown` / `DomainUpDown` | `AntdUI.InputNumber` | `Value` 是 `decimal`，`Minimum`/`Maximum` 是 `decimal?`，另有 `DecimalPlaces`、`Increment`、`ThousandsSeparator`；`InputNumber` 继承 `Input` |
| `DateTimePicker`（日期） | `AntdUI.DatePicker` | `Value` 是 `DateTime?`；`Format` 默认 `yyyy-MM-dd`；`Picker`（`TDatePicker.Date/Time/DateTime`）、`MinDate`/`MaxDate`、`ShowButtonToDay` |
| `DateTimePicker`（日期范围） | `AntdUI.DatePickerRange` | 起止两个 `Value` |
| `MonthCalendar` | `AntdUI.Calendar` 或 `DatePicker` | `Calendar` 是嵌入式月历 |
| `ProgressBar` | `AntdUI.Progress` | **`Value` 是 `0F–1F`，原生是 0–Maximum**（`Value = 百分数 / 100F`，删掉 `Maximum`/`Minimum`）；`Shape`（`Default/Round/Circle/Mini/Steps`）、`State`（`TType`）、`ShowTextDot`；跑马灯（原 `Marquee` 样式）用 `Loading = true` |
| 自绘的"等待中"控件（`UserControl` + 动画/进度条 + 文案，如老项目的 `fwProcessBar`） | `AntdUI.Spin`（遮罩，不是控件贴图） | **直接删掉自定义控件**，用 `Spin.open(控件, "请等待…", action, end)` 或 `控件.Spin(config => …, end)`：蒙层 + 转圈 + 文案 + 可选进度（`config.Value` 0F–1F）由库统一绘制，主题/DPI 都跟着走。见 api-cheatsheet「Spin（加载遮罩）」 |
| `TrackBar` | `AntdUI.Slider` | `Value`/`MinValue`/`MaxValue` 都是 `int`；双向用 `SliderRange` |
| `TabControl` | `AntdUI.Tabs` | `Pages.Add(new AntdUI.TabPage { Text = "…" })`，`TabPage` 是 `ScrollableControl`，内容 `Controls.Add(...)`；`Type`（Line/Card） |
| `SplitContainer` | `AntdUI.Splitter` | 继承 `System.Windows.Forms.SplitContainer`，属性兼容 |
| `DataGridView` | `AntdUI.Table` | 最大改动项，见 [table-migration.md](table-migration.md) |
| `ListView` | `AntdUI.Table` / `AntdUI.VirtualPanel` | 详见 table-migration |
| `TreeView` | `AntdUI.Tree` | `Items` 是 `TreeItemCollection`（不是 `Nodes`，也不是数组，用 `Add`/`AddRange`）；`Text`/`IconSvg`/`Sub`/`Checked`/`Expand`；`SelectChanged` 的参数是 `e.Item` |
| `MenuStrip`（主菜单） | `AntdUI.Menu`（`Mode = TMenuMode.Horizontal`）或 `AntdUI.PageHeader` | `Items` 是 `MenuItemCollection`（用 `Add`/`AddRange`）；`MenuItem(text, svg)`、`Sub`、`SelectChanged`（`e.Value`） |
| `StatusStrip` / `StatusLabel` | `AntdUI.Panel` + `AntdUI.Label` | 无对应类 |
| `ToolStrip` / `ToolStripButton` | `AntdUI.Button` + `AntdUI.StackPanel`/`FlowPanel`，或 `AntdUI.FloatButton` | 无对应类 |
| `ContextMenuStrip` | `AntdUI.ContextMenuStrip.open(...)` | 静态 API，见第 5 节 |
| `ToolTip` | `AntdUI.Tooltip`（控件）或 `AntdUI.TooltipComponent`（设计器组件） | `Tooltip.open(control, text, TAlign.Top)` 是静态快捷方式 |
| `ErrorProvider` | `AntdUI.Input.Status = TType.Error` + `AntdUI.Alert` | 校验态内建在输入控件上 |
| `MessageBox.Show` | `AntdUI.Modal.open(...)`（相同 `DialogResult` 返回值）或 `AntdUI.Message.*`（轻提示） | 见 api-cheatsheet |
| `ColorDialog` | `AntdUI.ColorPicker` | `Value`/`ValueChanged` |
| `FontDialog` | ❌ 无对应 | 保留原生 |
| `OpenFileDialog` / `SaveFileDialog` | ❌ 无对应 | 保留原生；上传场景用 `AntdUI.UploadDragger` |
| `FolderBrowserDialog` | `AntdUI.FolderBrowserDialog` | 同名冲突，注意全限定名 |
| `Panel` | `AntdUI.Panel` | 支持 `Radius`、`BorderColor`、`BorderStyle`、`Shadow*`、`AutoScroll`；仍是容器。**只设 `Back` 不会上色，要同时设 `BackColor`**（实测 2.4.12） |
| `GroupBox` | `AntdUI.Panel` + `AntdUI.Divider`/`Label` 作标题，或 `AntdUI.Collapse`（需要折叠） | 无 `GroupBox` 等价物；`Panel` 没有标题栏。实测可复用的做法：`Panel { Radius = 8, BorderWidth = 1 }` + `Divider { Dock = Top, Height = 28, Text = "标题" }`，加入顺序是"先加 Dock=Fill 的内容、再加 Dock=Top 的分隔线" |
| `FlowLayoutPanel` | `AntdUI.FlowPanel` | `Align` 用 `TAlignFlow`，`Gap` 是 `int` |
| `TableLayoutPanel` | 保留 `System.Windows.Forms.TableLayoutPanel`，或 `AntdUI.GridPanel` | `GridPanel.Span` 用 `"50% 50%;50% 50%"` 描述行列 |
| `PictureBox` | `AntdUI.Avatar`（圆形/头像）、`AntdUI.Preview`（点击放大）、`Panel.BackgroundImage`、`AntdUI.Image3D` | 无 1:1 对应，按用途选 |
| `WebBrowser` / `PropertyGrid` | ❌ 无对应 | 保留原生 |
| `Timer` / `NotifyIcon` / `BackgroundWorker` | 保持不变 | AntdUI 不涉及 |
| `UserControl` | 保持不变 | 内部控件逐个替换即可 |

### 窗口标题栏与窗口按钮（优先做，直接影响"像不像"）

不要保留系统标题栏，也不要用三个普通 `Button` 自己拼最小化/最大化/关闭——这两条都会让标题栏和内容区在字号、配色、悬停态、深色模式上脱节。统一做法：

```csharp
public partial class MainForm : AntdUI.Window          // 或 AntdUI.BorderlessForm
```

```csharp
header1.Dock = DockStyle.Top;
header1.Text = "订单管理";        // 原窗体的 this.Text 迁到这里
header1.ShowIcon = true;
header1.IconSvg = "AppstoreOutlined";
header1.ShowButton = true;        // 关键：显示最小化/最大化/关闭
header1.DragMove = true;          // 拖动标题栏移动窗口
Theme().Header(header1, Color.FromArgb(240, 242, 245), Color.FromArgb(18, 18, 18));
```

- `MinimizeBox` / `MaximizeBox` / `FullBox` 控制三个按钮各自是否显示（对应原来的 `MinimizeBox`/`MaximizeBox`/`ControlBox` 设置）。
- 原窗体的 `Text`、`Icon`、`MaximizeBox`、`MinimizeBox`、`ControlBox` 这些系统标题栏属性，改成 `PageHeader` 的对应属性后，把原设置删掉。
- 三个按钮的行为由 `PageHeader` 内部处理（`Min()`/`MaxRestore()`/`Close()`），不需要自己写事件。
- 标题栏上的其他控件直接 `header1.Controls.Add(...)`（主题切换按钮、搜索框、头像等）。
- 细节和完整属性表见 [app-integration.md](app-integration.md) 的 4.1 节。

## 3. 属性与事件差异（最容易改错的地方）

| 主题 | 原生 | AntdUI | 处理方式 |
|---|---|---|---|
| 进度值 | `ProgressBar.Value` = 0–100 | `Progress.Value` = `0F–1F` | 原值 `/ 100f`；同时删掉 `Maximum`/`Minimum` |
| 勾选变化 | `CheckBox.CheckedChanged`（`EventHandler`） | `CheckedChanged(object, BoolEventArgs)` | 处理函数签名要改，取值用 `e.Value` |
| 单选互斥 | 需同一容器 + `GroupBox` | 同一父容器自动互斥 | 把 Radio 放进同一容器即可；跨容器不会互斥 |
| 下拉选择 | `SelectedIndexChanged`（`EventHandler`） | `SelectedIndexChanged(int index)`、`SelectedValueChanged(object? value)`（**仅 2.4.x 是这个签名；2.5.x 与 2.2.x 为 `IntEventHandler` / `ObjectNEventHandler`，取 `e.Value`，用前先核对版本**） | 处理函数签名要改 |
| 列表项集合 | `Items` 是 `ObjectCollection`；`SelectedItem` | `Items` 是 `BaseCollection`（元素 `SelectItem`/字符串）；用 `SelectedValue` 拿值 | 逐处改写取值方式 |
| 树节点 | `TreeView.Nodes`（`TreeNode`，`Tag`） | `Tree.Items`（`TreeItemCollection`，元素 `TreeItem`） | 递归构造 `TreeItem`：`Text` 必填、子节点用 `Sub.Add`/`SetSub`；选择项从 `e.Item` 取（**不是 `e.Value`**） |
| 表格选中 | `DataGridView.SelectedRows`/`CurrentRow` | `Table.SelectedIndex`（行号）、`SelectedIndexs`（多选）、`SelectedsReal()`（行数据）、`GetRow(i)`（2.2.x 没有后两个，自己用 `BindingList<T>` 维护） | 用行对象而不是 Cells 取数据 |
| 表格点击 | `CellClick`（`DataGridViewCellEventArgs`：`RowIndex`/`ColumnIndex`） | `CellClick`（`TableClickEventArgs`：`Record`/`RowIndex`/`ColumnIndex`/`Column`/`Rect`） | 用 `e.Record` 拿行数据，不用按单元格索引回查 |
| 单元格编辑 | `CellEndEdit`/`EditMode` | `EditMode`（`TEditMode`）、`CellBeginEdit`/`CellEndEdit`（后者参数是 `string value` + `bool` 返回决定是否应用） | 布尔返回语义：`CellEndEdit` 返回 true 才写回 |
| 表格增删刷新 | `Rows.Add` / `Rows.Remove` + 自动刷新 | 直接改 `List<T>` 不会刷新 | 用 `BindingList<T>` + `table.Binding(list)`，或改完调 `table.Refresh()` |
| 表格行样式 | `CellFormatting`/`RowPrePaint` | `SetRowStyle` 事件返回 `Table.CellStyleInfo` | 奇偶行、条件着色走 `SetRowStyle` |
| `ToolTip` | `SetToolTip(ctrl, text)` | `Tooltip.open(ctrl, text, align)` 或 `TooltipComponent` | 静态方法即刻弹出，不是悬停提示；悬停提示靠 `Label.ShowTooltip`/`Table.ShowTip` |
| 校验错误 | `ErrorProvider.SetError` | `Input.Status = TType.Error`（`Success`/`Info`/`Warn`/`Error`） | 视觉替代，逻辑自己判断 |
| 字体/颜色 | `ForeColor`/`BackColor`/`Font` | 多数控件保留，但默认值来自主题 | 不要硬编码颜色，优先主题色 `Style.Db.Primary` 等 |
| 尺寸 | `Size`/`AutoSize` | `AutoSize` 常默认 false，且有 `AutoSizeMode` | 迁移后确认控件没有被压成默认大小 |

> 事件签名总规律：AntdUI 的单值事件基本都用 `VEventArgs<T>` 派生类，值在 `e.Value`；表格/树等复杂控件用专门的 `XxxEventArgs`，字段带业务上下文。

## 4. 弹窗、提示、右键菜单：静态 API，不是控件

这些类型在 AntdUI 里是 `static class`，不能拖到窗体上，直接在代码里调用：

| AntdUI 类型 | 用途 | 典型调用 |
|---|---|---|
| `AntdUI.Modal` | 对话框（替代 `MessageBox`/自定义确认框） | `Modal.open(this, "标题", "内容")` → 返回 `DialogResult` |
| `AntdUI.Message` | 顶部轻提示 | `Message.success(this, "保存成功")` |
| `AntdUI.Notification` | 右上角通知卡（带标题） | `Notification.open(this, "标题", "内容")` |
| `AntdUI.Drawer` | 侧边抽屉 | `Drawer.open(form, userControl, TAlignMini.Right)` |
| `AntdUI.ContextMenuStrip` | 右键菜单 | `ContextMenuStrip.open(control, it => {…}, items)` |
| `AntdUI.Popover` | 气泡卡片 | `Popover.open(control, "标题", content)` |
| `AntdUI.Preview` | 图片预览浮层 | `Preview.open(...)` |
| `AntdUI.FloatButton` | 悬浮按钮组 | `FloatButton.open(target, btns, call)` |
| `AntdUI.Tooltip` | 文字提示（同时又是控件类） | `Tooltip.open(control, "文本", TAlign.Top)` |

`Message` / `Notification` / `Modal` / `Drawer` / `ContextMenuStrip` / `FloatButton` / `Popover` 都有 `Config` 内部类；需要自定义宽度、时长、图标、掩码、回调时用 `Config` 重载。若目标项目里这些类型与原生同名（`ContextMenuStrip`、`Modal` 会和 `System.Windows.Forms` 命名空间下的名字混用），统一写全限定名。

右键菜单项构造示例：

```csharp
AntdUI.IContextMenuStripItem[] items =
{
    new AntdUI.ContextMenuStripItem("打开").SetIcon("FolderOpenOutlined"),
    new AntdUI.ContextMenuStripItem("删除").SetIcon("DeleteOutlined"),
    new AntdUI.ContextMenuStripItemDivider(),
    new AntdUI.ContextMenuStripItemButtons(
        new AntdUI.ContextMenuStripItemButton().SetIcon("LikeOutlined").SetText("喜欢"),
        new AntdUI.ContextMenuStripItemButton().SetIcon("ShareAltOutlined").SetText("分享")),
};

control.MouseClick += (s, e) =>
{
    if (e.Button == MouseButtons.Right)
        AntdUI.ContextMenuStrip.open(control, it => { /* it.Text 判断 */ }, items);
};
```

## 5. 没有对应控件时的兜底策略

1. **保留原生控件**：`RichTextBox`、`WebBrowser`、`PropertyGrid`、`FontDialog`、`OpenFileDialog`/`SaveFileDialog`、`NotifyIcon`、`Timer`。原生控件放进 AntdUI 窗体可以正常工作，只是视觉风格不统一。
2. **用容器 + AntdUI 控件重搭**：`GroupBox`、`ToolStrip`、`StatusStrip`、`ListView`。
3. **用自绘注入**：任何 `IControl` 都能订阅 `Draw` / `DrawBg` 事件（`e.Canvas`）做局部自绘，不必继承控件。
