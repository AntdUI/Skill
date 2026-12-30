# 为 AntdUI 开发控件：IControl 与 Canvas 绘制

> 本文是 [`official/CONTRIBUTING.zh.md`](official/CONTRIBUTING.zh.md) 第 2 章的可操作摘要，并补充一份可直接复制的完整控件模板。
> 凡与源码冲突，以 `src/AntdUI/Controls/IControl.cs`、`src/AntdUI/Lib/EventHub.cs`、`src/AntdUI/Lib/AnimationTask.cs` 为准。

## 1. 目录与边界

| 内容 | 位置 |
|:---|:---|
| 新控件 | `src/AntdUI/Controls/`（独立/大型控件用子文件夹，如 `Chat/`、`Table/`） |
| 核心绘制类 | `src/AntdUI/Controls/Core/` |
| 窗口 / 分层窗口 | `src/AntdUI/Forms/`、`Forms/LayeredWindow/` |
| 工具（Win32、SVG、Helper） | `src/AntdUI/Lib/`、`Lib/Helper/` |
| 枚举 / 事件 / 主题 | `Enum/`、`Events/`、`Style/` |
| 示例 | `example/Demo/`（新功能必须补测试用例） |

硬性边界：**只做 UI**（禁止 HTTP、文件传输、数据库、业务计算、账号体系）；不引入浏览器内核 / ORM / 日志框架；多框架兼容（`net40` ~ `net11.0`），框架特有 API 用 `#if`；新增 `PackageReference` 必须先与维护者确认。

## 2. 基类选择

| 要做的东西 | 继承 |
|:---|:---|
| 普通自绘控件 | `IControl`（构造函数传 `ControlType`） |
| 窗口 | `BaseForm`（保留系统标题栏）/ `Window`（无边框 + DWM 阴影 + 贴边）/ `BorderlessForm`（GDI 阴影无边框） |
| 下拉、菜单、气泡、抽屉等浮层 | `ILayeredForm` 体系（见 §7） |
| 需要响应全局 DPI / 主题 / 语言 | 额外实现 `IEventListener` |

`ControlType` 决定焦点与点击行为：

| 值 | 适合 | 差异 |
|:---|:---|:---|
| `Default` | 纯展示（Label、Tag、图片） | 不进 Tab 顺序、不抢焦点 |
| `Select` | 输入 / 选择类 | 可获得焦点，支持键盘 |
| `Button` | 点击类 | 在 `Select` 基础上关闭系统双击派发，避免双击触发两次 `Click` |

## 3. 绘制模型

```csharp
protected override void OnDrawBg(DrawEventArgs e) { /* 背景 */ }
protected override void OnDraw(DrawEventArgs e)
{
    base.OnDraw(e);
    var fore = Colour.Text.Get(ColorScheme, nameof(MyControl), Name);
    e.Canvas.DrawText(Text, Font, fore, e.Rect, FormatFlags.Left | FormatFlags.VerticalCenter);
}
```

- 基类 `OnPaint` 依次调用 `OnDrawBg` → `OnDraw`，两者都拿到 `e.Canvas`（本控件绘制对象）与 `e.Rect`（可用区域）。
- **不要在 `OnPaint` 里画业务内容**，会被 `OnDraw` 覆盖。`OnPaint` 只在封装系统控件、临时需要 Canvas 时用（`e.Graphics.High(Dpi)`）。
- 需要把控件渲染成图片（导出、缓存）时调用 `DrawBitmap()`。

### Canvas 常用能力

