# TableFlashFocusArgs

> Auto-generated from `src/AntdUI/Controls/Table/Table.Flash.cs` (AntdUI 2.5.2). Do not edit by hand; rerun scripts/Build-ControlIndex.ps1.
> 表格焦点行闪烁动画的渲染参数

| | |
|:---|:---|
| Kind | other |
| Base / implements | - |
| Source | `src/AntdUI/Controls/Table/Table.Flash.cs` |
| Described properties | 10 |

## Properties

| Property | Type | Description | Default |
|:---|:---|:---|:---|
| `Table` | `Table` | 表格 |  |
| `Canvas` | `Canvas` | 画板对象 |  |
| `Record` | `object` | 行数据 |  |
| `RowIndex` | `int` | 行序号 |  |
| `Rect` | `Rectangle` | 渲染区域（整行区域，与画板当前坐标系一致） |  |
| `Elapsed` | `int` | 已播放时长（毫秒） |  |
| `Duration` | `int` | 总时长（毫秒） |  |
| `Progress` | `float` | 播放进度 0~1 |  |
| `Dpi` | `float` | 当前 DPI 缩放 |  |
| `TableFlashFocus` | `abstract class` | 表格焦点行闪烁动画基类 未设置时使用默认背景闪烁；设置  后由绘制类在给定渲染区域和画板上自行绘制。 表格负责计时与逐帧刷新，动画类只需实现当前帧的绘制；主题色可通过  获取。 |  |
