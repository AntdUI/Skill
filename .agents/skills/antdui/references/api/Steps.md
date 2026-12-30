# Steps

> Auto-generated from `src/AntdUI/Controls/Steps.cs` (AntdUI 2.5.2). Do not edit by hand; rerun scripts/Build-ControlIndex.ps1.
> Steps 步骤条

| | |
|:---|:---|
| Kind | control (toolbox) |
| Base / implements | `IControl, IEventListener` |
| Source | `src/AntdUI/Controls/Steps.cs` |
| Official doc | [Steps.md](../official/Control/Steps.md) |
| Described properties | 18 |

## Properties

| Property | Type | Description | Default |
|:---|:---|:---|:---|
| `ForeColor` | `Color?` | 文字颜色 | `null` |
| `Current` | `int` | 指定当前步骤 | `0` |
| `Status` | `TStepState` | 指定当前步骤的状态 | `TStepState.Process` |
| `Vertical` | `bool` | 垂直方向 | `false` |
| `Type` | `TStepType` | 步骤条类型 | `TStepType.Default` |
| `TitlePlacement` | `TStepTitlePlacement` | 标题放置位置 | `TStepTitlePlacement.Horizontal` |
| `Percent` | `float?` | 当前步骤显示的进度(0-1)，仅默认类型生效 | `null` |
| `Gap` | `int` | 间距 | `8` |
| `LineWidth` | `int` | 线宽度 | `1` |
| `MilestoneMode` | `bool` | 全新里程碑模式 | `false` |
| `MilestoneAnimation` | `bool` | 里程碑模式下是否动画展示 | `true` |
| `MilestoneType` | `TMilestoneType` | 里程碑时间点的显示类型 | `TMilestoneType.Day` |
| `MilestoneCurrentCompleted` | `bool` | 当前里程碑已完成 | `false` |
| `MilestoneTimeFormat` | `string?` | 里程碑时间点显示格式 | `null` |
| `MilestoneTimelineThickness` | `int?` | 里程碑时间轴的显示厚度 | `10` |
| `Items` | `StepsItemCollection` | 集合 |  |
| `PauseLayout` | `bool` | 暂停布局 | `false` |
| `Index` | `int` | 线段前一个步骤的序号 |  |
