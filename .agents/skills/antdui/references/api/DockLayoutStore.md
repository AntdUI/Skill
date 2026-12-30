# DockLayoutStore

> Auto-generated from `src/AntdUI/Controls/Docking/DockLayoutStore.cs` (AntdUI 2.5.2). Do not edit by hand; rerun scripts/Build-ControlIndex.ps1.
> Named-layout manager for . Wraps  with a dictionary keyed by layout name (e.g. "Default", "Debug", "Review") plus Apply / Delete / Names operations and a combin...

| | |
|:---|:---|
| Kind | other |
| Base / implements | - |
| Source | `src/AntdUI/Controls/Docking/DockLayoutStore.cs` |
| Described properties | 3 |

## Properties

| Property | Type | Description | Default |
|:---|:---|:---|:---|
| `Names` | `IEnumerable<string>` | All layout names. Enumerates the underlying dictionary keys — no allocation per access. |  |
| `Count` | `int` | Number of stored layouts. |  |
| `DockLayoutStoreAction` | `enum` | Action that triggered a  event. |  |
