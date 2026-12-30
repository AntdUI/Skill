# DockPanel

> Auto-generated from `src/AntdUI/Controls/Docking/DockPanel.cs` (AntdUI 2.5.2). Do not edit by hand; rerun scripts/Build-ControlIndex.ps1.
> DockPanel 停靠面板

| | |
|:---|:---|
| Kind | control (toolbox) |
| Base / implements | `IControl` |
| Source | `src/AntdUI/Controls/Docking/DockPanel.cs` |
| Described properties | 9 |

## Properties

| Property | Type | Description | Default |
|:---|:---|:---|:---|
| `BackColor` | `Color?` | Background | `null` |
| `AutoHideStripSize` | `int` | Auto-hide strip thickness | `22` |
| `SplitterSize` | `int` | Splitter bar thickness | `4` |
| `Locked` | `bool` | Lock layout — disables drag, splitters, and pane chrome buttons | `false` |
| `AllowMaximize` | `bool` | Allow per-pane maximize (icon + double-click) | `false` |
| `Panes` | `ReadOnlyCollection<DockPane>` | All active (non-floating) panes in this DockPanel. |  |
| `FloatWindows` | `ReadOnlyCollection<DockFloatWindow>` | All float windows spawned by this DockPanel. |  |
| `CycleSwitcherEnabled` | `bool` | Ctrl+Tab shows VS-style switcher popup | `true` |
| `MaximizedPane` | `DockPane?` | Currently maximized pane (or null). A maximized pane fills the full client area; sibling panes are temporarily hidden. Toggle via . |  |
