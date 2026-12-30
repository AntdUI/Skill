> 本文档一次性合并自社区 Skill [XCool-603/Antd-Skill](https://github.com/XCool-603/Antd-Skill)（编写基线 AntdUI 2.4.24），已并入本 Skill，不再与上游同步。成员名、事件签名以 [control-index.md](control-index.md)、[api/](api/)、[official/](official/) 为准。

## 🧩 核心控件正确写法速查

### Button 按钮

```csharp
var btn = new AntdUI.Button
{
    Text = "提交",
    Type = AntdUI.TTypeMini.Primary, // Default / Primary / Success / Error / Warn / Info
    Shape = AntdUI.TShape.Default,   // Default / Round / Circle
    Radius = 6,
    WaveSize = 4,
    Ghost = false,
    Loading = false,
    IconSvg = "CheckOutlined",       // 直接传内置 Ant Design 图标名或 <svg> 字符串
};
btn.Click += (s, e) => AntdUI.Message.success(this, "提交成功");
```

### Input 输入框

```csharp
var input = new AntdUI.Input
{
    PlaceholderText = "请输入用户名",
    PrefixSvg = "UserOutlined",
    AllowClear = true,
    Radius = 6,
    Status = AntdUI.TType.None,        // None / Success / Info / Warn / Error
    Variant = AntdUI.TVariant.Outlined // Outlined / Underlined
};

var pwd = new AntdUI.Input
{
    PlaceholderText = "请输入密码",
    PrefixSvg = "LockOutlined",
    UseSystemPasswordChar = true,
    PasswordCopy = false,
};

var memo = new AntdUI.Input
{
    Multiline = true,
    WordWrap = true,
    AcceptsEnter = true,
    AutoScroll = true,
    Height = 120,
};
```

### Select & SelectMultiple 下拉选择

```csharp
var select = new AntdUI.Select
{
    PlaceholderText = "请选择",
    AllowClear = true,
    MaxCount = 6,
    Placement = AntdUI.TAlignFrom.BL,
};
select.Items.Add(new AntdUI.SelectItem("选项一", "1").SetIcon("AppstoreOutlined"));
select.Items.Add(new AntdUI.DividerSelectItem());
select.Items.Add(new AntdUI.SelectItem("选项二", "2"));
select.SelectedValueChanged += (s, e) => Console.WriteLine(e.Value);

// 多选下拉（SelectMultiple）：Items 是 BaseCollection，不能直接赋 object[]
var multi = new AntdUI.SelectMultiple
{
    PlaceholderText = "请选择标签",
    CheckMode = true,
    MaxChoiceCount = 5,
};
multi.Items.AddRange(new object[] { "C#", "WinForms", "AntdUI", "AOT" });
multi.SelectedValueChanged += (s, e) => Console.WriteLine(string.Join(",", e.Value));
```

### Table & EditableTable 表格

```csharp
var table = new AntdUI.Table
{
    Dock = DockStyle.Fill,
    Bordered = true,
    FixedHeader = true,
    AutoSizeColumnsMode = AntdUI.ColumnsMode.Fill,
    ShowTip = true,
    EditMode = AntdUI.TEditMode.None,
};

table.Columns = new AntdUI.ColumnCollection
{
    new AntdUI.Column("Id", "ID") { Width = "60", Fixed = true, Align = AntdUI.ColumnAlign.Center },
    new AntdUI.Column("Name", "姓名") { Width = "150" },
    new AntdUI.Column("Status", "状态") { Width = "100" },
    new AntdUI.Column("Action", "操作") { Width = "140", Fixed = true },
};

// 普通实体列表：BindingList<T> + table.Binding(list) 自动响应增删刷新（运行时走 TypeDescriptor 反射，非零反射）
// AOT 场景请用 AntItem[] / AntList<AntItem[]>，见下方「AOT 发布」与 references/controls.md
table.DataSource = myDataList;
table.CellClick += (s, e) => Console.WriteLine($"行:{e.RowIndex} 列:{e.ColumnIndex}");
table.CellButtonClick += (s, e) => Console.WriteLine($"点击按钮:{e.Btn.Text}");
```

### Modal / Message / Notification / Drawer / Spin

```csharp
// ① Modal（支持同步与异步 OnOkAsync）
var res = AntdUI.Modal.open(new AntdUI.Modal.Config(this, "确认删除", "此操作不可恢复，确认吗？")
{
    OkType = AntdUI.TTypeMini.Error,
    OkText = "删除",
    CancelText = "取消",
    Icon = AntdUI.TType.Warn,
    CloseIcon = true,
});

// ② Message（AutoClose 单位为秒，0 为不自动关闭）
AntdUI.Message.success(this, "操作成功");
AntdUI.Message.loading(this, "处理中...", async cfg =>
{
    await DoWorkAsync();
    cfg.OK("处理完成");
});

// ③ Notification（没有 (Form, string, string) 三参构造；Icon/Align 通过构造参数传入，AutoClose 单位为秒）
AntdUI.Notification.open(new AntdUI.Notification.Config(this, "上传成功", "文件已上传", AntdUI.TType.Success, AntdUI.TAlignFrom.TR)
{
    AutoClose = 5,
});

// ④ Drawer（宽度/高度通过内容控件的 Size 控制）
var panel = new System.Windows.Forms.Panel { Width = 400 };
AntdUI.Drawer.open(new AntdUI.Drawer.Config(this, panel)
{
    Align = AntdUI.TAlignMini.Right,
    MaskClosable = true,
    Padding = 24,
    Dispose = true,
});

// ⑤ Spin（异步任务自动遮罩并在结束后自动关闭）
await AntdUI.Spin.open(this, "正在加载...", async cfg =>
{
    var data = await FetchDataAsync();
    this.Invoke(() => table.DataSource = data);
});
```

### Menu / Tree / Tabs

```csharp
// Menu
var menu = new AntdUI.Menu { Dock = DockStyle.Left, Width = 220, Unique = true, Indent = true };
menu.Items.Add(new AntdUI.MenuItem("首页", "HomeOutlined"));
var sys = new AntdUI.MenuItem("系统管理", "SettingOutlined");
sys.Sub.Add(new AntdUI.MenuItem("用户管理"));
menu.Items.Add(sys);
menu.SelectChanged += (s, e) => Console.WriteLine(e.Value.Text);

// Tree
var tree = new AntdUI.Tree { Dock = DockStyle.Left, Width = 220, Checkable = true };
var root = new AntdUI.TreeItem("根节点") { Expand = true, IconSvg = "FolderOutlined" };
root.Sub.Add(new AntdUI.TreeItem("子节点1") { IconSvg = "FileOutlined" });
tree.Items.Add(root);
tree.SelectChanged += (s, e) => Console.WriteLine(e.Item?.Text);

// Tabs
var tabs = new AntdUI.Tabs { Dock = DockStyle.Fill, Alignment = TabAlignment.Top };
var page1 = new AntdUI.TabPage { Text = "首页", IconSvg = "HomeOutlined" };
var page2 = new AntdUI.TabPage { Text = "设置", IconSvg = "SettingOutlined" };
tabs.Pages.Add(page1);
tabs.Pages.Add(page2);
tabs.SelectedIndexChanged += (s, e) => Console.WriteLine(tabs.SelectedTab?.Text);

// TreeSelect（2.4.23+，树形下拉）
var treeSelect = new AntdUI.TreeSelect { Dock = DockStyle.Top, Width = 240, DefaultExpandAll = true };
var zj = new AntdUI.TreeSelectItem("浙江", "zj").SetExpand();
zj.Items.Add(new AntdUI.TreeSelectItem("杭州", "hz"));
treeSelect.Items.Add(zj);
treeSelect.SelectedValueChanged += (s, e) => Console.WriteLine(e.Value);
```

### Chart & AxisChart 图表

```csharp
// Chart：类目轴（折线/柱状/饼图/雷达等 16 种），见 references/patterns.md 第 13 节
var chart = new AntdUI.Chart
{
    Dock = DockStyle.Fill,
    ChartType = AntdUI.TChartType.Spline,
    Title = "近 7 日趋势",
    ShowLegend = true,
    ShowGrid = true,
    ShowTooltip = true,
    EnableAnimation = true,
};
var ds = new AntdUI.ChartDataset("访问量", Color.FromArgb(22, 119, 255));
ds.AddPoint("周一", 1, 120);
chart.AddDataset(ds);

// AxisChart（2.4.24+）：真实数值轴（线性/对数），适合工程曲线、选型图、精确读数
var axisChart = new AntdUI.AxisChart { Dock = DockStyle.Fill, Text = "坐标图" };
axisChart.XAxis.Scale = AntdUI.AxisScale.Log10;
axisChart.YAxis.Scale = AntdUI.AxisScale.Linear;
axisChart.XAxis.SetLimits(0.1, 100);
var series = axisChart.AddLine("曲线", new double[] { 1, 2, 3 }, new double[] { 10, 20, 30 }, Color.Empty);
series.ShowMarkers = true;
axisChart.AddText("注释", 2, 20).SetRotation(-45);
axisChart.Selection.Set(2, 20);
axisChart.SelectionChanged += (s, e) => Console.WriteLine($"{e.X}, {e.Y}");
```

