# AxisSelection

> Auto-generated from `src/AntdUI/Controls/AxisChart/AxisSelection.cs` (AntdUI 2.5.2). Do not edit by hand; rerun scripts/Build-ControlIndex.ps1.
> x / y 选择十字线：画一条竖线、一条横线，交点画点，旁边显示读数。 可以代码里 Set(x, y) 指定，也可以鼠标点击、拖拽。

| | |
|:---|:---|
| Kind | other |
| Base / implements | - |
| Source | `src/AntdUI/Controls/AxisChart/AxisSelection.cs` |
| Described properties | 12 |

## Properties

| Property | Type | Description | Default |
|:---|:---|:---|:---|
| `Visible` | `bool` | 是否显示。 |  |
| `X` | `double` | 选择的 X（真实数据值）。 |  |
| `Y` | `double` | 选择的 Y（真实数据值）。 |  |
| `ShowVertical` | `bool` | 是否画竖线。 |  |
| `ShowHorizontal` | `bool` | 是否画横线。 |  |
| `ShowPoint` | `bool` | 是否在交点画实心点。 |  |
| `ShowLabel` | `bool` | 是否在交点旁显示读数框。 |  |
| `Color` | `Color?` | 线色，null 用主题主色。 |  |
| `Draggable` | `bool` | 是否允许鼠标拖拽这两条线。 |  |
| `HitTolerance` | `int` | 拖拽命中容差（像素）。 |  |
| `LabelOffset` | `Point` | 读数框相对交点的偏移（像素），负 y 表示在上方。 |  |
| `LabelFormat` | `string` | 读数格式，{0}=X，{1}=Y。 |  |
