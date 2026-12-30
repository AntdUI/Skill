> 本文档一次性合并自社区 Skill [mojjiloel/antdui-migration-skill](https://github.com/mojjiloel/antdui-migration-skill)（Apache-2.0，编写基线 AntdUI 2.4.x），已并入本 Skill，不再与上游同步。成员名、事件签名以 [control-index.md](../control-index.md)、[api/](../api/)、[official/](../official/) 为准。

# DataGridView / ListView / TreeView 迁移

`AntdUI.Table` 不是 `DataGridView` 的换皮，它是"数据对象 + 列定义 + 单元格渲染器"模型：**没有 Cell 集合可以逐格赋值**，所有内容来自 `DataSource` 对象、`Column.Key` 绑定名和 `Column.Render` 插槽。

> **先配几何与配色，再填数据。** 表"看起来有数据但看不见"基本都是这三件事：
>
> - **`RowHeight` 过小**：实测 2.2.5 下 `< 40` 就**不绘制单元格文字**——行和分隔线照常画出来，表现为"有行没字"（弹窗里的小列表特别容易踩）。用默认值或 40 起。
> - **列宽没填满**：`Column.Width` 不给值时列会塌；`Width = "auto"` 在 2.2.5 不会撑满剩余空间。要铺满用 `table.AutoSizeColumnsMode = AntdUI.ColumnsMode.Fill;`，否则右侧大片留白、还会冒出横向滚动条。
> - **深色下的选中行**：默认选中行是浅蓝底 + 白字，深色主题里等于白底白字。按主题显式设置，并在切换主题后重新套用：
>   ```csharp
>   table.RowSelectedBg   = AntdUI.Config.IsDark ? ColorTranslator.FromHtml("#3182CE") : ColorTranslator.FromHtml("#CCE5FF");
>   table.RowSelectedFore = AntdUI.Config.IsDark ? Color.White : (Color?)null;
>   ```
>   `RowSelectedBg` / `RowSelectedFore` 是快照值，不会跟着主题变；封装成一个 `ApplyRowSelectedStyle()`，在初始化、主题切换回调里各调一次。
>
> **要"点击整行选中"时还有两个坑（2.2.x 实测）**：
>
> - 列**不要设 `Width`**（`"auto"` 或固定值都会让点击只有文字附近一小块触发 `CellClick`，点行中间/右边像没反应）；靠 `AutoSizeColumnsMode = Fill` 铺满即可。
> - 取值**只用 `e.Record`**：`SelectedIndex` / `CellClick 的 RowIndex` 含表头偏移，比数据索引大 1，点最后一行还会得到越界索引（表现为"选中后取到下一行"、"点一次选不上"）。

## 1. 概念对照

| DataGridView | AntdUI.Table |
|---|---|
| `Columns`（`DataGridViewColumn`） | `Columns`（`ColumnCollection`，元素 `Column` / `ColumnCheck` / `ColumnSwitch` / `ColumnRadio` / `ColumnSelect` / `ColumnSort` / `TemplateColumn`） |
| `Rows` + `Cells` 逐格赋值 | 无；行 = 数据对象，列 = 属性名（`Column.Key`） |
| `DataSource = DataTable` | `DataSource = object`，支持 `DataTable`、`List<T>`、匿名类型 |
| `SelectedRows` / `CurrentRow` | `SelectedIndex` / `SelectedIndexs` / `MultipleRows` / `SelectedsReal()` / `GetRow(i)` |
| `Rows.Add` 自动刷新 | 用 `BindingList<T>` + `Binding(list)`，或改完 `Refresh()` |
| `CellFormatting` / `RowPrePaint` | `SetRowStyle` 事件返回 `Table.CellStyleInfo` |
| `CellClick`（`DataGridViewCellEventArgs`） | `CellClick`（`TableClickEventArgs`：`Record`/`RowIndex`/`ColumnIndex`/`Column`/`Rect`） |
| `CellValueChanged` | `CellEndEdit`（返回 `bool` 决定是否应用）/ `CheckedChanged`（勾选、开关）/ `CellButtonClick`（按钮、链接） |
| `Sort(...)` / `AutoSort` | 列上 `SortOrder` + `SortMode`；拖拽排序列用 `ColumnSort`；代码排序 `table.Sort(col)` |
| `RowHeaders` | 无 |

## 2. 迁移步骤

### 第 1 步：数据模型化

把"第 N 行第 M 列"的写入改成一个类：

```csharp
public class OrderRow : AntdUI.NotifyProperty      // 继承 NotifyProperty 才能双向通知
{
    public int Id { get; set; }
    public string Name { get; set; } = "";
    public bool Enabled { get; set; } = true;
    public DateTime Created { get; set; }
    public List<string> Tags { get; set; } = new();
}
```

`NotifyProperty` 的 `set` 会触发属性通知，AntdUI 据此刷新对应单元格。项目里已有 `INotifyPropertyChanged` 实现也可以直接用。

### 第 2 步：建列

```csharp
table.Columns = new AntdUI.ColumnCollection
{
    new AntdUI.ColumnCheck("Enabled").SetFixed(),                 // 复选框列（表头自带全选）
    new AntdUI.Column("Id", "编号").SetFixed(),
    new AntdUI.Column("Name", "名称").SetWidth("auto"),
    new AntdUI.Column("Created", "创建时间").SetDisplayFormat("yyyy-MM-dd HH:mm"),
    new AntdUI.ColumnSwitch("Enabled", "启用", AntdUI.ColumnAlign.Center),
    new AntdUI.Column("Tags", "标签"),                             // 值可以是 CellTag[]
    new AntdUI.Column("Actions", "操作").SetFixed().SetWidth("auto"),
};
```

- `Column(key, title)` 的 `key` 必须与数据对象属性名一致（默认按属性名取值）。
- 常用流式设置：`SetWidth`、`SetFixed`、`SetAlign`/`SetColAlign`、`SetDisplayFormat`、`SetSummaryItem`、`SetTree("子集合属性名")`（树形表格）、`SetLocalizationTitleID`。
- `ColumnCheck(key[, title])` 勾选后 AntdUI 会把 `bool` **写回数据对象的同名属性**（源码行为），不用再手工双向同步；反过来要在代码里改勾选状态，改数据对象的属性即可（配合 `BindingList` + `INotifyPropertyChanged` 会立即刷新）。`ColumnSwitch` / `ColumnRadio` 同理。
- 需要计算列或自定义取数时，用 `new Column(...) { Render = (value, record, rowIndex) => ... }`，或继承 `AntdUI.TemplateColumn` 重写 `GetCellValue`：

```csharp
public class TagColumn : AntdUI.TemplateColumn
{
    public TagColumn(string id, string title) : base(id, title) { }
    public override AntdUI.ICell GetCellValue(object value)
        => new AntdUI.CellTag(value.ToString(), AntdUI.TTypeMini.Success);
}
```

### 第 3 步：单元格内容对象

`Column.Render` / `GetCellValue` 返回的可以是字符串，也可以是单元格对象或它们的数组：

| 单元格类型 | 典型用法 |
|---|---|
| `CellText` | 自定义字体/颜色的纯文本 |
| `CellTag` | `new CellTag("NICE", TTypeMini.Success)`；数组即多个标签 |
| `CellBadge` | `new CellBadge(TState.Success, "在线")` 状态点 |
| `CellButton` | `new CellButton("delete", "删除", TTypeMini.Error)`；点击走 `CellButtonClick`，用 `e.Btn.Id` 区分 |
| `CellLink` | `new CellLink("delete", "删除")` 纯文字链接 |
| `CellImage` | `new CellImage(image)`，数组即图片组 |
| `CellProgress` | 单元格内进度条 |
| `CellCheckbox` / `CellRadio` / `CellSwitch` | 单元格内勾选控件 |
| `CellDivider` | 分隔线 |

```csharp
// 操作列：两个按钮
public AntdUI.CellLink[] Actions => new AntdUI.CellLink[]
{
    new AntdUI.CellButton("edit", "编辑", AntdUI.TTypeMini.Primary),
    new AntdUI.CellButton("delete", "删除", AntdUI.TTypeMini.Error).SetBorder().SetGhost(),
};

table.CellButtonClick += (s, e) =>
{
    var row = (OrderRow)e.Record!;
    if (e.Btn.Id == "delete") { /* ... */ }
};
```

### 第 4 步：绑定与刷新

```csharp
// 只需静态展示
table.DataSource = rows;                     // List<T> / DataTable / 匿名类型

// 需要增删后自动刷新
var list = new BindingList<OrderRow>(rows);
table.Binding(list);
list.Add(newOrder);                          // 表格自动刷新
list.Remove(old);                            // 表格自动刷新

// 改了 DataSource 本身
table.DataSource = newRows;
table.Refresh();
```

- ⚠️ **不要用 `BindingList.ResetBindings()` / `RaiseListChangedEvents` 配合 Reset 来刷新**：AntdUI 处理 `ListChangedType.Reset` 时只把 `rows` 清空，不会重新提取数据，结果表格直接变空。过滤、换页、换数据后请重新 `table.Binding(newList)`（同一实例重复调用也安全）或赋值 `table.DataSource = newList`。
- 重新绑定是**整体重建行**，几百行以内没问题；上千行数据要过滤时先 `RaiseListChangedEvents = false` 组装列表，再一次性 `Binding(...)`，避免逐条触发刷新。

### 第 5 步：事件改写

```csharp
table.CellClick       += (s, e) => { var row = e.Record; int r = e.RowIndex, c = e.ColumnIndex; };
table.CellDoubleClick += (s, e) => { /* 双击行 */ };
table.CellButtonClick += (s, e) => { };
table.CheckedChanged  += (s, e) => { bool v = e.Value; var row = e.Record; };
table.SelectedIndexChanged += (s, e) => { };

// 行样式（奇偶行、条件着色）——必须返回 CellStyleInfo? 或 null
table.SetRowStyle += (s, e) =>
    e.Index % 2 == 0
        ? new AntdUI.Table.CellStyleInfo { BackColor = AntdUI.Style.Db.ErrorBg, ForeColor = AntdUI.Style.Db.Error }
        : null;

// 单元格编辑
table.EditMode = AntdUI.TEditMode.DoubleClick;      // None/Click/DoubleClick
table.CellEndEdit += (s, e) => true;                // 返回 false 则不写回
```

分页和表格联动时注意：AntdUI 的 `Pagination` 只负责计算页，不接管表格数据。

```csharp
pagination.PageSizeOptions = new[] { 10, 20, 50, 100 };
pagination.ValueChanged += (s, e) =>
{
    table.DataSource = Query(e.Current, e.PageSize);
};
```

## 3. ListView → Table

| ListView 视图 | 迁移方式 |
|---|---|
| `View.Details` | 每列一个 `Column`，每项一个对象，列 `Key` 对应属性名 |
| `View.List` | 单列 `Table` |
| `View.LargeIcon` / `SmallIcon` / `Tile` | `Table` 不合适，改用 `FlowPanel` + `Panel` 拼卡片，或 `VirtualPanel` |

其他对应：`CheckBoxes = true` → 加一个 `ColumnCheck`；`ListViewItem.Tag` 存业务对象 → 直接把业务对象当行数据（`GetRow(i)` 拿回）；`SelectedItems`/`SelectedIndices` → `SelectedIndexs`（多选需 `MultipleRows = true`），要数据用 `SelectedsReal()`。

## 4. TreeView → Tree

`TreeView` 和 `AntdUI.Tree` 都是"节点树 + Tag"模型，改起来比表格轻：

```csharp
static AntdUI.TreeItem Build(TreeNode node)
{
    var item = new AntdUI.TreeItem(node.Text)
    {
        Tag = node.Tag,
        Expand = node.IsExpanded,
        Checked = node.Checked,
    };
    foreach (TreeNode child in node.Nodes) item.Sub.Add(Build(child));
    return item;
}

// Items 是 TreeItemCollection，不能直接赋数组
tree.Items.AddRange(original.Nodes.Cast<TreeNode>().Select(Build).ToArray());
tree.SelectChanged += (s, e) => { var item = e.Item; var data = item.Tag; };
tree.NodeMouseDoubleClick += (s, e) => { };
tree.CheckedChanged += (s, e) => { bool v = e.Value; };   // 勾选事件才是 e.Value
tree.ExpandAll(true);
```

- 节点属性：`Text`（必填）、`Sub`（子节点，`TreeItemCollection`）、`Tag`（业务数据）、`Icon`/`IconSvg`。
- 事件参数别搞混：`SelectChanged` 是 `VMEventArgs<TreeItem>` → **`e.Item`**；`CheckedChanged`/`BeforeExpand`/`AfterExpand` 是各自 `EventArgs` → `e.Value`。
- 需要复选框用 `Checkable = true`；要父子勾选联动设 `CheckStrictly = false`。
- 大数据量开 `VirtualMode = true`。
- 拖拽用 `Draggable` + `Drop`/`DropDone` 事件，替代原生的 `ItemDrag`/`DragDrop`。
- 树形表格直接用 `Table` + `Column.SetTree("子集合属性名")` + `DefaultExpand`，不必再引入 `TreeView`。
- ⚠️ `TreeItem.Badge` 在窄节点上会被**裁成一个字**，还会压住副标题（实测 2.4.12）。想显示"类型 / 权限码 / 内置"这类短标记，用 `SubTitle` 拼接；`Badge` 只留给真正要强调的计数。

## 5. 实战补充：单元格样式、多选与两张表联动

下面几条都是 2.2.5 实测结论（用探针脚本验证过），把 `DataGridView` 迁到 `AntdUI.Table` 时最容易卡在这里。

### 5.0 大数据量：1~2 万行时"最大化/缩放卡几秒" → `VirtualMode = true`

文档里只有一行：`VirtualMode`｜虚拟模式（大数据量时仅渲染可见行）｜bool｜false。源码里对应的是 `LoadLayout`：

- **非虚拟模式**：每次布局（含窗口 resize/最大化）都会为**所有行 × 所有列**构建 `RowTemplate`/单元格对象，再逐行绘制 → 行数一大，一次布局就要几百毫秒到几秒。
- **虚拟模式**：按 `ScrollBar.ValueY / RowHeight` 算出可见区间 `start..end`，只构建/绘制这一段。

实测（AntdUI 2.2.5，**20000 行 × 18 列** DataTable，`RowHeight = 40`）：

| 操作 | 普通模式 | 虚拟模式 | 提升 |
|---|---|---|---|
| 绑定 + 首帧 | 2299 ms | **429 ms** | 5.4× |
| 首次改尺寸 + 全量重绘（≈最大化） | 982 ms | **70 ms** | 14× |
| 再次改尺寸重绘 | 65~70 ms | **35~37 ms** | ~2× |
| 滚动到第 500 行 + 重绘 | 73 ms | **41 ms** | ~1.8× |

```csharp
var table = new AntdUI.Table
{
    Dock = DockStyle.Fill,
    RowHeight = 40,        // ⚠️ 虚拟模式必须显式设置 RowHeight（源码判据是 VirtualMode && _RowHeight.HasValue）
    VirtualMode = true,    // 只渲染可见行
    AutoSizeColumnsMode = AntdUI.ColumnsMode.Fill,
    FixedHeader = true,
};
```

**开了虚拟模式仍然可用**（本次逐个回归过）：`Column.Render` 单元格高亮与 `CellText`、`SelectedIndex`/`SelectedIndexs`（含表头偏移的约定不变）、`SetSelected(DataRow)`、`SelectIndexChanged`、`ScrollLine(行号)` 与两表滚动/选中联动、`ColumnCheck` 表头全选（源码里虚拟模式改走 `dataTmp`）。

**建议**：凡是"查询结果 / 明细预览"这类**行数不可控**的表格（几千~几万行）一律开 `VirtualMode = true`；固定的少量项列表（如十几个接口的勾选列表）可以不开。

其它配合项：

- 批量灌数据/换数据源前可 `table.PauseLayout = true`，改完再放开，避免中途反复布局。
- 大表格建议 `Config.Animation = false`（或 `Config.DisableAnimation("Table")`），省掉逐行动画。
- `Column.Render` 里别做重活（每行每列都会调用）；`RowHeight` 固定值比自动测量更省。

### 5.1 单元格级样式：`Cells[].Style` / `ErrorText` → `Column.Render`

`SetRowStyle` 只能按行着色；**只染一个格子必须用 `Column.Render`**，返回带底色的 `CellText`：

```csharp
// DataGridView：dataGridView2.Rows[r].Cells[c].Style.BackColor = Color.Yellow;
var columns = table.Columns.ToArray();
var keys = columns.Select(x => x.Key).ToArray();
foreach (var column in columns)
{
    var key = column.Key;
    column.Render = (value, record, rowIndex) =>
    {
        var text = value == null || value == DBNull.Value ? "" : Convert.ToString(value);
        var isError = errors.Any(p => p.X == rowIndex && p.Y < keys.Length && keys[p.Y] == key);
        if (isError)
            return new AntdUI.CellText(string.IsNullOrEmpty(text) ? "不能为空！" : text,
                Color.FromArgb(150, 60, 0)) { Back = Color.FromArgb(255, 244, 143) };
        return text;
    };
}
```

- `Column.Render` 的签名是 `Func<object value, object record, int rowIndex, object result>`；**`rowIndex` 是 0 基的数据行索引**（实测打印 0,1,2…，不含表头偏移），可以直接和业务侧记录的行号对齐。
- 返回 `string`（普通文本）或 `CellText`（可设 `Back`/`Fore`/`Font`）。颜色是快照值，深色主题下要按主题重算。
- ⚠️ **重新绑定（换 `DataSource`/重新 `BindTable`）会重建列、`Render` 会丢**，所以每次绑定后要再挂一次（把"绑定 + 挂 Render"封成一个方法）。

### 5.1.1 选中行配色：先用默认值，**不要**急着硬编码

`RowSelectedBg` / `RowSelectedFore` 默认是 `null`，实际取 `Colour.PrimaryBg`（深色 `#111A2C` / 浅色 `#E6F4FF`），**默认值本身就是跟随主题的**。

所以深色下出现"选中行浅底浅字"时，**第一嫌疑不是表格，而是品牌色阶没按模式生成**——多半是 `Style.SetPrimary()` 在切模式之前调用了（详见 app-integration.md 5.2，同一张色卡还管着 Select 下拉选中项、Tabs 激活项等）。修好初始化顺序后，表格选中行不用改一行代码就正常了。

只有**确实想用非品牌色**做高亮时，才显式设 `RowSelectedBg/Fore`（或用 `UiHelper.ApplyRowSelectedStyle(table)`），并且必须在每次切主题后重新调用一次——因为这类颜色是快照值，不会跟着主题走。

### 5.2 两张表行对齐：滚动联动 + 选中联动

典型场景：上表原始凭证、下表上报明细，行数与顺序一一对应，需要上下同步滚动、同步选中。

**滚动**：`Table.OnValueYChanged(int)` 是 `public virtual` 的**通知钩子**（滚动位置变化时由内部滚动条调用）。重写它能拿到值，但**调用它不会真正滚动**；真正滚动要用 `ScrollLine(行号, true)`，且**行号含表头偏移**（表头 = 0，首行数据 = 1，与 `SelectedIndex` 同一套约定）。像素 → 行号：`row = round(valueY / RowHeight) + 1`。

```csharp
/// AntdUI.Table + 滚动回调（Designer 里用这个类型代替 Table）
public class SyncTable : AntdUI.Table
{
    public event EventHandler ValueYChanged;
    public int LastValueY { get; private set; }
    public override void OnValueYChanged(int value)
    {
        base.OnValueYChanged(value);
        LastValueY = value;
        if (ValueYChanged != null) ValueYChanged(this, EventArgs.Empty);
    }
}

// 窗体侧：双向同步 + 标志位防死循环
bool _syncingScroll;
void SyncScroll(SyncTable source, SyncTable target)
{
    if (_syncingScroll) return;
    _syncingScroll = true;
    try { target.ScrollLine((int)Math.Round(source.LastValueY / (double)(source.RowHeight ?? 40)) + 1, true); }
    finally { _syncingScroll = false; }
}
```

**选中**：AntdUI 没有 `CurrentCellChanged`，用 `SelectIndexChanged`（**程序化赋值 `SelectedIndex` 也会触发**，实测）。要在另一张表选中"同一行"，用 `SetSelected(record, false)` 传**数据行对象**最稳（实测传 `DataTable` 的 `DataRow` 能精确命中，不会踩索引偏移）：

```csharp
bool _syncingSelection;
void SyncSelection(AntdUI.Table source, AntdUI.Table target, DataTable targetData)
{
    if (_syncingSelection || targetData == null) return;
    var index = source.SelectedIndex - 1;                                  // 2.2.x 含表头偏移
    if (index < 0 || index >= targetData.DefaultView.Count) return;
    _syncingSelection = true;
    try { target.SetSelected(targetData.DefaultView[index].Row, false); }   // 用 DataRow 匹配
    finally { _syncingSelection = false; }
}
```

### 5.3 多选与"禁止表头排序"

- 多选：`table.MultipleRows = true`，读 `table.SelectedIndexs`。实测 `SelectedIndexs = new[]{1,2}` 回读仍是 `{1,2}`，而 `SetSelected(Rows[0])` 之后 `SelectedIndex = 1` → **索引同样含表头偏移**，取数据行要 `-1`。两种来源都可能出现，稳妥写法是"先按 `raw-1` 命中、越界再用 `raw`"并去重（见 5.4 的 `GetSelectedRows`）。
- 行数判断：`DataGridView.Rows.Count` → `DataTable.DefaultView.Count`（**必须用 DefaultView 才能反映 `RowFilter` 之后的行数**）。
- 原来用 `DataGridViewColumnSortMode.Programmatic` 禁止客户端排序的，AntdUI 侧对应 `column.SortMode = AntdUI.SortMode.NONE`（枚举 `NONE/ASC/DESC`）。两张表行对齐时更要锁掉表头排序，否则点一次表头两表就错位。
- 改 `DataTable` 里的值**不会**自动刷新表格（与改 `List<T>` 同理）：要么重新绑定，要么 `table.Refresh()`。

### 5.4 建议的辅助封装（迁移期可复用）

把重复的胶水代码收进一个 `UiHelper` 静态类，窗体代码基本可以保持原样：

```csharp
static void BindTable(AntdUI.Table t, DataTable dt, int fillThreshold = 8)               // 列名/列标题 + 铺满策略 + DataSource
static void BindTable(AntdUI.Table t, DataTable dt, Func<DataColumn,bool> visible, int fillThreshold = 8)
static DataRow GetSelectedRow(AntdUI.Table t, DataTable dt)                              // 单选行（偏移兼容）
static List<DataRow> GetSelectedRows(AntdUI.Table t, DataTable dt)                       // 多选行（偏移兼容 + 去重）
static void LockSort(AntdUI.Table t)                                                     // 等价 SortMode.Programmatic
static void ApplyRowSelectedStyle(params AntdUI.Table[] tables)                          // 深色下选中行配色（快照值）
static void FillSelect(AntdUI.Select s, IEnumerable items, string display, string value)  // 替代 ComboBox.DataSource/DisplayMember/ValueMember
static string SelectedText(AntdUI.Select s) / static void SelectByText(AntdUI.Select s, string text) // 替代 SelectedItem
static void Info/Success/Warn/Error(Form owner, string text) + static bool Confirm(Form owner, string text)
```

`Info/Success/Warn` 走 `AntdUI.Message.*`（轻提示、不阻塞），`Error/Confirm` 走 `AntdUI.Modal.open`（阻塞、有返回值）。`owner` 允许传 `null`（服务层等非窗体类里调用），此时走 `Modal.open(title, content)` 的无 owner 重载。

### 5.5 容器顺带替换

- `SplitContainer` → `AntdUI.Splitter`：继承自 `SplitContainer`，`Orientation`/`SplitterDistance`/`Panel1`/`Panel2` 都兼容，Designer 里直接换类型即可。
- `GroupBox` → `AntdUI.Panel { Radius = 8, BorderWidth = 1 }` + `AntdUI.Divider { Dock = Top, Height = 28, Text = "标题" }`；加入顺序是**先加填充控件（Dock=Fill 的表），再加 Dock=Top 的分隔线**，否则分隔线会被 Fill 覆盖。

### 5.6 交替行（斑马纹）且跟随明暗主题

`DataGridView` 有 `AlternatingRowsDefaultCellStyle`，`AntdUI.Table` 没有这个属性，用 `SetRowStyle` 事件返回 `CellStyleInfo`：

```csharp
/// 挂一次即可（窗体构造函数里调用）
public static void EnableStripeRows(params AntdUI.Table[] tables)
{
    foreach (var t in tables)
    {
        if (t == null) continue;
        t.SetRowStyle += (s, e) => StripeRowStyle(e.Index);
    }
}

/// 偶数行返回 null（用主题默认底色），奇数行给主题色板里的半透明填充
public static AntdUI.Table.CellStyleInfo StripeRowStyle(int index)
{
    if (index % 2 == 0) return null;
    return new AntdUI.Table.CellStyleInfo
    {
        BackColor = AntdUI.Style.Get(AntdUI.Colour.FillTertiary),
    };
}
```

**关键点：颜色不要写死，用 `Style.Get(Colour.FillTertiary)`。**
`SetRowStyle` 的返回值虽然会被当成"快照色"用，但这个回调是**每次绘制行时都会执行**的，所以在回调里读色板 → 拿到的是当前模式的颜色，切主题后自动跟着变，不需要像 `RowSelectedBg` 那样手动重设。

实测（AntdUI 2.2.5，同一进程内切换主题）：

| 主题 | 偶数行 | 奇数行（条纹） | 分隔线 |
|---|---|---|---|
| 浅色 | `#FFFFFF` | `#F5F5F5` | `#D9D9D9` |
| 深色 | `#141414` | `#262626` | `#424242` |

其它要点：

- 想更明显可以把色板换一档：`FillTertiary`（浅 4% / 深 8%）→ `FillSecondary`（浅 6% / 深 12%）。
- 选中行由表格自己的选中底色绘制（`PaintBgSelect`），不会被斑马纹盖住；`SetRowStyle` 主要用于**未选中**时的可读性。
- 别用固定色（如 `Color.WhiteSmoke`）：深色主题下会亮得刺眼，而且切主题后不会变。
