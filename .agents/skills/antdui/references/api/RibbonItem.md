# RibbonItem

> Auto-generated from `src/AntdUI/Controls/Ribbon/RibbonItem.cs` (AntdUI 2.5.2). Do not edit by hand; rerun scripts/Build-ControlIndex.ps1.
> RibbonItem — A single clickable item within a RibbonItemGroup.

| | |
|:---|:---|
| Kind | other |
| Base / implements | - |
| Source | `src/AntdUI/Controls/Ribbon/RibbonItem.cs` |
| Described properties | 13 |

## Properties

| Property | Type | Description | Default |
|:---|:---|:---|:---|
| `Text` | `string?` | Text label | `null` |
| `IconSvg` | `string?` | SVG icon name or content | `null` |
| `Image` | `Image?` | Image icon | `null` |
| `Size` | `RibbonItemSize` | Display size | `RibbonItemSize.Large` |
| `Enabled` | `bool` | Enabled | `true` |
| `Visible` | `bool` | Visible | `true` |
| `Tag` | `object?` | Tag | `null` |
| `Tooltip` | `string?` | Tooltip | `null` |
| `Toggle` | `bool` | Toggle mode | `false` |
| `Checked` | `bool` | Checked | `false` |
| `IsSplit` | `bool` | Split button (primary + caret) | `false` |
| `CaretRect` | `RectangleF` | Caret hit-rect for split-button items (empty when  is false). Public so  consumers can anchor their menu — use control.RectangleToScreen(Rectangle.Round(item.Ca... |  |
| `RibbonItemSize` | `enum` | Size mode for a RibbonItem. |  |
