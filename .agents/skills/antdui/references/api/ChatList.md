# ChatList

> Auto-generated from `src/AntdUI/Controls/Chat/ChatList.cs` (AntdUI 2.5.2). Do not edit by hand; rerun scripts/Build-ControlIndex.ps1.
> ChatList 气泡聊天列表

| | |
|:---|:---|
| Kind | control (toolbox) |
| Base / implements | `IControl` |
| Source | `src/AntdUI/Controls/Chat/ChatList.cs` |
| Described properties | 17 |

## Properties

| Property | Type | Description | Default |
|:---|:---|:---|:---|
| `Items` | `ChatItemCollection` | 数据集合 |  |
| `EmojiFont` | `string?` | Emoji字体 | `null` |
| `EmojiRatio` | `float` | 表情图标比例 | `1F` |
| `SelectionColor` | `Color?` | 选中颜色 | `null` |
| `SelectionColorMe` | `Color?` | 选中颜色(我) | `null` |
| `ForeBubble` | `Color?` | 气泡文本颜色(对方) | `null` |
| `BackBubble` | `Color?` | 气泡背景色(对方) | `null` |
| `BackActiveBubble` | `Color?` | 气泡激活背景色(对方) | `null` |
| `ForeBubbleMe` | `Color?` | 气泡文本颜色(我) | `null` |
| `BackBubbleMe` | `Color?` | 气泡背景色(我) | `null` |
| `BackActiveBubbleMe` | `Color?` | 气泡激活背景色(我) | `null` |
| `IconLess` | `bool` | 隐藏图标 | `false` |
| `ItemGap` | `int` | 每项之间的间隙 | `0` |
| `BubbleGap` | `float` | 气泡间隙 | `.75F` |
| `EnabledClickImage` | `bool` | 点击图片使能 | `false` |
| `ShowTimeFocused` | `bool` | 仅焦点项才显示时间 | `false` |
| `FocusedChatItem` | `IChatItem?` | 焦点消息项 |  |
