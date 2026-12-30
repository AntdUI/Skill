# Menu

> Auto-generated from `src/AntdUI/Controls/Menu.cs` (AntdUI 2.5.2). Do not edit by hand; rerun scripts/Build-ControlIndex.ps1.
> Menu 导航菜单

| | |
|:---|:---|
| Kind | control (toolbox) |
| Base / implements | `IControl, SubLayeredForm, IEventListener` |
| Source | `src/AntdUI/Controls/Menu.cs` |
| Official doc | [Menu.md](../official/Control/Menu.md) |
| Described properties | 39 |

## Properties

| Property | Type | Description | Default |
|:---|:---|:---|:---|
| `BackHover` | `Color?` | 悬停背景颜色 | `null` |
| `BackActive` | `Color?` | 激活背景颜色 | `null` |
| `ForeColor` | `Color?` | 文字颜色 | `null` |
| `ForeActive` | `Color?` | 激活字体颜色 | `null` |
| `Radius` | `int` | 圆角 | `6` |
| `Round` | `bool` | 圆角样式 | `false` |
| `FocusMode` | `TFocusMode` | 焦点模式 | `TFocusMode.None` |
| `FocusModeColor` | `Color?` | 焦点模式颜色 | `null` |
| `FocusModeSize` | `int` | 焦点模式大小 | `2` |
| `FocusModeSizeRatio` | `float?` | 焦点模式大小比例 | `null` |
| `FocusModeAlign` | `TAlignMini` | 焦点模式方向 | `TAlignMini.None` |
| `Gap` | `int?` | 间距 | `null` |
| `IconGap` | `int?` | 图标与文字间距比例 | `null` |
| `itemMargin` | `int?` | 菜单项外间距 | `null` |
| `InlineIndent` | `int?` | 缩进宽度 | `null` |
| `IconRatio` | `float` | 图标比例 | `1.2F` |
| `ArrowRatio` | `float?` | 箭头比例 | `null` |
| `Mode` | `TMenuMode` | 菜单类型 | `TMenuMode.Inline` |
| `IsModeNeedDropDown` | `bool` | 菜单类型是否需要弹出下拉 |  |
| `IsModeHorizontal` | `bool` | 菜单类型是否横向 |  |
| `HorizontalAlign` | `TOrientation` | 水平对齐（仅水平模式生效，None 居中） | `TOrientation.Left` |
| `Trigger` | `Trigger` | 触发下拉的行为 | `Trigger.Hover` |
| `UseMnemonic` | `bool` | 如果为 true，则文本中前面有(&)号的第一个字符将用作菜单项的助记键 | `true` |
| `Indent` | `bool` | 常规缩进 | `false` |
| `Unique` | `bool` | 只保持一个子菜单的展开 | `false` |
| `ShowSubBack` | `bool` | 显示子菜单背景 | `false` |
| `AutoCollapse` | `bool` | 自动折叠 | `false` |
| `Collapsed` | `bool` | 是否折叠 | `false` |
| `TooltipConfig` | `TooltipConfig?` | 超出文字提示配置 | `null` |
| `MouseRightCtrl` | `bool` | 鼠标右键控制 | `true` |
| `ScrollBarBlock` | `bool` | 滚动条遮挡 | `false` |
| `DropDownPadding` | `Size` | 下拉边距 | `typeof(Size), "16, 10"` |
| `DropIconRatio` | `float` | 下拉图标比例 | `0.7F` |
| `DropIconGap` | `float` | 下拉图标边距比例 | `0.25F` |
| `DropDownOffset` | `Size` | 下拉菜单偏移量 | `typeof(Size), "0, 0"` |
| `Items` | `MenuItemCollection` | 菜单集合 |  |
| `PauseLayout` | `bool` | 暂停布局 | `false` |
| `CollapseWidth` | `int` | 展开之前宽度 |  |
| `CollapsedWidth` | `int` | 展开后宽度 |  |
