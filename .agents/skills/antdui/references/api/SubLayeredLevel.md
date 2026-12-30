# SubLayeredLevel

> Auto-generated from `src/AntdUI/Forms/LayeredWindow/SubLayeredLevel.cs` (AntdUI 2.5.2). Do not edit by hand; rerun scripts/Build-ControlIndex.ps1.
> 子浮层层级管理 而钩子是遍历全部浮层后才判断拦截，同一个按键会被所有层级收到。 这里以「所属控件 → 当前活动层级」记录状态，各层只有在自己等于活动层级时才响应键盘， 避免父子层同时移动，或一次 Esc 关掉整条层级链。

| | |
|:---|:---|
| Kind | form |
| Base / implements | - |
| Source | `src/AntdUI/Forms/LayeredWindow/SubLayeredLevel.cs` |
| Described properties | 0 |

_No properties with [Description] were found on this class (it may be a container, event-args type, or nested helper). See the source file._
