# AxisOption

> Auto-generated from `src/AntdUI/Controls/AxisChart/AxisOption.cs` (AntdUI 2.5.2). Do not edit by hand; rerun scripts/Build-ControlIndex.ps1.
> 一条坐标轴的配置：刻度类型、范围、标题、刻度策略、网格样式。 数据范围留空（null）时按系列数据自动计算。

| | |
|:---|:---|
| Kind | other |
| Base / implements | - |
| Source | `src/AntdUI/Controls/AxisChart/AxisOption.cs` |
| Described properties | 24 |

## Properties

| Property | Type | Description | Default |
|:---|:---|:---|:---|
| `Scale` | `AxisScale` | 刻度类型：线性 / log10 / log2。 |  |
| `Min` | `double?` | 范围下限（数据值，不是对数值）。null = 按数据自动。 |  |
| `Max` | `double?` | 范围上限（数据值，不是对数值）。null = 按数据自动。 |  |
| `Title` | `string` | 轴标题，例如「计算功率Pca/kW」。 |  |
| `TitleFont` | `Font?` | 轴标题字体，null 用主题字体。 |  |
| `LabelFont` | `Font?` | 刻度标签字体，null 用主题字体。 |  |
| `NumberFormat` | `string` | 刻度数字格式（默认 "0.###"）。 |  |
| `KiloSuffix` | `bool` | ≥1000 时是否缩写为 1.25k（工程图常用）。 |  |
| `Formatter` | `Func<double, string>?` | 完全自定义刻度文字；设置后忽略 NumberFormat。 |  |
| `Ticks` | `double[]?` | 手工指定主刻度（数据值）。设置后不再自动生成， 例如 { 0.8, 1, 1.25, 1.6, 2, 2.5, ... }。 |  |
| `TickSeries` | `PreferredNumberSeries` | 对数轴自动刻度用哪个优先数系（线性轴忽略）。 |  |
| `MaxMajorTicks` | `int` | 主刻度最大数量；0 = 按像素长度自动决定密度。 |  |
| `ShowLabels` | `bool` | 是否显示刻度标签。 |  |
| `ShowGrid` | `bool` | 是否画主网格线。 |  |
| `ShowMinorGrid` | `bool` | 是否画次网格线（对数轴的 2~9 细线）。 |  |
| `ShowAxisLine` | `bool` | 是否画轴线。 |  |
| `ShowTickMarks` | `bool` | 是否画刻度短线。 |  |
| `TickLength` | `int` | 刻度短线长度（像素）。 |  |
| `LabelGap` | `int` | 标签与轴线的间距（像素）。 |  |
| `LabelColor` | `Color?` | 标签颜色，null 用主题次要文字色。 |  |
| `TitleColor` | `Color?` | 标题颜色，null 用主题文字色。 |  |
| `GridColor` | `Color?` | 主网格颜色，null 用主题网格色。 |  |
| `MinorGridColor` | `Color?` | 次网格颜色，null 用主题次网格色。 |  |
| `AxisColor` | `Color?` | 轴线颜色，null 用主题轴线色。 |  |