```csharp
e.Canvas.DrawText("Hello 👍", Font, fore, rect, FormatFlags.Left | FormatFlags.VerticalCenter);
int h  = e.Canvas.MeasureText("Hello 👍", Font, rect.Width, flags);   // 可能含 Emoji 用 MeasureText/DrawText
int w  = e.Canvas.MeasureString("纯文本", Font);                      // 确定不含 Emoji 才用
e.Canvas.String("纯文本", Font, brush, rect);                          // StringFormat 重载已 [Obsolete]
e.Canvas.Image(bmp, rect, 0.5F);                                       // 带透明度
e.Canvas.Image(rectF, bmp, TFit.Contain);                              // 按布局适配
e.Canvas.Svg(svg, rect, colour);                                       // SVG 染色 + DPI 适配
e.Canvas.PaintShadow(config, rect, rectRead, radius, round);           // 阴影
e.Canvas.PaintEmpty(rect, Font, fore, "暂无数据", image);              // 空状态
e.Graphics.High(Dpi);      // 封装系统控件时在 OnPaint 里取 Canvas
e.Graphics.HighLay();      // 离屏位图（Bitmap + Graphics.FromImage）
```

## 4. 取色、DPI、区域

```csharp
// 每个控件可独立指定色彩模式
public TAMode ColorScheme { get; set; } = TAMode.Auto;

// 匹配顺序：色卡代号+实例 Name → 色卡代号+类名 → 色卡代号 → 系统色
Color fore  = Colour.Text.Get(ColorScheme, nameof(MyControl), Name);
Color back  = Colour.Primary.Get(ColorScheme, nameof(MyControl), Name);
Color badge = Colour.Warning.GetSymbol(ColorScheme, symbol, nameof(MyControl), Name); // 带颜色代号

int height = (int)(32 * Dpi);                       // 1f = 100%，1.5f = 150%
public override GraphicsPath RenderRegion => ClientRectangle.RoundPath(Radius * Dpi); // 圆角/内边距控件必须重写
// ReadRectangle => ClientRectangle.PaddingRect(Padding) 表示内容区
```

- **不要写死颜色值。** 固定色做成公开属性（`public Color BadgeColor { get; set; } = ...`），默认值再取色卡。
- 不重写 `RenderRegion` 的圆角控件，Spin 遮罩 / 覆盖层会显示成矩形。
- 跨控件响应 DPI 变化用 `IEventListener` 的 `DPI` 事件，不要自己监听显示器。

## 5. 属性写法（与库内控件一致）

```csharp
string? text;
/// <summary>文本</summary>
[Description("文本"), Category(nameof(CategoryAttribute.Appearance)), DefaultValue(null)]
public string? Text
{
    get => text;
    set
    {
        if (text == value) return;
        text = value;
        Invalidate();
        OnPropertyChanged(nameof(Text));
    }
}
```

每个公开属性都要有 `[Description]` / `[Category]` / `[DefaultValue]`，setter 内先判等 → 赋值 → `Invalidate()` → `OnPropertyChanged()`。类上用 `[Description("Xxx 名称")]`（脚本据此生成 `references/api/Xxx.md`），需要出现在工具箱时加 `[ToolboxItem(true)]`。

## 6. 鼠标、滚动条、触屏、悬停

列表类控件的鼠标事件**先交给滚动条与触屏判定，再处理业务**，用 `&&` 串联，任一为 `false` 表示"已被滚动消费，业务别响应"：

```csharp
protected override void OnMouseDown(MouseEventArgs e)
{
    base.OnMouseDown(e);
    if (ScrollBar.MouseDownY(e.X, e.Y) && ScrollBar.MouseDownX(e.X, e.Y))
    {
        OnTouchDown(e.X, e.Y);
        // 业务：命中条目
    }
}
protected override void OnMouseMove(MouseEventArgs e)
{
    base.OnMouseMove(e);
    if (ScrollBar.MouseMoveY(e.X, e.Y) && ScrollBar.MouseMoveX(e.X, e.Y)
        && OnTouchMove(e.X, e.Y))
    {
        // 业务：悬停高亮、拖拽
    }
}
protected override void OnMouseUp(MouseEventArgs e)
{
    base.OnMouseUp(e);
    if (ScrollBar.MouseUpY() && ScrollBar.MouseUpX() && OnTouchUp())
    {
        // 业务：触发 Click
    }
}
// 位移滚动：把位移交给滚动条，返回 true 表示已消费
protected override bool OnTouchScrollY(int x, int y, int value) => ScrollBar.MouseWheelYCore(value);
protected override bool OnTouchScrollX(int x, int y, int value) => ScrollBar.MouseWheelXCore(value);
```

