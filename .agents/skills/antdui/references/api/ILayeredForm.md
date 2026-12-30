# ILayeredForm

> Auto-generated from `src/AntdUI/Forms/LayeredWindow/ILayeredForm.cs` (AntdUI 2.5.2). Do not edit by hand; rerun scripts/Build-ControlIndex.ps1.

| | |
|:---|:---|
| Kind | form |
| Base / implements | `Form, IMessage` |
| Source | `src/AntdUI/Forms/LayeredWindow/ILayeredForm.cs` |
| Described properties | 5 |

## Properties

| Property | Type | Description | Default |
|:---|:---|:---|:---|
| `Generation` | `int` | 当前会话世代号；无会话时恒为 0。 |  |
| `TargetRect` | `Rectangle` | 目标区域 |  |
| `CanLoadMessage` | `bool` | 加载后绑定消息 | `true` |
| `CloseMode` | `CloseMode` | 关闭行为 | `CloseMode.None` |
| `AreaJudge` | `bool` | 区域判断模式 | `false` |
