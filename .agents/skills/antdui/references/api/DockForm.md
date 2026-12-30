# DockForm

> Auto-generated from `src/AntdUI/Controls/Docking/DockForm.cs` (AntdUI 2.5.2). Do not edit by hand; rerun scripts/Build-ControlIndex.ps1.
> DockForm — optional -based wrapper that adapts a Form into an . The form's root  is exposed as

| | |
|:---|:---|
| Kind | form |
| Base / implements | `BorderlessForm, IDockContent` |
| Source | `src/AntdUI/Controls/Docking/DockForm.cs` |
| Described properties | 10 |

## Properties

| Property | Type | Description | Default |
|:---|:---|:---|:---|
| `PersistId` | `string` | Stable persistence id | `""` |
| `DockTitle` | `string` | Dock title | `""` |
| `DockIconSvg` | `string?` | Dock icon (SVG key) | `null` |
| `ContentControl` | `Control` | Host panel for DockForm's child controls — serves as . |  |
| `CanClose` | `bool` | Allow close | `true` |
| `CanFloat` | `bool` | Allow float | `true` |
| `CanAutoHide` | `bool` | Allow auto-hide | `true` |
| `AllowDock` | `bool` | Allow dock | `true` |
| `HideOnClose` | `bool` | Hide rather than close when the close button is pressed | `false` |
| `DockZone` | `DockPosition` | Preferred dock zone | `DockPosition.Right` |
