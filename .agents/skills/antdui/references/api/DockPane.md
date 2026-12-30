# DockPane

> Auto-generated from `src/AntdUI/Controls/Docking/DockPane.cs` (AntdUI 2.5.2). Do not edit by hand; rerun scripts/Build-ControlIndex.ps1.
> DockPane — single-region tabbed container. Composes  for multi-content panes, parents the active  into a child host Panel. Renders its own title bar via the Can...

| | |
|:---|:---|
| Kind | control |
| Base / implements | `IControl` |
| Source | `src/AntdUI/Controls/Docking/DockPane.cs` |
| Described properties | 8 |

## Properties

| Property | Type | Description | Default |
|:---|:---|:---|:---|
| `Position` | `DockPosition` | Position inside the owning . |  |
| `State` | `DockState` | Current visible state (Docked / Float / AutoHide). |  |
| `SizeRatio` | `float` | Relative size hint (0..1) of the pane along its dock axis. |  |
| `Contents` | `ReadOnlyCollection<IDockContent>` | Contents hosted in this pane. |  |
| `SelectedIndex` | `int` | Index of the active tab (or -1 if empty). |  |
| `ActiveContent` | `IDockContent?` | Currently-visible content (or null). |  |
| `TitleHeight` | `int` | Title bar height | `26` |
| `TabHeight` | `int` | Tab strip height | `28` |
