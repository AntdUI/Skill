# Preview.Config

> Auto-generated from `src/AntdUI/Controls/Preview.cs` (AntdUI 2.5.2). Do not edit by hand; rerun scripts/Build-ControlIndex.ps1.
> 配置

| | |
|:---|:---|
| Nested in | `Preview` |
| Kind | other |
| Base / implements | - |
| Source | `src/AntdUI/Controls/Preview.cs` |
| Described properties | 18 |

## Properties

| Property | Type | Description | Default |
|:---|:---|:---|:---|
| `Form` | `Form` | 所属窗口 |  |
| `Content` | `object` | 内容 |  |
| `ContentCount` | `int` | 内容数量 |  |
| `Fit` | `TFit?` | 图片布局 |  |
| `Keyboard` | `bool` | 是否支持键盘 esc 关闭 |  |
| `MaskClosable` | `bool` | 点击空白处是否允许关闭 |  |
| `Loop` | `bool` | 是否允许循环切换（超过1张图时生效） |  |
| `Tag` | `object?` | 用户定义数据 |  |
| `OnSelectIndexChanged` | `Func<int, bool>?` | SelectIndex 改变回调 |  |
| `ShowBtn` | `bool` | 是否显示按钮 |  |
| `ShowDefaultBtn` | `bool` | 是否显示默认按钮 |  |
| `BtnSize` | `Size` | 按钮大小 |  |
| `BtnIconSize` | `int` | 按钮图标大小 |  |
| `BtnLRSize` | `int` | 左右按钮大小 |  |
| `ContainerPadding` | `int` | 容器边距 |  |
| `BtnPadding` | `Size` | 按钮边距 |  |
| `Btns` | `Btn[]?` | 自定义按钮 |  |
| `OnBtns` | `Action<string, BtnEvent>?` | 自定义按钮回调 |  |
