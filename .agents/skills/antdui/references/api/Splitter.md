# Splitter

> Auto-generated from `src/AntdUI/Controls/Splitter.cs` (AntdUI 2.5.2). Do not edit by hand; rerun scripts/Build-ControlIndex.ps1.
> Splitter 分隔面板

| | |
|:---|:---|
| Kind | control (toolbox) |
| Base / implements | `IControl, IMessageFilter` |
| Source | `src/AntdUI/Controls/Splitter.cs` |
| Official doc | [Splitter.md](../official/Control/Splitter.md) |
| Described properties | 29 |

## Properties

| Property | Type | Description | Default |
|:---|:---|:---|:---|
| `Vertical` | `bool` | 是否垂直方向 | `false` |
| `BarSize` | `int` | 分割线粗细 | `2` |
| `UseMessageFilter` | `bool` | 是否使用 IMessageFilter 弥补 TriggerSize 触发区域大小（同时控制折叠按钮显示） | `true` |
| `ReserveTrigger` | `bool` | 布局时是否根据 TriggerSize 预留边距 | `false` |
| `TriggerSize` | `int` | 拖拽触发区域大小 | `6` |
| `CollapseButtonSize` | `Size` | 折叠按钮大小 | `typeof(Size), "24, 12"` |
| `CollapseButtonGap` | `int` | 折叠按钮与分割线的间距 | `4` |
| `DraggerSize` | `int` | 拖拽标识长度 | `20` |
| `ShowDragger` | `bool` | 是否显示拖拽标识 | `true` |
| `Lazy` | `bool` | 延迟渲染模式：拖拽过程中不实时更新面板大小，松手后再应用 | `false` |
| `UseCache` | `bool` | 拖拽和折叠动画时使用缓存位图动画 | `true` |
| `CollapseMotion` | `bool` | 折叠/展开动画 | `false` |
| `CollapsePanel` | `ADCollapsePanel` | 点击后收起的面板（开启后在滑块中直接点击折叠/展开，需对应 SplitterPanel.Collapsible = true） | `ADCollapsePanel.None` |
| `BarBack` | `Color?` | 分割线颜色 | `null` |
| `BarBackHover` | `Color?` | 分割线悬浮颜色 | `null` |
| `BarBackActive` | `Color?` | 分割线激活颜色 | `null` |
| `DraggerBack` | `Color?` | 拖拽标识颜色 | `null` |
| `DraggerBackHover` | `Color?` | 拖拽标识悬浮颜色 | `null` |
| `PreviewBack` | `Color?` | 延迟模式预览条颜色 | `null` |
| `CollapseBack` | `Color?` | 折叠按钮背景色 | `null` |
| `CollapseBackHover` | `Color?` | 折叠按钮悬浮背景色 | `null` |
| `CollapseIconColor` | `Color?` | 折叠图标颜色 | `null` |
| `CollapseIconHoverColor` | `Color?` | 折叠图标悬浮颜色 | `null` |
| `Panels` | `SplitterPanelCollection` | 面板集合 |  |
| `SplitterSize` | `~~int~~ *(obsolete)*` | 滑块大小（已过时） |  |
| `SplitterBack` | `~~Color?~~ *(obsolete)*` | 滑块背景（已过时） |  |
| `SplitterBackMove` | `~~Color?~~ *(obsolete)*` | 滑块移动背景（已过时） |  |
| `SplitterWidth` | `~~int~~ *(obsolete)*` | 确定拆分器的粗细（已过时） |  |
| `SplitterDistance` | `~~int~~ *(obsolete)*` | 拆分器与左边缘或上边缘的距离，像素（已过时） |  |