| 调用 | 返回 `true` | 返回 `false` |
|:---|:---|:---|
| `ScrollBar.MouseDownX/Y(x,y)` | 不在滚动条上 → 业务继续 | 按在滚动条上，已开始拖动 → 业务跳过 |
| `ScrollBar.MouseMoveX/Y(x,y)` | 不在滚动条上、未拖动 → 业务继续 | 在滚动条上或正在拖动（`ValueX/Y` 已更新）→ 业务跳过 |
| `ScrollBar.MouseUpX/Y()` | 本次没拖动滑块 → 业务继续 | 刚拖完，抬起已被消费 → 跳过，避免误触发 Click |
| `OnTouchMove(x,y)` | 未判定为滚动 → 业务继续 | 已作为滚动（含惯性）消费 → 跳过 |
| `OnTouchUp()` | 不是滚动手势，可当点击 → 业务继续 | 是滚动手势 → 不要触发点击 |
| `OnTouchScrollX/Y(x,y,v)` | 已消费该位移 | 不支持该方向或到边界，交还鼠标处理 |

- 移动超过 `Config.TouchThreshold * Dpi` 才判定为滚动；`Config.TouchEnabled = false` 可临时关闭。参考 `Controls/Tree.cs`。
- 禁止系统滚动条，一律用 `AntdUI.ScrollBar`，并开放 `ShowScrollBar` / `ScrollBarSize`；在 `OnSizeChanged` / `OnResize` 更新 `ScrollBar.Size`，数据或行高变化时更新 `ScrollBar.SetValue`。

**悬停**：

```csharp
protected override bool CanMouseMove { get; set; } = true;   // 默认 false，需要悬停反馈才开
protected override bool OnMouseHover(int x, int y)
{
    var item = HitTest(x, y);
    if (item == hovering) return false;
    hovering = item;
    if (item == null) { CloseTip(); return false; }
    OpenTip(item.Tip);
    return true;   // true：命中需要悬停反馈的元素；false：基类关闭悬停会话
}
```

基类会把高频 `MouseMove` 合并，停顿 `Config.MouseHoverDelay` 毫秒后回调一次；**不要**在 `OnMouseMove` 里自行判断悬停并 `Invalidate()`，会闪烁。

## 7. 全局事件、动画、分层窗口

**IEventListener / EventHub**

```csharp
public class MyControl : IControl, IEventListener
{
    protected override void OnHandleCreated(EventArgs e) { base.OnHandleCreated(e); this.AddListener(); }
    public void HandleEvent(EventType id, object? tag)
    {
        if (id == EventType.LANG) ChangeLanguage();
        if (id == EventType.DPI) Invalidate();
        if (id == EventType.THEME) Invalidate();
    }
}
```

监听以弱引用保存，控件 `Disposed` 时自动清理，无需手动反注册。

| `EventType` | `tag` | 触发时机 |
|:---|:---|:---|
| `DPI` | `float`（1f = 100%） | 系统 DPI 变化或 `Config.SetDpi` |
| `THEME` | `TMode` 或 `null` | `null` 表示由 `Style.LoadCustom` / `Style.Clear` 触发 |
| `LANG` | `CultureInfo` | 切换语言 |
| `THEME_PRIMARY` | — | 主色变化 |
| `WINDOW_STATE` | — | 最大化 / 最小化 / 还原 |
| `WINDOW_ACTIVATE` | `object[] { 窗口, 是否激活 }` | 窗口激活状态变化 |
| `DIV` | 自定义 | 扩展用途 |

**AnimationTask**

```csharp
AnimationTask? task;
void StartScroll()
{
    task?.Dispose();                       // 先打断上一个
    task = new AnimationTask(new AnimationLinearConfig(this, v =>
    {
        ScrollBar.ValueY = v;
        return true;                       // 返回 false 提前结束
    }, 16, target, step).SetEnd(() => task = null).SetPriority());
}
```

