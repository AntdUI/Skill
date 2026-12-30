# Slider

> Auto-generated from `src/AntdUI/Controls/Slider.cs` (AntdUI 2.5.2). Do not edit by hand; rerun scripts/Build-ControlIndex.ps1.
> Slider 滑动输入条

| | |
|:---|:---|
| Kind | control (toolbox) |
| Base / implements | `IControl` |
| Source | `src/AntdUI/Controls/Slider.cs` |
| Official doc | [Slider.md](../official/Control/Slider.md) |
| Described properties | 18 |

## Properties

| Property | Type | Description | Default |
|:---|:---|:---|:---|
| `Fill` | `Color?` | 颜色 | `null` |
| `FillHover` | `Color?` | 悬停颜色 | `null` |
| `FillActive` | `Color?` | 激活颜色 | `null` |
| `TrackColor` | `Color?` | 滑轨颜色 | `null` |
| `MinValue` | `int` | 最小值 | `0` |
| `MaxValue` | `int` | 最大值 | `100` |
| `Increment` | `int` | 修改值的步长 | `1` |
| `Value` | `int` | 当前值 | `0` |
| `Align` | `TAlignMini` | 方向 | `TAlignMini.Left` |
| `ShowValue` | `bool` | 是否显示数值 | `false` |
| `LineSize` | `int` | 线条粗细 | `4` |
| `DotSize` | `int` | 点大小 | `10` |
| `DotSizeActive` | `int` | 点激活大小 | `12` |
| `Dots` | `bool` | 是否只能拖拽到刻度上 | `false` |
| `Marks` | `SliderMarkItemCollection` | 刻度标记 | `null` |
| `MarkTextGap` | `int` | 刻度文本间距 | `4` |
| `KeyboardModifyEnabled` | `bool` | 键盘方向键修改值 | `true` |
| `WheelModifyEnabled` | `bool` | 鼠标滚轮修改值 | `true` |
