# OutlookBar

> Auto-generated from `src/AntdUI/Controls/OutlookBar/OutlookBar.cs` (AntdUI 2.5.2). Do not edit by hand; rerun scripts/Build-ControlIndex.ps1.
> OutlookBar 导航栏

| | |
|:---|:---|
| Kind | control (toolbox) |
| Base / implements | `IControl` |
| Source | `src/AntdUI/Controls/OutlookBar/OutlookBar.cs` |
| Described properties | 14 |

## Properties

| Property | Type | Description | Default |
|:---|:---|:---|:---|
| `BackColor` | `Color?` | Background color | `null` |
| `ForeColor` | `Color?` | Foreground color | `null` |
| `HeaderHeight` | `int` | Header height | `32` |
| `ItemHeight` | `int` | Item height | `36` |
| `FooterHeight` | `int` | Footer icon strip height | `32` |
| `Radius` | `int` | Corner radius | `0` |
| `Expanded` | `bool` | Expanded | `true` |
| `CollapsedWidth` | `int` | Collapsed width | `60` |
| `ToggleStripHeight` | `int` | Toggle strip height | `26` |
| `HeaderSplitResize` | `bool` | Allow dragging header/body splitter to change visible header count | `true` |
| `Panels` | `List<OutlookPanel>` | Panels |  |
| `SelectedIndex` | `int` | Selected panel index | `-1` |
| `SelectedItem` | `OutlookItem?` | Persistent item selection within the currently-selected panel. Set to null to clear. Changing this fires . Cleared automatically when the selected panel changes... |  |
| `PanelsVisible` | `int` | Max panels visible in stack before overflow to footer | `0` |
