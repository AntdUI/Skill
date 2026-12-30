# Input

> Auto-generated from `src/AntdUI/Controls/Input/Input.cs` (AntdUI 2.5.2). Do not edit by hand; rerun scripts/Build-ControlIndex.ps1.
> Input 输入框

| | |
|:---|:---|
| Kind | control (toolbox) |
| Base / implements | `IControl, IEventListener, IAutoSizeControl` |
| Source | `src/AntdUI/Controls/Input/Input.cs` |
| Official doc | [Input.md](../official/Control/Input.md) |
| Described properties | 90 |

## Properties

| Property | Type | Description | Default |
|:---|:---|:---|:---|
| `OriginalBackColor` | `Color` | 原装背景颜色 | `typeof(Color), "Transparent"` |
| `ForeColor` | `Color?` | 文字颜色 | `null` |
| `BackColor` | `Color?` | 背景颜色 | `null` |
| `BackExtend` | `string?` | 背景渐变色 | `null` |
| `BackgroundImage` | `Image?` | 背景图片 | `null` |
| `BackgroundImageLayout` | `TFit` | 背景图片布局 | `TFit.Fill` |
| `SelectionColor` | `Color` | 选中颜色 | `typeof(Color), "102, 0, 127, 255"` |
| `CaretColor` | `Color?` | 光标颜色 | `null` |
| `CaretSpeed` | `int` | 光标速度 | `1000` |
| `CaretVisible` | `bool` | 确定光标是可见的还是隐藏的 | `true` |
| `BorderWidth` | `float` | 边框宽度 | `1F` |
| `BorderColor` | `Color?` | 边框颜色 | `null` |
| `BorderHover` | `Color?` | 悬停边框颜色 | `null` |
| `BorderActive` | `Color?` | 激活边框颜色 | `null` |
| `PaddingLR` | `int` | 左右边距 | `0` |
| `WaveSize` | `int` | 波浪大小 | `4` |
| `Radius` | `int` | 圆角 | `6` |
| `Round` | `bool` | 圆角样式 | `false` |
| `Status` | `TType` | 设置校验状态 | `TType.None` |
| `IconRatio` | `float` | 图标比例 | `.7F` |
| `IconRatioRight` | `float?` | 右图标比例 | `null` |
| `IconGap` | `float` | 图标与文字间距比例 | `.25F` |
| `PaddGap` | `float` | 边框间距比例 | `.4F` |
| `Prefix` | `Image?` | 前缀 | `null` |
| `PrefixSvg` | `string?` | 前缀SVG | `null` |
| `PrefixText` | `string?` | 前缀文本 | `null` |
| `LocalizationPrefixText` | `string?` | 前缀文本 | `null` |
| `PrefixFore` | `Color?` | 前缀前景色 | `null` |
| `PrefixWidth` | `int?` | 前缀宽度 | `null` |
| `PrefixFormat` | `FormatFlags` | 前缀对齐方式 | `FormatFlags.Center | FormatFlags.NoWrap` |
| `HasPrefix` | `bool` | 是否包含前缀 |  |
| `Suffix` | `Image?` | 后缀 | `null` |
| `SuffixSvg` | `string?` | 后缀SVG | `null` |
| `SuffixText` | `string?` | 后缀文本 | `null` |
| `LocalizationSuffixText` | `string?` | 后缀文本 | `null` |
| `SuffixFore` | `Color?` | 后缀前景色 | `null` |
| `SuffixWidth` | `int?` | 后缀宽度 | `null` |
| `SuffixFormat` | `FormatFlags` | 后缀对齐方式 | `FormatFlags.Center | FormatFlags.NoWrap` |
| `HasSuffix` | `bool` | 是否包含后缀 |  |
| `JoinMode` | `TJoinMode` | 组合模式 | `TJoinMode.None` |
| `JoinLeft` | `~~bool~~ *(obsolete)*` | 连接左边 | `false` |
| `JoinRight` | `~~bool~~ *(obsolete)*` | 连接右边 | `false` |
| `AllowClear` | `bool` | 支持清除 | `false` |
| `AutoScroll` | `bool` | 是否显示滚动条 | `false` |
| `HandShortcutKeys` | `~~bool~~ *(obsolete)*` | 处理快捷键 | `true` |
| `AdapterSystemMnemonic` | `bool` | 适配系统助记词 | `false` |
| `Loading` | `bool` | 加载状态 | `false` |
| `LoadingSpeedTime` | `int` | 加载速度(毫秒) | `1000` |
| `LoadingIcon` | `Image?` | 加载图标 | `null` |
| `LoadingSvg` | `string?` | 加载图标SVG | `null` |
| `LoadingValue` | `float` | 加载进度 | `0.3F` |
| `LoadingWaveValue` | `float` | 水波进度 | `0F` |
| `LoadingWaveColor` | `Color?` | 水波颜色 | `null` |
| `LoadingWaveVertical` | `bool` | 水波是否垂直 | `false` |
| `LoadingWaveSize` | `int` | 水波大小 | `2` |
| `LoadingWaveCount` | `int` | 水波数量 | `1` |
| `IsTextEmpty` | `bool` | 文本是否为空 |  |
| `Text` | `string` | 文本 | `""` |
| `SetTextSelectionEnd` | `bool` | 设置文本后选中到最后 | `false` |
| `TextTotalLine` | `int` | 文本总行 | `0` |
| `Lines` | `string[]` | 多行文本集合 |  |
| `LocalizationText` | `string?` | 文本 | `null` |
| `EmojiFont` | `string?` | Emoji字体 | `null` |
| `ImeMode` | `ImeMode` | IME(输入法编辑器)状态 | `ImeMode.NoControl` |
| `RightToLeft` | `RightToLeft` | RTL（从右到左）书写方向 | `RightToLeft.Inherit` |
| `SelectionStart` | `int` | 所选文本的起点 | `0` |
| `SelectionLength` | `int` | 所选文本的长度 | `0` |
| `AcceptsTab` | `bool` | 多行编辑是否允许输入制表符 | `false` |
| `AcceptsEscape` | `bool` | 是否允许输入退出键 | `false` |
| `AcceptsEnter` | `bool` | 是否允许输入回车键 | `false` |
| `HideSelection` | `bool` | 失去焦点时是否隐藏选定内容 | `true` |
| `UseContextMenu` | `bool` | 使用默认右键菜单 | `true` |
| `ReadOnly` | `bool` | 只读 | `false` |
| `Multiline` | `bool` | 多行文本 | `false` |
| `WordWrap` | `bool` | 自动换行 | `true` |
| `LineHeight` | `int` | 多行行高 | `0` |
| `TextAlign` | `HorizontalAlignment` | 文本对齐方向 | `HorizontalAlignment.Left` |
| `PlaceholderText` | `string?` | 水印文本 | `null` |
| `LocalizationPlaceholderText` | `string?` | 水印文本 | `null` |
| `PlaceholderColor` | `Color?` | 水印颜色 | `null` |
| `PlaceholderColorExtend` | `string?` | 水印渐变色 | `null` |
| `MaxLength` | `int` | 文本最大长度 | `32767` |
| `Variant` | `TVariant` | 形态 | `TVariant.Outlined` |
| `UseSystemPasswordChar` | `bool` | 使用密码框 | `false` |
| `PasswordChar` | `char` | 自定义密码字符 | `(char)0` |
| `PasswordCopy` | `bool` | 密码可以复制 | `false` |
| `PasswordPaste` | `bool` | 密码可以粘贴 | `true` |
| `VirtualMode` | `bool` | 虚拟模式 | `false` |
| `CanUndo` | `bool` | 是否可以撤消 |  |
| `CanRedo` | `bool` | 是否可以重做 |  |
