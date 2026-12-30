# AxisChart

> Auto-generated from `src/AntdUI/Controls/AxisChart/AxisChart.cs` (AntdUI 2.5.2). Do not edit by hand; rerun scripts/Build-ControlIndex.ps1.
> 坐标图控件（数值轴），支持线性/对数坐标、优先数系刻度、注释与选择点。

| | |
|:---|:---|
| Kind | control (toolbox) |
| Base / implements | `IControl` |
| Source | `src/AntdUI/Controls/AxisChart/AxisChart.cs` |
| Official doc | [AxisChart.md](../official/Control/AxisChart.md) |
| Described properties | 16 |

## Properties

| Property | Type | Description | Default |
|:---|:---|:---|:---|
| `Model` | `AxisModel` | 数据与配置。 |  |
| `Theme` | `AxisTheme` | 配色主题，默认跟随 AntdUI。 |  |
| `Text` | `string` | 标题。 |  |
| `AllowSelect` | `bool` | 点击绘图区是否设置 x/y 选择线。 | `true` |
| `EnableZoom` | `bool` | 滚轮缩放（Ctrl 只缩 X，Shift 只缩 Y）。关闭后滚轮不再改变视图。 | `true` |
| `EnablePan` | `bool` | 按住左键拖动平移视图。 | `true` |
| `EnableDoubleClickReset` | `bool` | 双击绘图区恢复到自动范围。 | `true` |
| `ReadOnlyView` | `bool` | 只读视图：关闭滚轮缩放、拖拽平移与双击复位，仅保留查看与点击选点。 | `false` |
| `ZoomFactor` | `float` | 每格滚轮的缩放系数。 | `0.82f` |
| `ShowCrosshair` | `bool` | 鼠标跟随十字线。 | `true` |
| `ShowLegend` | `bool` | 是否显示图例（工程图多用注释直接标在线上，默认关）。 | `false` |
| `LegendCorner` | `AxisCorner` | 图例停靠的角。与鼠标读数框冲突时读数框会自动让位。 | `AxisCorner.TopRight` |
| `ReadoutPosition` | `AxisReadoutPosition` | 鼠标读数框位置：跟随鼠标，或固定到绘图区某个角。 | `AxisReadoutPosition.Follow` |
| `ShowGrid` | `bool` | 是否显示网格线（同时作用于 X / Y 轴）。 | `true` |
| `ShowMinorGrid` | `bool` | 是否显示次网格线（对数坐标下用于细分刻度）。 | `true` |
| `EmptyText` | `string` | 没有数据时的提示文字。 | `"暂无数据"` |
