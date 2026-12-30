# Button

> Auto-generated from `src/AntdUI/Controls/Button.cs` (AntdUI 2.5.2). Do not edit by hand; rerun scripts/Build-ControlIndex.ps1.
> Button 按钮

| | |
|:---|:---|
| Kind | control (toolbox) |
| Base / implements | `IControl, IButtonControl, IEventListener, IAutoSizeControl` |
| Source | `src/AntdUI/Controls/Button.cs` |
| Official doc | [Button.md](../official/Control/Button.md) |
| Described properties | 103 |

## Properties

| Property | Type | Description | Default |
|:---|:---|:---|:---|
| `OriginalBackColor` | `Color` | 原装背景颜色 | `typeof(Color), "Transparent"` |
| `ForeColor` | `Color?` | 文字颜色 | `null` |
| `ForeHover` | `Color?` | 悬停文字颜色 | `null` |
| `ForeActive` | `Color?` | 激活文字颜色 | `null` |
| `BackColor` | `Color?` | 背景颜色 | `null` |
| `BackExtend` | `string?` | 背景渐变色 | `null` |
| `BackHover` | `Color?` | 悬停背景颜色 | `null` |
| `BackActive` | `Color?` | 激活背景颜色 | `null` |
| `BackgroundImage` | `Image?` | 背景图片 | `null` |
| `BackgroundImageLayout` | `TFit` | 背景图片布局 | `TFit.Fill` |
| `HoverAnimation` | `int` | 悬停动画时长 | `200` |
| `DefaultBack` | `Color?` | Default模式背景颜色 | `null` |
| `DefaultBorderColor` | `Color?` | Default模式边框颜色 | `null` |
| `BorderWidth` | `float` | 边框宽度 | `0F` |
| `BorderColor` | `Color?` | 边框颜色 | `null` |
| `BorderHover` | `Color?` | 悬停边框颜色 | `null` |
| `BorderActive` | `Color?` | 激活边框颜色 | `null` |
| `WaveSize` | `int` | 波浪大小 | `4` |
| `WaveColor` | `Color?` | 波浪颜色 | `null` |
| `WaveColorExtend` | `string?` | 波浪渐变色 | `null` |
| `WaveShadow` | `bool` | 波浪投影 | `false` |
| `WavePadding` | `bool` | 波浪投影边距 | `true` |
| `WaveShadowSize` | `int?` | 波浪投影大小 | `null` |
| `Radius` | `int` | 圆角 | `6` |
| `Shape` | `TShape` | 形状 | `TShape.Default` |
| `DisplayStyle` | `TButtonDisplayStyle` | 指定显示图像还是文本 | `TButtonDisplayStyle.Default` |
| `Type` | `TTypeMini` | 类型 | `TTypeMini.Default` |
| `Ghost` | `bool` | 幽灵属性，使按钮背景透明 | `false` |
| `RespondRealAreas` | `bool` | 响应真实区域 | `false` |
| `ShowArrow` | `bool` | 显示箭头 | `false` |
| `IsLink` | `bool` | 箭头链接样式 | `false` |
| `ArrowProg` | `float` | 箭头角度 | `-1F` |
| `UseMnemonic` | `bool` | 如果为 true，则前面有(&)号 的第一个字符将用作按钮的助记键 | `true` |
| `Text` | `string?` | 文本 | `null` |
| `LocalizationText` | `string?` | 文本 | `null` |
| `TextAlign` | `ContentAlignment` | 文本位置 | `ContentAlignment.MiddleCenter` |
| `VirtualWidth` | `int?` | 虚拟宽度 | `null` |
| `TextCenterHasIcon` | `bool` | 文本居中显示(包含图标后) | `false` |
| `AutoEllipsis` | `bool` | 文本超出自动处理 | `false` |
| `TextMultiLine` | `bool` | 是否多行 | `false` |
| `IconRatio` | `float` | 图标比例 | `.7F` |
| `IconGap` | `float` | 图标与文字间距比例 | `.25F` |
| `Icon` | `Image?` | 图标 | `null` |
| `IconSvg` | `string?` | 图标SVG | `null` |
| `HasIcon` | `bool` | 是否包含图标 |  |
| `IconSize` | `Size` | 图标大小 | `typeof(Size), "0, 0"` |
| `IconHover` | `Image?` | 悬停图标 | `null` |
| `IconHoverSvg` | `string?` | 悬停图标SVG | `null` |
| `IconHoverAnimation` | `int` | 悬停图标动画时长 | `200` |
| `IconPosition` | `TAlignMini` | 按钮图标组件的位置 | `TAlignMini.Left` |
| `AutoToggle` | `bool` | 点击时自动改变选中状态 | `false` |
| `Toggle` | `bool` | 选中状态 | `false` |
| `ToggleText` | `string?` | 切换文本 | `null` |
| `LocalizationToggleText` | `string?` | 切换文本 | `null` |
| `ToggleIcon` | `Image?` | 切换图标 | `null` |
| `ToggleIconSvg` | `string?` | 切换图标SVG | `null` |
| `HasToggleIcon` | `bool` | 是否包含切换图标 |  |
| `ToggleIconHover` | `Image?` | 切换悬停图标 | `null` |
| `ToggleIconHoverSvg` | `string?` | 切换悬停图标SVG | `null` |
| `IconToggleAnimation` | `int` | 图标切换动画时长 | `200` |
| `ToggleFore` | `Color?` | 切换文字颜色 | `null` |
| `ToggleForeHover` | `Color?` | 切换悬停文字颜色 | `null` |
| `ToggleForeActive` | `Color?` | 切换激活文字颜色 | `null` |
| `ToggleType` | `TTypeMini?` | 切换类型 | `null` |
| `ToggleBackColor` | `Color?` | 切换背景颜色 | `null` |
| `ToggleBack` | `Color?` | 切换背景颜色 | `null` |
| `ToggleBackExtend` | `string?` | 切换背景渐变色 | `null` |
| `ToggleBackHover` | `Color?` | 切换悬停背景颜色 | `null` |
| `ToggleBackActive` | `Color?` | 切换激活背景颜色 | `null` |
| `ToggleBorderColor` | `Color?` | 切换边框颜色 | `null` |
| `ToggleBorderHover` | `Color?` | 切换悬停边框颜色 | `null` |
| `ToggleBorderActive` | `Color?` | 切换激活边框颜色 | `null` |
| `ToggleDefaultBack` | `Color?` | 切换Default模式背景颜色 | `null` |
| `ToggleDefaultBorderColor` | `Color?` | 切换Default模式边框颜色 | `null` |
| `Loading` | `bool` | 加载状态 | `false` |
| `LoadingSpeedTime` | `int` | 加载速度(毫秒) | `1000` |
| `LoadingIcon` | `Image?` | 加载图标 | `null` |
| `LoadingSvg` | `string?` | 加载图标SVG | `null` |
| `LoadingRespondClick` | `bool` | 加载响应点击 | `false` |
| `LoadingValue` | `float` | 加载进度 | `0.3F` |
| `LoadingWaveValue` | `float` | 水波进度 | `0F` |
| `LoadingWaveColor` | `Color?` | 水波颜色 | `null` |
| `LoadingWaveVertical` | `bool` | 水波是否垂直 | `false` |
| `LoadingWaveSize` | `int` | 水波大小 | `2` |
| `LoadingWaveCount` | `int` | 水波数量 | `1` |
| `JoinMode` | `TJoinMode` | 组合模式 | `TJoinMode.None` |
| `JoinLeft` | `~~bool~~ *(obsolete)*` | 连接左边 | `false` |
| `JoinRight` | `~~bool~~ *(obsolete)*` | 连接右边 | `false` |
| `ExtraMouseDown` | `bool` | 激活状态 | `false` |
| `ExtraMouseHover` | `bool` | 悬停状态 | `false` |
| `AutoSize` | `bool` | 自动大小 | `false` |
| `AutoSizeMode` | `TAutoSize` | 自动大小模式 | `TAutoSize.None` |
| `HasFocus` | `bool` | 是否存在焦点 | `false` |
| `ForeColor` | `Color?` | 文字颜色 |  |
| `ForeHover` | `Color?` | 悬停文字颜色 |  |
| `ForeActive` | `Color?` | 激活文字颜色 |  |
| `BackColor` | `Color?` | 背景颜色 |  |
| `BackHover` | `Color?` | 悬停背景颜色 |  |
| `BackActive` | `Color?` | 激活背景颜色 |  |
| `BorderColor` | `Color?` | 边框颜色 |  |
| `BorderHover` | `Color?` | 悬停边框颜色 |  |
| `BorderActive` | `Color?` | 激活边框颜色 |  |
| `Cs` | `struct` | 按钮配色结果（值类型，避免渲染时堆分配） |  |
