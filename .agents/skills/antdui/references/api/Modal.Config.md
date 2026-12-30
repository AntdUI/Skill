# Modal.Config

> Auto-generated from `src/AntdUI/Controls/Modal.cs` (AntdUI 2.5.2). Do not edit by hand; rerun scripts/Build-ControlIndex.ps1.
> 配置

| | |
|:---|:---|
| Nested in | `Modal` |
| Kind | other |
| Base / implements | - |
| Source | `src/AntdUI/Controls/Modal.cs` |
| Described properties | 42 |

## Properties

| Property | Type | Description | Default |
|:---|:---|:---|:---|
| `Target` | `Target` | 所属目标 |  |
| `Form` | `~~Form?~~ *(obsolete)*` | 所属窗口 |  |
| `Title` | `string?` | 标题 |  |
| `Content` | `object` | 控件/内容 |  |
| `ContentPadding` | `Size` | 内容边距 |  |
| `UseIconPadding` | `bool` | 使用图标边距 |  |
| `Width` | `int?` | 消息框宽度 |  |
| `FitScreen` | `bool` | 适配屏幕大小 |  |
| `Font` | `Font?` | 字体 |  |
| `ColorScheme` | `TAMode` | 色彩模式 |  |
| `Keyboard` | `bool` | 是否支持键盘 esc 关闭 |  |
| `Mask` | `bool` | 是否展示遮罩 |  |
| `MaskClosable` | `bool` | 点击蒙层是否允许关闭 |  |
| `ManualActivateParent` | `bool` | 关闭后手动激活父窗口 |  |
| `CloseIcon` | `bool` | 是否显示关闭图标 |  |
| `DefaultFocus` | `bool` | 默认是否焦点 |  |
| `DefaultAcceptButton` | `bool` | 默认接受OK按钮 |  |
| `CancelFont` | `Font?` | 取消按钮字体 |  |
| `OkFont` | `Font?` | 确认按钮字体 |  |
| `BtnHeight` | `int` | 按钮栏高度 |  |
| `Padding` | `Size` | 边距 |  |
| `CancelText` | `string?` | 取消按钮文字 |  |
| `OkText` | `string` | 确认按钮文字 |  |
| `OkType` | `TTypeMini` | 确认按钮类型 |  |
| `Icon` | `TType` | 图标 |  |
| `OnOk` | `Func<Config, bool>?` | 确定回调 |  |
| `OnOkAsync` | `Func<Config, Task<bool>>?` | 确定回调（异步） |  |
| `OnClosing` | `Func<Config, string?, bool>?` | 关闭回调，返回 true 允许关闭，false 阻止关闭 |  |
| `LoadingDisable` | `bool` | 禁用按钮加载 |  |
| `Tag` | `object?` | 用户定义数据 |  |
| `LoadingDisableCancel` | `bool` | 加载时禁用取消按钮 |  |
| `Draggable` | `bool` | 拖拽窗口 |  |
| `EnableSound` | `bool` | 启用声音 |  |
| `Btns` | `Btn[]?` | 自定义按钮 |  |
| `OnBtns` | `Func<Button, bool>?` | 自定义按钮回调 |  |
| `OnBtnsAsync` | `Func<Button, Task<bool>>?` | 自定义按钮回调 (异步) |  |
| `OnButtonStyle` | `Action<string, Button>?` | 自定义按钮样式回调 |  |
| `ButtonArrowNavigation` | `bool` | Enables navigation between modal buttons using the left and right arrow keys. |  |
| `Resizable` | `bool` | 是否可调整大小 |  |
| `MinimumSize` | `Size?` | 最小大小 |  |
| `MaximumSize` | `Size?` | 最大大小 |  |
| `Btn` | `class` | 按钮 |  |
