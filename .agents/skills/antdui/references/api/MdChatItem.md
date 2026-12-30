# MdChatItem

> Auto-generated from `src/AntdUI/Controls/Chat/MdChatItem.cs` (AntdUI 2.5.2). Do not edit by hand; rerun scripts/Build-ControlIndex.ps1.
> Markdown 消息项（AI 消息直出） 复用  的解析 / 排版 / 绘制 / 选区能力，在聊天气泡内渲染完整 Markdown： 标题、列表、表格、引用、代码块（含 Diff 高亮）、图片、超链接、粗体 / 删除线等。 支持鼠标拖选 + Ctrl+C / Ctrl+A 复制，以及流式追加（）实现逐字输出。

| | |
|:---|:---|
| Kind | other |
| Base / implements | `IChatItem` |
| Source | `src/AntdUI/Controls/Chat/MdChatItem.cs` |
| Described properties | 10 |

## Properties

| Property | Type | Description | Default |
|:---|:---|:---|:---|
| `ID` | `string?` | ID | `null` |
| `Me` | `bool` | 本人 | `false` |
| `Time` | `string?` | 时间 | `null` |
| `Icon` | `Image?` | 图标 | `null` |
| `Name` | `string?` | 名称 | `null` |
| `Text` | `string` | Markdown 文本 |  |
| `BasePath` | `string?` | 相对路径基路径（本地目录或 URL） | `null` |
| `Selectable` | `bool` | 是否允许选中复制 | `true` |
| `Fore` | `Color?` | 文字颜色 | `null` |
| `Loading` | `bool` | 加载中 | `false` |
