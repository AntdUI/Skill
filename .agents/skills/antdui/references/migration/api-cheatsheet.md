> 本文档一次性合并自社区 Skill [mojjiloel/antdui-migration-skill](https://github.com/mojjiloel/antdui-migration-skill)（Apache-2.0，编写基线 AntdUI 2.4.x），已并入本 Skill，不再与上游同步。成员名、事件签名以 [control-index.md](../control-index.md)、[api/](../api/)、[official/](../official/) 为准。

# AntdUI 常用 API 速查

下面的片段都是可直接落地的写法（`Form` 指当前窗体，`this` 通常可用）。写代码时以本文件为准，遇到没覆盖的控件再查 `doc/wiki/zh/Control/<控件>.md`。

## 全局

```csharp
AntdUI.Config.IsDark = !AntdUI.Config.IsDark;   // 切换明暗
AntdUI.Config.Animation = false;                 // 关闭动画
AntdUI.Style.SetPrimary(Color.FromArgb(22, 119, 255));
Color primary = AntdUI.Style.Db.Primary;

AntdUI.Config.Animation = true;
AntdUI.Config.DisableAnimation("Button", "Input");   // 只关某些控件的动画
```

所有 `IControl` 都支持：`ColorScheme`（`TAMode`，控件级明暗）、`Badge` / `BadgeSvg`（右上角徽标）、`Spin(...)`（加载遮罩）、`Draw` / `DrawBg`（自绘钩子）。

## Button

```csharp
var btn = new AntdUI.Button
{
    Text = "保存",
    Type = TTypeMini.Primary,     // Default/Primary/Success/Error/Warn/Info
    Shape = TShape.Round,         // Default/Circle/Round
    Ghost = false,
    Radius = 6,
    BorderWidth = 1F,             // ⚠️ 默认为 0：Default 类型按钮不加边框在浅色下几乎看不见
    IconSvg = "SaveOutlined",
    IconPosition = TAlignMini.Left,
    AutoSize = false,
};
btn.Click += (s, e) => { /* ... */ };

btn.Loading = true;              // 加载态，屏蔽点击
btn.Toggle = true;               // 选中态（AutoToggle = true 时点击自动切换）
```

`Button` 实现 `IButtonControl`，可设 `DialogResult`。

> `BorderWidth` 默认 `0`，官方 Demo 里每个按钮都显式写了 `1F`。默认（白底）按钮**必须**加；实心 Primary/Success 可加可不加；`Ghost = true` 的纯图标按钮（如标题栏主题按钮）**不要**加。

## Input / InputNumber

```csharp
var input = new AntdUI.Input
{
    PlaceholderText = "请输入用户名",
    PrefixSvg = "UserOutlined",
    AllowClear = true,
    MaxLength = 32,
    Status = TType.None,          // Success/Info/Warn/Error 校验态
};
input.TextChanged += (s, e) => { };

var pwd = new AntdUI.Input { UseSystemPasswordChar = true, PrefixSvg = "LockOutlined" };

var memo = new AntdUI.Input { Multiline = true, WordWrap = true, AutoScroll = true, Height = 120 };

var num = new AntdUI.InputNumber
{
    Value = 12, Minimum = 0, Maximum = 100, Increment = 1,
    DecimalPlaces = 0, ThousandsSeparator = false,
};
num.ValueChanged += (s, e) => { decimal v = e.Value; };   // Value 是 decimal
```

输入拦截不用 `KeyPress`，用 `VerifyChar`：

```csharp
input.VerifyChar += (s, e) => { if (!char.IsDigit(e.Char)) e.Result = false; };
```

## Select / SelectMultiple

```csharp
var select = new AntdUI.Select { PlaceholderText = "请选择", DropDownArrow = true };
select.Items.Add(new SelectItem("选项一", 1));                    // (text, tag)
select.Items.Add(new SelectItem("选项二", 2) { IconSvg = "UserOutlined" });
select.Items.Add(new SelectItem(Image.FromFile("a.png"), "带图片")); // (icon, text)
select.Items.AddRange(new object[] { "选项三", "选项四" });         // 纯文本
select.Items.Add(new GroupSelectItem("分组")
    .SetSub(new SelectItem("子项", 11)));                          // GroupSelectItem 没有 (title, sub) 构造
select.SelectedIndex = 0;
object? tag = select.SelectedValue;
select.SelectedIndexChanged += (s, index) => { };
select.SelectedValueChanged += (s, e) => { var value = e.Value; };   // ObjectNEventHandler: e.Value

// FilterChanged 有返回值：返回 null 走默认筛选，返回列表则替换结果
select.FilterChanged += (s, text) =>
    select.Items.Cast<object>()
          .Where(o => o.ToString() is string t && t.Contains(text))
          .ToList();

var multi = new AntdUI.SelectMultiple { CheckMode = true, CanDelete = true, AutoHeight = true };
multi.SelectedValueChanged += (s, e) => { var values = e.Value; };      // ObjectsEventHandler: e.Value
```

## Checkbox / Radio / Switch

```csharp
var chk = new AntdUI.Checkbox { Text = "同意协议", Checked = true };
chk.CheckedChanged += (s, e) => { bool v = e.Value; };      // 注意：不是 chk.Checked

var radio = new AntdUI.Radio { Text = "选项 A" };            // 同一父容器内自动互斥
radio.CheckedChanged += (s, e) => { if (e.Value) { /* ... */ } };

var sw = new AntdUI.Switch { Checked = false, CheckedText = "开", UnCheckedText = "关" };
sw.CheckedChanged += (s, e) => { };
```

## DatePicker / DatePickerRange / TimePicker

```csharp
var date = new AntdUI.DatePicker
{
    Format = "yyyy-MM-dd",
    Value = DateTime.Today,
    Picker = TDatePicker.Date,        // Date/Time/DateTime
    ShowButtonToDay = true,
    MinDate = DateTime.Today.AddYears(-5),
};
date.ValueChanged += (s, e) => { DateTime? v = e.Value; };

var range = new AntdUI.DatePickerRange { Format = "yyyy-MM-dd" };
range.ValueChanged += (s, e) => { DateTime[]? v = e.Value; };   // [开始, 结束]

var time = new AntdUI.TimePicker { Format = "HH:mm:ss" };
time.ValueChanged += (s, e) => { TimeSpan? v = e.Value; };
```

## Slider / SliderRange / Progress

```csharp
var slider = new AntdUI.Slider { MinValue = 0, MaxValue = 100, Value = 30, ShowValue = true };
slider.ValueChanged += (s, v) => { int value = v; };

var sliderRange = new AntdUI.SliderRange { MinValue = 0, MaxValue = 100, Value = 20, Value2 = 80 };

var progress = new AntdUI.Progress
{
    Shape = TShapeProgress.Round,     // Default/Round/Circle/Mini/Steps
    State = TType.None,               // Success/Error 等
    Value = 0.45F,                    // ← 0F–1F，不是 0–100
    ShowTextDot = 0,
};
progress.Value = 0.8F;
```

## Spin（加载遮罩／替代自绘"请等待"控件）

> 老项目常见做法是自绘一个 `UserControl`（进度条 + "请等待..." 文案）居中显示。迁到 AntdUI 后**直接删掉这个控件**，用 `Spin`——它会在目标控件上盖一层半透明蒙层 + 转圈 + 文案，主题、DPI、深色模式都自动适配。

```csharp
// ① 一行式：action 在后台线程执行，结束后（UI 线程外）回调 end
AntdUI.Spin.open(this, "请等待...", config =>
{
    var data = QueryFromDb();          // 后台线程：别碰 UI 控件
    config.Value = 0.5F;               // 可选进度，0F-1F
    config.Text = "处理中 50%";         // 可选文案
}, () =>
{
    // ⚠️ end 不在 UI 线程上，改控件要自己 Invoke
    if (InvokeRequired) BeginInvoke(new Action(() => BindGrid(data)));
    else BindGrid(data);
}, ex =>
{
    if (InvokeRequired) BeginInvoke(new Action(() => UiHelper.Error(this, ex.ToString())));
    else UiHelper.Error(this, ex.ToString());
});

// ② 只包某一块区域（同步阻塞写法，适合本来就在 UI 线程里跑的小段逻辑）
stackPanel1.Spin("正在加载中...", config => { Thread.Sleep(800); }, () => { });

// ③ 全程异步
await AntdUI.Spin.open(this, "加载中…", async config => { await LoadAsync(); });
```

要点：

- **没有公开的"手动 show/hide"API**（内部的 `SpinForm` 不对外），所以要"开始→期间干别的→结束"这种写法时，把整段工作包进 `Spin.open(...)` 的 action 里，而不是自己控制遮罩显隐。
- `action` 在**后台线程**执行；`end`/`error` 回调**不保证在 UI 线程**——需要动控件就 `InvokeRequired` 判断后 `BeginInvoke`。
- 传目标控件（`this` = 整个窗体，`panel1` = 只遮那块区域）；遮罩期间该区域的交互被挡住，正好当"忙碌中禁用"用。
- 想显示确定进度（0-100%）就换成 `AntdUI.Progress`（`Value = 百分数/100F`，`Loading = true` 是跑马灯）。

**迁移对照：`BackgroundWorker` + 自绘"请等待"控件 → `Spin.open`**

```csharp
// 迁移前：后台线程干活，窗体上放一个自绘控件居中显示，自己 show/hide
using (var bw = new BackgroundWorker())
{
    processbar.Visible = true;
    bw.DoWork += (s, e) => e.Result = RunDoWork(e.Argument);
    bw.RunWorkerCompleted += (s, e) => { processbar.Visible = false; CompletedDoWork(e.Result); };
    bw.RunWorkerAsync(argument);
}

// 迁移后：结果用闭包带回来；进度用 config.Value / config.Text
object result = null; Exception error = null;
AntdUI.Spin.open(this, "请等待...", config =>
{
    try { result = argument == null ? RunDoWork() : RunDoWork(arg); }
    catch (Exception ex) { error = ex; }
}, () =>
{
    Action finish = () =>
    {
        if (error != null) { /* 异常分支 */ }
        CompletedDoWork(result);
    };
    if (InvokeRequired) BeginInvoke(finish); else finish();
});
// 自绘的 fwProcessBar 之类控件连同 .Designer.cs/.resx 一起删掉
```

## Table（最常用形态）

```csharp
var table = new AntdUI.Table
{
    Dock = DockStyle.Fill,
    FixedHeader = true,
    VisibleHeader = true,
    Bordered = false,
    RowHeight = 40,
    MultipleRows = false,
};

table.Columns = new ColumnCollection
{
    new Column("Id", "编号") { Width = "80" },
    new Column("Name", "姓名") { Width = "120" },
    new ColumnCheck("Enabled", "启用") { Width = "60" },   // 自动带表头全选
    new ColumnSwitch("Status", "状态") { Width = "80" },
    new Column("Remark", "备注") { Width = "auto", Ellipsis = true },
};

table.AutoSizeColumnsMode = AntdUI.ColumnsMode.Fill;   // 列宽铺满，否则右侧留白/横向滚动条

table.DataSource = list;               // List<MyRow>，列的 Key 对应属性名
// 需要增删自动刷新时用 BindingList：
table.Binding(bindingList);

table.CellClick += (s, e) =>
{
    var row = e.Record;                // 行对象
    int r = e.RowIndex, c = e.ColumnIndex;
};
table.CellButtonClick += (s, e) => { var row = e.Record; };
table.SetRowStyle += (s, e) =>
    e.Index % 2 == 0
        ? new AntdUI.Table.CellStyleInfo { BackColor = Color.WhiteSmoke }
        : null;
// 选中行配色是快照值，深色下默认的浅蓝底 + 白字会看不清，按主题显式设置：
table.RowSelectedBg   = AntdUI.Config.IsDark ? ColorTranslator.FromHtml("#3182CE") : ColorTranslator.FromHtml("#CCE5FF");
table.RowSelectedFore = AntdUI.Config.IsDark ? Color.White : (Color?)null;
```

两条硬性经验（2.2.x 实测，其它版本也建议照此配置）：**`RowHeight` 不要小于 40**（更小会导致单元格文字根本不绘制，表现为"有行没字"）；**列宽要铺满**（`Width = "auto"` 在部分版本不会撑满剩余空间，靠 `ColumnsMode.Fill` 更稳）。`ColumnCheck` 勾选后会自动把 `bool` 写回数据对象的同名属性，不需要手工同步。

更多列类型（`ColumnSelect`、`ColumnRadio`、`ColumnSort`、`Column<T>`、`Column.Render` 插槽）见 `doc/wiki/zh/Control/TableColumn.md`。

### Table 进阶（都是 2.2.x 实测结论）

```csharp
// 1) 只染某一个格子（SetRowStyle 只能整行）——rowIndex 是 0 基数据行索引
column.Render = (value, record, rowIndex) =>
    rowIndex == 2
        ? new AntdUI.CellText("不能为空！", Color.FromArgb(150, 60, 0)) { Back = Color.FromArgb(255, 244, 143) }
        : Convert.ToString(value ?? "");
// 重新绑定后 Render 会丢，要重新挂

// 2) 读选中行：索引含表头偏移（首行数据 = 1）；用行对象最稳
var row = dt.DefaultView[table.SelectedIndex - 1].Row;
table.SetSelected(row, false);                       // 传 DataRow 精确匹配
var rows = table.SelectedIndexs;                     // 多选（MultipleRows = true），同样含偏移
int count = dt.DefaultView.Count;                    // 等价 Rows.Count，含 RowFilter 结果

// 3) 禁止表头点击排序（等价 DataGridViewColumnSortMode.Programmatic）
foreach (var c in table.Columns.ToArray()) c.SortMode = AntdUI.SortMode.NONE;

// 4) 滚动：OnValueYChanged 只是"位置已变"的通知，真正滚动用 ScrollLine(行号)，行号含表头偏移
class SyncTable : AntdUI.Table
{
    public event EventHandler ValueYChanged;
    public int LastValueY { get; private set; }
    public override void OnValueYChanged(int value)
    { base.OnValueYChanged(value); LastValueY = value; if (ValueYChanged != null) ValueYChanged(this, EventArgs.Empty); }
}
// 联动：target.ScrollLine((int)Math.Round(source.LastValueY / (double)(source.RowHeight ?? 40)) + 1, true)，用标志位防递归

// 5) 改 DataTable 的值不会自动刷新，重新绑定或 table.Refresh()
```

```csharp
// 7) 大数据量（几千~几万行）必开虚拟模式：只渲染可见行，最大化/缩放不再卡
table.RowHeight = 40;       // 虚拟模式要求显式设置 RowHeight
table.VirtualMode = true;
// 实测 2 万行 × 18 列：绑定+首帧 2299ms → 429ms；首次最大化重绘 982ms → 70ms
// CellClick/SelectedIndex/SetSelected(DataRow)/ScrollLine/Column.Render 在虚拟模式下行为不变
```

```csharp
// 8) 交替行（斑马纹）：回调里读主题色板 → 天然跟随明暗主题
table.SetRowStyle += (s, e) => e.Index % 2 == 0
    ? null
    : new AntdUI.Table.CellStyleInfo { BackColor = AntdUI.Style.Get(AntdUI.Colour.FillTertiary) };
// 浅色 #FFFFFF/#F5F5F5，深色 #141414/#262626；换 FillSecondary 可更明显
```

速记：**`SelectedIndex` / `SelectedIndexs` / `ScrollLine 的行号` 三者都含表头偏移（表头 = 0，首行数据 = 1）；而 `CellClick.RowIndex`、`Column.Render 的 rowIndex` 是 0 基数据行索引。** 拿不准就用行对象（`e.Record` / `SetSelected(DataRow)`）。

```csharp
// 6) 选中行配色：默认值就是跟随主题的（RowSelectedBg = null → Colour.PrimaryBg）。
//    深色下如果选中行发白，先查品牌色阶的初始化顺序（见下一节），不要先硬编码颜色。
```

## 品牌色阶与主题切换（"选中行 / 下拉选中项发白"的根源）

```csharp
// ✅ 顺序：注册配色 → 定模式 → 设品牌色
AntdUI.Config.Theme().Light("#ffffff", "#000000").Dark("#141414", "#ffffff");
AntdUI.Config.IsDark = !IsWindowsLightTheme();          // 必须先定模式
AntdUI.Style.SetPrimary(Color.FromArgb(22, 119, 255));  // 按"当时的模式"生成整套色阶，写进全局色表

// ✅ 运行中切主题：切模式 → 重算品牌色 → 刷新快照色
AntdUI.Config.IsDark = !AntdUI.Config.IsDark;
AntdUI.Style.SetPrimary(Color.FromArgb(22, 119, 255));  // 少这步，选中行/下拉选中项会停留在上一个主题的颜色
UiHelper.RefreshTheme();                                // 重刷写死的颜色 + 原生控件 + form.Refresh()
```

实测（2.2.5）：先 `SetPrimary` 再切深色 → `PrimaryBg` 仍是浅色 `#E6F4FF`，于是**表格选中行、Select 下拉选中项、Tabs 激活项、Menu/Tree 选中项、DatePicker 选中日、Pagination 当前页**一起变成"浅底浅字"；顺序正确时深色是 `#111A2C`。验证技巧：`Style.Set(Colour.PrimaryBg, Color.Red)` 后展开下拉，选中项会变红——说明它们共用这张色卡。

## 主题切换按钮（只给主窗体加）

```csharp
// 官方 Demo 同款：Dock=Right 的 Ghost 按钮，浅色显示太阳、深色显示月亮
btnTheme.Dock = DockStyle.Right;  btnTheme.Ghost = true;  btnTheme.Radius = 0;
btnTheme.Width = 46;              btnTheme.WaveSize = 0;
btnTheme.IconSvg = "SunOutlined";        // Toggle = false（浅色）
btnTheme.ToggleIconSvg = "MoonOutlined"; // Toggle = true （深色）
btnTheme.Toggle = AntdUI.Config.IsDark;
btnTheme.Click += (s, e) => {
    AntdUI.Config.IsDark = !AntdUI.Config.IsDark;
    AntdUI.Style.SetPrimary(brandColor); // 重算品牌色阶，否则选中行/下拉项会串色
    UiHelper.RefreshTheme();
};
```

2.2.5 实测：`Config.Theme().Call(...)` 不会在赋值 `Config.IsDark` 时触发，`Config.Theme().Button(btn)` 是空实现 —— **必须自己挂 `Click`**。

**只给主窗体加**（`ShowDialog` 弹窗不要），推荐派生 `ThemedPageHeader` 用 `ShowThemeButton` 控制（见 app-integration.md 5.1）。
## Tree / Menu

```csharp
var tree = new AntdUI.Tree { Checkable = true, BlockNode = true, Dock = DockStyle.Fill };
tree.Items.AddRange(new[]
{
    new TreeItem("根节点") { IconSvg = "FolderOutlined" }
        .SetSub(
            new TreeItem("子节点 1") { Tag = 1 },
            new TreeItem("子节点 2") { Tag = 2 }),
});
// SelectChanged 的参数是 VMEventArgs<TreeItem>，节点在 e.Item（不是 e.Value）
tree.SelectChanged += (s, e) => { TreeItem item = e.Item; object? tag = item.Tag; };
tree.NodeMouseDoubleClick += (s, e) => { };
tree.CheckedChanged += (s, e) => { bool v = e.Value; };   // 这个才是 e.Value
tree.ExpandAll(true);

var menu = new AntdUI.Menu { Mode = TMenuMode.Inline, Unique = true };
menu.Items.AddRange(new[]
{
    new MenuItem("首页", "HomeOutlined") { ID = "home" },
    new MenuItem("设置", "SettingOutlined")
        .SetSub(
            new MenuItem("常规") { ID = "general" },
            new MenuItem("高级") { ID = "advanced" }),
});
menu.SelectChanged += (s, e) => { MenuItem item = e.Value; };
menu.SelectIndex(0);
```

> `Tree.Items` / `Menu.Items` / `TreeItem.Sub` / `MenuItem.Sub` 的 setter 只接受强类型集合（`TreeItemCollection` / `MenuItemCollection`），**不能直接赋数组**：用 `Add` / `AddRange` / `SetSub(...)`，或 `item.Sub.Add(child)`。官方 wiki 把 `Items` 记作数组类型，这是文档与实现不一致的地方。

## Tabs / Pagination / Steps / Segmented

```csharp
var tabs = new AntdUI.Tabs { Type = TabType.Line, Dock = DockStyle.Fill };
var page = new AntdUI.TabPage { Text = "页面一", IconSvg = "FileOutlined" };
page.Controls.Add(new AntdUI.Label { Dock = DockStyle.Fill, Text = "内容" });
tabs.Pages.Add(page);
tabs.SelectedIndexChanged += (s, index) => { };

var pager = new AntdUI.Pagination { Total = 200, PageSize = 20, Current = 1, ShowSizeChanger = true };
pager.ValueChanged += (s, e) => { int current = e.Current, total = e.Total, size = e.PageSize; };

var steps = new AntdUI.Steps
{
    Current = 1,
};
steps.Items.AddRange(new[]
{
    new StepsItem { Title = "填写信息" },
    new StepsItem { Title = "确认" },
    new StepsItem { Title = "完成" },
});

var seg = new AntdUI.Segmented();
seg.Items.Add(new SegmentedItem { Text = "列表" });
seg.Items.Add(new SegmentedItem { Text = "卡片" });
seg.SelectIndexChanged += (s, index) => { };
```

> `Steps.Items` / `Segmented.Items` 同样是集合类型（`StepsItemCollection` / `SegmentedItemCollection`），不能赋数组。

## 弹窗与反馈

```csharp
// 模态确认，返回值与 MessageBox 一致
var r = AntdUI.Modal.open(this, "确认", "确定要删除吗？", TType.Warn);
if (r == DialogResult.OK) { }

AntdUI.Modal.open(new AntdUI.Modal.Config(this, "标题", new AntdUI.Input())
{
    OkText = "确定", CancelText = "取消", Width = 420, MaskClosable = true,
    OnOk = cfg => { return true; },     // 返回 false 则不关闭
});

// 轻提示
AntdUI.Message.success(this, "保存成功");
AntdUI.Message.error(this, "保存失败");
AntdUI.Message.loading(this, "处理中…", cfg => { DoWork(); cfg.Text = "完成"; });

// 通知卡
AntdUI.Notification.open(this, "标题", "内容");
AntdUI.Notification.warn(this, "警告", "磁盘空间不足", TAlignFrom.TR, null, 5);

// 抽屉
AntdUI.Drawer.open(this, new UserControl1(), TAlignMini.Right);

// 右键菜单
AntdUI.ContextMenuStrip.open(this, it => { /* it.Text */ }, items);

// 加载遮罩
panel.Spin(cfg => { cfg.Text = "加载中…"; DoWork(); }, () => { /* 完成 */ });
await AntdUI.Spin.open(this, "加载中…", async cfg => { await DoWorkAsync(); });

// 浮动按钮组
AntdUI.FloatButton.open(this, new[] { new AntdUI.FloatButton.ConfigBtn("Top", "回到顶部") }, btn => { });
```

## 从 MessageBox 迁移

`MessageBox.Show` 是最密集的调用点，按"要不要返回值"分两类改：

| 原写法 | 换成 | 说明 |
|---|---|---|
| `MessageBox.Show("保存成功")` | `AntdUI.Message.success(this, "保存成功")` | 顶部轻提示。**不阻塞**，见下方警告 |
| 带标题/图标的纯提示 | `AntdUI.Modal.open(this, "标题", "内容", TType.Info)` | 单按钮弹窗，行为最接近 MessageBox |
| 用返回值判断分支 | `AntdUI.Modal.open(new Modal.Config(...))` | 返回 `DialogResult`，逻辑不用改 |
| 多选分支（Yes/No/Cancel） | `Modal.Config.Btns` + `OnBtns` | 用自定义按钮集合 |

单按钮弹窗（没有"取消"）——两种等价写法：

```csharp
AntdUI.Modal.open(new AntdUI.Modal.Config(this, "提示", "保存成功")
{
    Icon = AntdUI.TType.Success,
    CancelText = null,     // 取消文字为 null 时 Modal 不创建取消按钮
});
// 等价的流式写法：new AntdUI.Modal.Config(this, "提示", "保存成功").SetCancelHide()
```

确认框——返回值与 MessageBox 一致，`OnOk` 返回 `false` 可阻止关闭（用于校验场景）：

```csharp
var r = AntdUI.Modal.open(new AntdUI.Modal.Config(this, "确认", "删除后不可恢复，确定吗？")
{
    Icon = AntdUI.TType.Warn,
    OkText = "删除",
    OkType = AntdUI.TTypeMini.Error,
    CancelText = "取消",
    OnOk = cfg => Validate(),      // 返回 false 则弹窗不关闭
});
if (r == DialogResult.OK) { /* 执行删除 */ }
```

把"动态 new 一个 Form 当对话框"的老写法换成模态内容控件：

```csharp
var r = AntdUI.Modal.open(new AntdUI.Modal.Config(this, "编辑", editorUserControl)
{
    Width = 560,
    ContentPadding = new Size(0, 0),
    OkText = "保存",
});
```

> ⚠ **阻塞语义变了**：`MessageBox.Show` 会阻塞当前代码直到用户点击，`Message` 不会。凡是"弹出提示后紧接着执行后续逻辑"的地方，要么改用 `Modal`，要么把后续逻辑放进 `Message.xxx` 的配置回调里。

批量替换时直接用 `assets/AntdUIExtensions.cs` 提供的 `owner.ShowInfo/ShowSuccess/ShowWarning/ShowError/ShowConfirm/ShowModal`，语义与 MessageBox 一一对应。

## 展示类

```csharp
new AntdUI.Label { Text = "文本", TextAlign = ContentAlignment.MiddleLeft, AutoEllipsis = true };
new AntdUI.Panel { Radius = 8, BorderWidth = 1F, Shadow = 8 };
new AntdUI.Divider { Text = "分组标题" };
new AntdUI.Alert { Text = "提示内容", Icon = TType.Warn, CloseIcon = true };
new AntdUI.Tag { Text = "标签", Type = TTypeMini.Primary, CloseIcon = true };
new AntdUI.Badge { Text = "5", State = TState.Error };
new AntdUI.Avatar { Image = img, Round = true };            // 无图时用 Text 显示首字
new AntdUI.UploadDragger { Text = "点击或拖拽文件到此处", Filter = "图片|*.png;*.jpg" };
```

## 布局与窗体

```csharp
new AntdUI.StackPanel { Vertical = true, Gap = 8, AutoScroll = true };
new AntdUI.FlowPanel { Align = TAlignFlow.Left, Gap = 8, AutoScroll = true };
new AntdUI.GridPanel { Span = "50% 50%;50% 50%", Gap = 8 };
new AntdUI.Splitter { Orientation = Orientation.Vertical, SplitterDistance = 220 };
```

## 标题栏 PageHeader

窗体换成 `AntdUI.Window` / `AntdUI.BorderlessForm` 后，标题、图标、最小化/最大化/关闭按钮、拖动统一交给 `PageHeader`：

```csharp
public partial class MainForm : AntdUI.Window      // Window 或 BorderlessForm
{
    public MainForm()
    {
        InitializeComponent();
        // 标题栏随明暗主题切换；全局统一时改在 Program.cs 用 Config.Theme().Header(light, dark)
        Theme().Header(header1, Color.FromArgb(240, 242, 245), Color.FromArgb(18, 18, 18));
    }
}
```

```csharp
var header = new AntdUI.PageHeader
{
    Dock = DockStyle.Top,
    Text = "订单管理",              // 原窗体的 this.Text 迁到这里
    SubText = "v2.4",               // 标题右侧副标题
    Description = "共 128 条记录",   // 标题下方描述
    UseTitleFont = true,            // 用标题字号
    ShowIcon = true,
    IconSvg = "AppstoreOutlined",
    ShowButton = true,              // 关键：显示最小化/最大化/关闭按钮组
    MinimizeBox = true,
    MaximizeBox = true,
    FullBox = false,                // 需要全屏按钮时打开
    ShowBack = false,               // 需要"返回上一级"时打开
    DragMove = true,                // 拖动标题栏移动窗口
    EnableDoubleClickMaximize = true,
    DividerShow = true,             // 标题栏底部分割线
};
header.BackClick += (s, e) => { /* 返回上一级 */ };
header.Controls.Add(themeBtn);      // 标题栏上的其他控件直接加子控件
```

- `ShowButton` 默认 `false`，做标题栏必须设 `true`；三个按钮各自用 `MinimizeBox` / `MaximizeBox` / `FullBox` 控制是否显示。
- 按钮行为由 `PageHeader` 内部完成（最小化 `Min()`、最大化/还原 `MaxRestore()`、关闭 `Close()`），不要另外写事件。
- 对话框场景用 `CancelButton = true`（点击关闭即取消），或保留系统标题栏并把 `ShowButton` 留为 `false`。
- 需要标题栏上一键切换明暗时：`Theme().Button(btnTheme)`。

## 图标

```csharp
new AntdUI.Button { IconSvg = "SearchOutlined" };            // Ant Design 图标名
new AntdUI.Button { IconSvg = AntdUI.SvgDb.IcoDate };        // 内置常量
new AntdUI.Button { IconSvg = "<svg viewBox=\"0 0 16 16\">…</svg>" };  // 自定义 SVG
new AntdUI.Button { Icon = Image.FromFile("a.png") };        // 仍然支持位图
```

命名图标来自 `SvgDb.Custom`，Ant Design 官方 Outlined/Filled/TwoTone 名基本都可用（`SearchOutlined`、`DeleteOutlined`、`UserOutlined`、`SettingOutlined`、`DownloadOutlined`、`UploadOutlined`、`EditOutlined`、`PlusOutlined`、`MenuOutlined`…）。装了 `AntdUI.EmojiFluentFlat` 并赋值 `SvgDb.Emoji` 后，还能用 Emoji 名。