| 配置类 | 构造参数 | 用途 |
|:---|:---|:---|
| `AnimationLinearConfig` | `(Control, Func<int,bool>, interval, max, add)` | 整数线性（滚动、位移） |
| `AnimationLinearFConfig` | `(Control, Func<float,bool>, interval, max, add)` | 浮点线性（透明度、缩放） |
| `AnimationLoopConfig` | `(Control, Func<bool>, interval)` | 循环动画，返回 `false` 结束 |
| `AnimationFixedConfig` | `(Action<float>, interval, totalFrames, sw, AnimationType)` | 固定帧插值 |
| `AnimationFixed2Config` | `(Action<int,float>, interval, totalFrames, value, sw, type)` | 固定帧 + 保留旧值，可从断点继续 |

链式：`SetEnd(...)`、`SetSleep(...)`、`SetPriority()`（低优先级不阻塞 UI）。控件销毁时必须 `Dispose`，否则任务继续持有控件。

**ILayeredForm 体系**（下拉、菜单、浮层）

| 需求 | 选择 |
|:---|:---|
| 只需淡入淡出 | `ILayeredFormOpacity` |
| 下拉 / 弹出（位移 + 缩放 + 淡入淡出） | `ILayeredFormOpacityDown` |
| 下拉 + 阴影 | `ILayeredShadowForm` |
| 阴影 + 仅淡入淡出 | `ILayeredShadowFormOpacity` |
| 多级子菜单 | 额外实现 `SubLayeredForm` |

必做：① 构造函数里用 `SetRect` / `SetSize` / `SetLocation` 写入 `TargetRect`（屏幕坐标）与 `TargetRectXY`（本地绘制区）；② 实现 `PrintBit()` 返回整窗位图（`g.HighLay(Dpi)`，以 `TargetRectXY` 为绘制区域）；③ 显示 / 刷新调 `Print()`，仅移动窗口或用缓存帧做动画调 `PrintCache()`（复用 DIB，CPU 明显更低）；④ 关闭统一走 `IClose()`，额外清理重写 `IClosing()`。
`CloseMode`：`None` / `Click` / `Leave` / `NoControl`；`UFocus` 默认 `true`（不抢焦点）。
多级子菜单：主窗口实现 `SubForm()` 返回子窗口，并开启 `EnableSafetyTriangleZone = true` + `OnSafetyTriangleZone` 返回子窗口 `TargetRect`，避免鼠标斜向移动到子菜单时被 `CloseMode.Leave` 误关。阴影类会把 `shadow2` 计入窗口尺寸，鼠标回调 `x/y` 已减掉阴影偏移。

## 8. Helper 速查

| 场景 | 用法 |
|:---|:---|
| 剪贴板（自动 `Invoke` 到 UI 线程） | `this.ClipboardGetText()` / `this.ClipboardSetText(text)` |
| 列表搜索（拼音、多关键字） | `Helper.SearchContains(search, text, py, out bool select)` 返回权重，0 不匹配；`SearchWeightSort()` 排序 |
| 只画可见行 | `if (e.Rect.IsItemVisible(ScrollBar.ValueY, itemRect))`，展开项用 `IsItemVisibleExpand` |
| 渐变色字符串 | `"#1890ff,#52c41a"` / `"0:#1890ff,1:#52c41a"` → `code.BrushEx(rect, defColor)` |
| 圆角路径 | `rect.RoundPath(radius)`（支持四角独立、`TShape.Round`、`TAlignRound`） |
| 离屏阴影 | `path.PaintShadow(w, h, color, range)` |
| 徽标 | 实现 `BadgeConfig` 的控件在 `OnPaint` 自动绘制；自定义用 `this.PaintBadge(e.Canvas)` |
| 毛玻璃 | `Helper.Blur(bitmap, range)` |
| GIF | `Helper.IsGIF` / `GIFDelays` / `GIFPlay(img, isRun, action)`，不要直接赋值 `Image` |
| 遮罩 | `this.FormMask(form)` / `owner.ShowDialogMask(form, out var mask)` |
| DPI 工具 | `Helper.GetScreenDpi(this)`、`Helper.DpiAuto(dpi, control)` |

