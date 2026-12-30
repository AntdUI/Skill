# Chart

> Auto-generated from `src/AntdUI/Controls/Chart/Chart.cs` (AntdUI 2.5.2). Do not edit by hand; rerun scripts/Build-ControlIndex.ps1.
> Chart 图表控件

| | |
|:---|:---|
| Kind | control (toolbox) |
| Base / implements | `IControl` |
| Source | `src/AntdUI/Controls/Chart/Chart.cs` |
| Described properties | 38 |

## Properties

| Property | Type | Description | Default |
|:---|:---|:---|:---|
| `ChartType` | `TChartType` | 图表类型 | `TChartType.Line` |
| `Datasets` | `List<ChartDataset>` | 数据集集合 |  |
| `Title` | `string?` | 标题 |  |
| `TitleFont` | `Font?` | 标题字体 |  |
| `TitleColor` | `Color?` | 标题颜色 |  |
| `ShowLegend` | `bool` | 显示图例 | `true` |
| `LegendPosition` | `ContentAlignment` | 图例位置 | `ContentAlignment.TopRight` |
| `ShowGrid` | `bool` | 显示网格线 | `true` |
| `GridColor` | `Color?` | 网格线颜色 |  |
| `ShowAxes` | `bool` | 显示坐标轴 | `true` |
| `AxisColor` | `Color?` | 坐标轴颜色 |  |
| `ShowTooltip` | `bool` | 显示工具提示 | `true` |
| `CursorMode` | `TChartCursor` | 游标模式 | `TChartCursor.None` |
| `ShowCursorAxisValue` | `bool` | 在游标线与坐标轴交点显示游标值 | `false` |
| `EnablePieHoverValue` | `bool` | 启用饼图鼠标悬停值提示 | `true` |
| `ShowRadarValues` | `bool` | 雷达图显示数值 | `false` |
| `ShowDataLabels` | `bool` | 显示数据点数值标签 | `false` |
| `DataLabelFormat` | `string?` | 数据点数值标签格式 | `null` |
| `DataLabelColor` | `Color?` | 数据点数值标签颜色 | `null` |
| `DataLabelFont` | `Font?` | 数据点数值标签字体 | `null` |
| `EnableAnimation` | `bool` | 启用动画 | `true` |
| `AnimationDuration` | `int` | 动画持续时间（毫秒） | `200` |
| `Padding` | `int` | 内边距 | `20` |
| `LegendPadding` | `int` | 图例内边距 | `10` |
| `LegendBackColor` | `Color?` | 图例背景颜色 |  |
| `LegendBorderColor` | `Color?` | 图例边框颜色 |  |
| `PieColors` | `Color[]?` | 饼图颜色方案 |  |
| `AnimationProgress` | `float` | 动画进度 (0-1) |  |
| `HoveredPoint` | `ChartDataPoint?` | 当前悬停的数据点 |  |
| `XMin` | `double?` | X轴最小值 |  |
| `XMax` | `double?` | X轴最大值 |  |
| `YMin` | `double?` | Y轴最小值 |  |
| `YMax` | `double?` | Y轴最大值 |  |
| `ShowXAxisLabels` | `bool` | 显示X轴标签 | `true` |
| `ShowYAxisLabels` | `bool` | 显示Y轴标签 | `true` |
| `XAxisLabelFormat` | `string?` | X轴标签格式 |  |
| `YAxisLabelFormat` | `string?` | Y轴标签格式 |  |
| `LegendItem` | `class` | 图例项 |  |
