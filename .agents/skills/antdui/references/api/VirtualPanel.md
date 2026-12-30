# VirtualPanel

> Auto-generated from `src/AntdUI/Controls/Layout/VirtualPanel.cs` (AntdUI 2.5.2). Do not edit by hand; rerun scripts/Build-ControlIndex.ps1.
> VirtualPanel 虚拟容器

| | |
|:---|:---|
| Kind | control (toolbox) |
| Base / implements | `IControl, IEventListener` |
| Source | `src/AntdUI/Controls/Layout/VirtualPanel.cs` |
| Described properties | 21 |

## Properties

| Property | Type | Description | Default |
|:---|:---|:---|:---|
| `Items` | `VirtualCollection` | 集合 |  |
| `Radius` | `int` | 圆角 | `6` |
| `RadiusAlign` | `TAlignRound` | 圆角方向 | `TAlignRound.ALL` |
| `Shadow` | `int` | 阴影 | `0` |
| `ShadowColor` | `Color?` | 阴影颜色 | `null` |
| `ShadowOffsetX` | `int` | 阴影偏移X | `0` |
| `ShadowOffsetY` | `int` | 阴影偏移Y | `0` |
| `ShadowOpacity` | `float` | 阴影透明度 | `0.1F` |
| `ShadowOpacityAnimation` | `bool` | 阴影透明度动画使能 | `false` |
| `ShadowOpacityHover` | `float` | 悬停阴影后透明度 | `0.3F` |
| `ShadowAlign` | `TAlignMini` | 阴影方向 | `TAlignMini.None` |
| `Gap` | `int` | 间距 | `0` |
| `Empty` | `bool` | 是否显示空样式 | `false` |
| `EmptyText` | `string?` | 数据为空显示文字 | `null` |
| `EmptyImage` | `Image?` | 数据为空显示图片 | `null` |
| `Wrap` | `bool` | 换行 | `true` |
| `Waterfall` | `bool` | 瀑布流 | `false` |
| `AlignItems` | `TAlignItems` | 侧轴(纵轴)对齐方式 | `TAlignItems.Start` |
| `JustifyContent` | `TJustifyContent` | 主轴(横轴)对齐方式 | `TJustifyContent.Start` |
| `AlignContent` | `TAlignContent` | 没有占用交叉轴上所有可用的空间时对齐容器内的各项(垂直) | `TAlignContent.Start` |
| `PauseLayout` | `bool` | 暂停布局 | `false` |