## 9. 窗口开发要点（BaseForm / Window）

- 构造时已开双缓冲与自绘，不需要 `SetStyle`；`AutoHandDpi` 默认 `true`；自定义布局放 `OnCreated()`。
- 主题联动：重写 `OnThemeChanged` 或监听 `IEventListener` 的 `THEME`；`Theme()` / `ThemeClear()` / `DisableTheme`。
- 拖动 / 缩放：`DraggableMouseDown()`、`ResizableMouseMove()`、`ResizableMouseDown()`、`HitTest(Point)`（`EnableHitTest = false` 可关）。
- `Window` 通过 `IMessageFilter` 处理全局鼠标消息，`Dispose` 时自动移除。
- **窗口 `Close` 不会释放你创建的 GDI 资源**：复用窗口（Show/Hide）时画刷、字体、缓存位图必须在 `Dispose(bool)` 释放。

## 10. 完整模板：带圆角、悬停、动画与全局事件的徽标控件

```csharp
using System;
using System.ComponentModel;
using System.Drawing;
using System.Drawing.Drawing2D;

namespace AntdUI
{
    /// <summary>Chip 标签 chip</summary>
    [Description("Chip 标签"), ToolboxItem(true), DefaultProperty("Text")]
    public class Chip : IControl, IEventListener
    {
        public Chip() : base(ControlType.Default) { }

        string? text;
        /// <summary>文本</summary>
        [Description("文本"), Category(nameof(CategoryAttribute.Appearance)), DefaultValue(null)]
        public string? Text { get => text; set { if (text == value) return; text = value; Invalidate(); OnPropertyChanged(nameof(Text)); } }

        int radius = 6;
        /// <summary>圆角</summary>
        [Description("圆角"), Category(nameof(CategoryAttribute.Appearance)), DefaultValue(6)]
        public int Radius { get => radius; set { if (radius == value) return; radius = value; Invalidate(); } }

        Color? fore;
        /// <summary>自定义文字颜色（为空时取色卡）</summary>
        [Description("自定义文字颜色"), Category(nameof(CategoryAttribute.Appearance)), DefaultValue(null)]
        public Color? Fore { get => fore; set { if (fore == value) return; fore = value; Invalidate(); } }

        /// <summary>可见区域（圆角），让遮罩/裁剪贴合控件形状</summary>
        public override GraphicsPath RenderRegion => ClientRectangle.RoundPath(Radius * Dpi);

        protected override void OnHandleCreated(EventArgs e) { base.OnHandleCreated(e); this.AddListener(); }

        public void HandleEvent(EventType id, object? tag)
        {
            if (id == EventType.THEME || id == EventType.DPI || id == EventType.LANG) Invalidate();
        }

        protected override bool CanMouseMove { get; set; } = true;
        protected override bool OnMouseHover(int x, int y) { Invalidate(); return true; }

        protected override void OnDrawBg(DrawEventArgs e)
        {
            base.OnDrawBg(e);
            using (var path = RenderRegion)
                e.Canvas.Fill(Colour.FillSecondary.Get(ColorScheme, nameof(Chip), Name), path);
        }

        protected override void OnDraw(DrawEventArgs e)
        {
            base.OnDraw(e);
            if (string.IsNullOrEmpty(text)) return;
            var color = fore ?? Colour.Text.Get(ColorScheme, nameof(Chip), Name);
            var rect = ClientRectangle.PaddingRect(Padding);
            e.Canvas.DrawText(text, Font, color, rect, FormatFlags.HorizontalCenter | FormatFlags.VerticalCenter);
        }
    }
}
```

## 11. 提交前

1. `dotnet build src/AntdUI/AntdUI.csproj` 覆盖全部 `TargetFrameworks`，无新增警告。
2. 在 `example/Demo/` 添加测试页，分别在浅色 / 深色、100% / 150% DPI 下检查。
3. 检查 GDI 对象是否随反复创建/销毁控件持续增长（资源泄漏）。
4. PR 流程、Fork 同步、提交错分支等异常处理见 `official/CONTRIBUTING.zh.md` 第 3~5 章。
