> 本文档一次性合并自社区 Skill [mojjiloel/antdui-migration-skill](https://github.com/mojjiloel/antdui-migration-skill)（Apache-2.0，编写基线 AntdUI 2.4.x），已并入本 Skill，不再与上游同步。成员名、事件签名以 [control-index.md](../control-index.md)、[api/](../api/)、[official/](../official/) 为准。

# 布局自适应：把写死的坐标改成 Dock / Anchor

## 什么时候需要动布局

AntdUI 控件的**默认尺寸和原生控件不一样**，所以即使只换控件不改布局，原来"算好像素坐标"的界面也常出现错位、控件被压扁、文字被裁切。再加上要支持高分屏和窗口最大化，硬编码坐标是最脆弱的一环。

但**不要无差别重排**：改布局比换控件的回归风险高得多。按下面的顺序判断：

1. 原界面本来就用 `Dock` / `Anchor` / `TableLayoutPanel` / `SplitContainer` → 保持结构，只换控件类型，改完看效果即可。
2. 原界面是 `Location` + `Size` 逐个摆的固定布局，且**不需要跟随窗口缩放**（固定尺寸对话框、小工具窗）→ 可以不改。
3. 需要跟随窗口缩放，但用了绝对坐标 → 按本文档改成弹性布局。**一次只改一个窗体并立刻运行验证**。

## 三条硬规则

1. **填充区域用 `Dock`，局部跟随用 `Anchor`。** 对应老代码里的"手算 `Width = 父宽 - 200`"这类写法。
2. **内容可能超出可视区的 `Fill` 面板必须开 `AutoScroll = true`**（`AntdUI.Panel` 支持）。低分辨率、分屏、小窗口下靠滚动兜底，避免元素被截断。
3. **表格列要铺满**：`table.AutoSizeColumnsMode = AntdUI.ColumnsMode.Fill;`。`Width` 给 `"auto"` 在部分版本不会撑满剩余空间，右侧会留白并冒出横向滚动条。

## 经典骨架

标题栏 + 左侧菜单 + 右侧内容（其余全交给 `Dock`，不写一个坐标）：

```csharp
public partial class MainForm : AntdUI.Window
{
    public MainForm()
    {
        InitializeComponent();

        header.Dock = DockStyle.Top;          // PageHeader，见 app-integration.md 4.1
        header.Height = 40;

        menu.Dock = DockStyle.Left;           // AntdUI.Menu
        menu.Width = 220;

        content.Dock = DockStyle.Fill;        // AntdUI.Panel
        content.AutoScroll = true;            // 关键：小窗口下可滚动

        // 加的顺序影响 Dock 的先后：先加 Fill，再按 Top/Left 依次加
        Controls.Add(content);
        Controls.Add(menu);
        Controls.Add(header);
    }
}
```

> `Dock` 的解析顺序由 `Controls` 的 **Z 序倒序**决定：`Fill` 的控件要**先**加，`Top`/`Left` 的后加，否则 `Fill` 会盖住其它区域。

## 容器选型（这里列的都是真实存在的 API）

| 需求 | 用 | 要点 |
|---|---|---|
| 表单、卡片网格、仪表盘 | `AntdUI.GridPanel` | 用 `Span` 字符串描述行列，如 `"50% 50%;50% 50%"`；`;` 分行、空格分列，每行可写 `30:50% 50%` 自定义行高。**没有 `Column` 属性** |
| 筛选条件、标签、按钮条 | `AntdUI.FlowPanel` | `Align`（`TAlignFlow.Left/Center/Right`）+ `Gap`；宽度不够时自动换行。**没有 `Wrap` 属性**（总是换行） |
| 工具条、纵向表单 | `AntdUI.StackPanel` | `Vertical`、`Gap`、`AutoScroll` |
| 左右/上下分栏，可拖拽 | `AntdUI.Splitter` | 继承 `SplitContainer`：`Orientation`、`SplitterDistance`、`Panel1MinSize`、`Panel2MinSize` |
| 通用容器、需要圆角/阴影/滚动 | `AntdUI.Panel` | `AutoScroll`、`InnerPadding`、`Radius`、`BorderWidth`、`Shadow` |
| 复杂网格（老代码已用 `TableLayoutPanel`） | 保留原生 `TableLayoutPanel` | 不必强换；混合使用没问题。**但有两个静默坑**：`RowCount` 不够时多出来的行里的控件**完全不显示**（先给足 `RowCount` 再 `Add`）；`AutoSize` 列里再套 `FlowLayoutPanel` 时列宽会算成 0，整行消失（改成"百分比 + 固定宽度"的显式列） |
| 万级列表 | `AntdUI.VirtualPanel` | 虚拟化只渲染可见项，细节见官方 `doc/wiki/zh/Control/` |

## 响应式断点

需要"窗口变窄就自动收折侧栏 / 卡片变单列"时，监听窗体的 `SizeChanged`（`Resize` 在最小化等场景也会触发，`SizeChanged` 更稳）：

```csharp
const int NarrowWidth = 768;

SizeChanged += (s, e) =>
{
    bool narrow = ClientSize.Width < NarrowWidth;
    menu.Collapsed = narrow;                                     // 侧栏折叠
    cards.Span = narrow ? "100%" : "50% 50%";                    // 卡片由两列变一列
};
```

- 别在 `SizeChanged` 里做重活（重建控件、重新查库），只改布局属性。
- 阈值按 **DPI 无关的逻辑像素**取，配合窗口基类的 `AutoHandDpi` 才能在不同缩放下表现一致。
- `AntdUI.Menu` 的 `Collapsed` 是折叠开关；`AntdUI.Tabs` 的 `Alignment` 决定标签条位置（`TabAlignment.Top`/`Left`/…）。

## 迁移期的反模式清单

| 老写法 | 迁移后 | 原因 |
|---|---|---|
| `button.Location = new Point(120, 240)` | 放进 `StackPanel`/`FlowPanel`/`GridPanel`，或设 `Anchor` | 换控件后尺寸变化即刻错位 |
| `panel.Width = this.Width - 200` | `Dock = DockStyle.Fill` | 手算宽度在 DPI/最大化下必然错 |
| 内容超出后靠"把窗口做大" | 容器 `AutoScroll = true` | 分屏/低分辨率下必须能滚 |
| 表格列宽逐列写死 | `AutoSizeColumnsMode = ColumnsMode.Fill` + 只给必要的列写 `Width` | 否则留白或横向滚动条 |
| 用嵌套 `Panel` 手动拼表格式布局 | `GridPanel.Span` 或保留 `TableLayoutPanel` | 减少手算坐标 |

## 验证这几个场景就够

1. 100% / 125% / 150% 缩放下各开一次。
2. 窗口从默认尺寸拖到最小允许尺寸，再最大化。
3. 在低分辨率（1024×768）或分屏窄窗口下打开，确认能滚动、不被截断。
4. 多显示器且 DPI 不同的情况下把窗口拖到另一块屏（配合窗口基类 DPI 处理）。

> 布局改造是**判断性工作**：不是所有窗体都值得改。优先改"用户会拉伸/最大化"的主界面，固定尺寸的对话框保持原样更省事。
