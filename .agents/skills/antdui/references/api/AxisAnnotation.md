# AxisAnnotation

> Auto-generated from `src/AntdUI/Controls/AxisChart/AxisAnnotation.cs` (AntdUI 2.5.2). Do not edit by hand; rerun scripts/Build-ControlIndex.ps1.
> 文字注释（数据坐标定位）。支持旋转，例如 -45° 的「d1=50~71mm」标注。

| | |
|:---|:---|
| Kind | other |
| Base / implements | - |
| Source | `src/AntdUI/Controls/AxisChart/AxisAnnotation.cs` |
| Described properties | 13 |

## Properties

| Property | Type | Description | Default |
|:---|:---|:---|:---|
| `Text` | `string` | 注释文字，支持 \r\n 换行。 |  |
| `X` | `double` | 锚点 X（真实数据值）。 |  |
| `Y` | `double` | 锚点 Y（真实数据值）。 |  |
| `Color` | `Color?` | 文字颜色，null 用主题文字色。 |  |
| `Font` | `Font?` | 字体，null 用主题注释字体。 |  |
| `Rotation` | `float` | 旋转角度（顺时针为正），如 -45。 |  |
| `Alignment` | `ContentAlignment` | 锚点相对文字框的对齐方式。 |  |
| `BackColor` | `Color?` | 背景色，null 为无背景。 |  |
| `BorderColor` | `Color?` | 边框色，null 为无边框。 |  |
| `Padding` | `int` | 背景内边距（像素）。 |  |
| `CornerRadius` | `int` | 背景圆角半径（像素）。 |  |
| `OffsetX` | `float` | 像素偏移（正数向右/向下）。 |  |
| `Tag` | `object?` | 业务对象。 |  |
