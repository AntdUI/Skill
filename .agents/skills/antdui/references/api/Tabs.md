# Tabs

> Auto-generated from `src/AntdUI/Controls/Tabs/Tabs.cs` (AntdUI 2.5.2). Do not edit by hand; rerun scripts/Build-ControlIndex.ps1.
> Tabs 标签页

| | |
|:---|:---|
| Kind | control (toolbox) |
| Base / implements | `IControl, IEventListener` |
| Source | `src/AntdUI/Controls/Tabs/Tabs.cs` |
| Official doc | [Tabs.md](../official/Control/Tabs.md) |
| Described properties | 28 |

## Properties

| Property | Type | Description | Default |
|:---|:---|:---|:---|
| `ForeColor` | `Color?` | 文字颜色 | `null` |
| `Fill` | `Color?` | 颜色 | `null` |
| `FillHover` | `Color?` | 悬停颜色 | `null` |
| `FillActive` | `Color?` | 激活颜色 | `null` |
| `Alignment` | `TabAlignment` | 位置 | `TabAlignment.Top` |
| `Centered` | `bool` | 标签居中展示 | `false` |
| `TextCenter` | `bool` | 文本是否居中对齐（仅在Left/Right方向生效） | `false` |
| `TypExceed` | `TabTypExceed` | 超出UI类型 | `TabTypExceed.Button` |
| `EnableSwitch` | `bool` | 切换使能 | `true` |
| `EnablePageScrolling` | `bool` | 鼠标滚轮切换焦点页使能 | `true` |
| `EnablePageCloseByMouseMiddle` | `bool` | 鼠标中键关闭使能 | `true` |
| `EnablePageCloseByMouseDoubleClick` | `bool` | 鼠标双击关闭使能 | `true` |
| `CloseDisposePage` | `bool` | 关闭页面后释放 | `false` |
| `ScrollBack` | `Color?` | 滚动条颜色 | `null` |
| `ScrollFore` | `Color?` | 滚动条文本颜色 | `null` |
| `ScrollForeHover` | `Color?` | 滚动条悬停文本颜色 | `null` |
| `ScrollBackHover` | `Color?` | 滚动条悬停颜色 | `null` |
| `Style` | `IStyle` | 样式 |  |
| `Type` | `TabType` | 样式类型 | `TabType.Line` |
| `Gap` | `int` | 间距 | `8` |
| `IconRatio` | `float` | 图标比例 | `.7F` |
| `IconGap` | `float` | 图标与文字间距比例 | `.25F` |
| `TabMenuVisible` | `bool` | 是否显示头 | `true` |
| `ItemSize` | `int?` | 自定义项大小 | `null` |
| `DragOrder` | `bool` | 拖动顺序 | `false` |
| `Rotate` | `TRotate` | 旋转（用于 Left/Right 时竖排显示） | `TRotate.None` |
| `Pages` | `TabCollection` | 集合 |  |
| `SelectedIndex` | `int` | 选中序号 | `0` |
