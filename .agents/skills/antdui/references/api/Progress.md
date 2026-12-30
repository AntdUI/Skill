# Progress

> Auto-generated from `src/AntdUI/Controls/Progress.cs` (AntdUI 2.5.2). Do not edit by hand; rerun scripts/Build-ControlIndex.ps1.
> Progress 进度条

| | |
|:---|:---|
| Kind | control (toolbox) |
| Base / implements | `IControl` |
| Source | `src/AntdUI/Controls/Progress.cs` |
| Official doc | [Progress.md](../official/Control/Progress.md) |
| Described properties | 37 |

## Properties

| Property | Type | Description | Default |
|:---|:---|:---|:---|
| `ForeColor` | `Color?` | 文字颜色 | `null` |
| `Back` | `Color?` | 背景颜色 | `null` |
| `Fill` | `Color?` | 进度条颜色 | `null` |
| `FillExtend` | `string?` | 进度条渐变色 | `null` |
| `Radius` | `int` | 圆角 | `0` |
| `Shape` | `TShapeProgress` | 形状 | `TShapeProgress.Round` |
| `Text` | `string?` | 文本 | `null` |
| `LocalizationText` | `string?` | 文本 | `null` |
| `TextUnit` | `string?` | 单位文本 | `"%"` |
| `LocalizationTextUnit` | `string?` | 单位文本 | `null` |
| `UseSystemText` | `bool` | 使用系统文本 | `false` |
| `UseTextCenter` | `bool` | 使文本居中显示 | `false` |
| `ShowTextDot` | `int` | 显示进度文本小数点位数 | `0` |
| `State` | `TType` | 状态 | `TType.None` |
| `GapDegree` | `int` | 仪表盘进度条缺口角度，可取值 0 ~ 295 | `0` |
| `GapPlacement` | `TAlignMini` | 仪表盘进度条缺口位置 | `TAlignMini.Bottom` |
| `IconRatio` | `float` | 图标比例 | `.7F` |
| `IconCircle` | `Image?` | 圆形进度下的图标 | `null` |
| `IconSvgCircle` | `string?` | 圆形进度下的图标SVG | `null` |
| `IconCircleAngle` | `bool` | 圆形图标是否旋转 | `false` |
| `IconCirclePadding` | `int` | 圆形图标边距 | `8` |
| `IconCircleColor` | `Color?` | 圆形图标颜色 | `null` |
| `ValueRatio` | `float` | 进度条比例 | `.4F` |
| `Value` | `float` | 进度条 0F-1F | `0F` |
| `Loading` | `bool` | 加载状态 | `false` |
| `LoadingFull` | `bool` | 动画铺满 | `false` |
| `LoadingDuration` | `int` | Loading 流动动画时长 | `1000` |
| `LoadingOpacity` | `float` | Loading 流动光效不透明度 | `1F` |
| `LoadingColor` | `Color?` | Loading 流动光效叠加颜色 | `null` |
| `Animation` | `int` | 动画时长 | `200` |
| `Steps` | `int` | 进度条总共步数 | `3` |
| `StepSize` | `int` | 步数大小 | `14` |
| `StepGap` | `int` | 步数间隔 | `2` |
| `Segments` | `ProgressSegment[]?` | 分段集合 | `null` |
| `ContainerControl` | `ContainerControl?` | 窗口对象 | `null` |
| `ShowInTaskbar` | `bool` | 任务栏中显示进度 | `false` |
| `ProgressSegment` | `class` | 分段进度条的段项。 |  |
