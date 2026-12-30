# TableFlashFocus

> Auto-generated from `src/AntdUI/Controls/Table/Table.Flash.cs` (AntdUI 2.5.2). Do not edit by hand; rerun scripts/Build-ControlIndex.ps1.
> 表格焦点行闪烁动画基类 未设置时使用默认背景闪烁；设置  后由绘制类在给定渲染区域和画板上自行绘制。 表格负责计时与逐帧刷新，动画类只需实现当前帧的绘制；主题色可通过  获取。

| | |
|:---|:---|
| Kind | other |
| Base / implements | - |
| Source | `src/AntdUI/Controls/Table/Table.Flash.cs` |
| Described properties | 1 |

## Properties

| Property | Type | Description | Default |
|:---|:---|:---|:---|
| `Interval` | `int` | 帧间隔（毫秒） |  |
