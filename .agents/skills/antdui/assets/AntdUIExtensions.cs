// AntdUI 迁移辅助类
// 用法：把本文件加入目标项目（改命名空间），在 Program.cs 里调用
// AntdUIExtensions.InitializeAntdUI(); 其余方法按需在窗体里调用。
// 所有 API 均已对照 AntdUI 2.4.x 源码验证。

using System;
using System.Drawing;
using System.Windows.Forms;
using Microsoft.Win32;

namespace AntdUI.Migration
{
    /// <summary>
    /// AntdUI 迁移期常用的全局配置、主题、字体与弹窗封装。
    /// </summary>
    public static class AntdUIExtensions
    {
        /// <summary>当前是否为浅色模式（与 AntdUI.Config.IsDark 保持同步）。</summary>
        public static bool IsLight { get; private set; } = true;

        /// <summary>默认 UI 字体候选，按优先级从前往后尝试。</summary>
        public static string[] DefaultFontFamilies { get; set; } =
            new[] { "Microsoft YaHei UI", "Microsoft YaHei", "Segoe UI", "SimSun" };

        #region 全局初始化

        /// <summary>
        /// 全局初始化：文本渲染质量、弹窗所在窗口、明暗配色、品牌色、系统主题跟随。
        /// 在 Program.cs 的 Application.Run 之前调用。
        /// </summary>
        /// <param name="primary">品牌主色，null 用 Ant Design 默认蓝。</param>
        /// <param name="followSystemTheme">是否跟随 Windows 的应用明暗设置。</param>
        public static void InitializeAntdUI(Color? primary = null, bool followSystemTheme = true)
        {
            AntdUI.Config.TextRenderingHighQuality = true;
            AntdUI.Config.TextRenderingHint = System.Drawing.Text.TextRenderingHint.AntiAliasGridFit;
            AntdUI.Config.SetCorrectionTextRendering("Microsoft YaHei UI", "宋体");

            // 轻提示/通知默认弹出在窗口内，避免跨窗口错位
            AntdUI.Config.ShowInWindow = true;

            // 明暗配色（继承 AntdUI 窗口基类的窗体会自动跟随）
            AntdUI.Config.Theme()
                .Light("#ffffff", "#000000")
                .Dark("#141414", "#ffffff")
                .Header("#f5f5f5", "#1f1f1f");

            AntdUI.Style.SetPrimary(primary ?? Color.FromArgb(22, 119, 255));

            if (followSystemTheme) ApplySystemTheme();
            IsLight = AntdUI.Config.IsLight;
        }

        /// <summary>
        /// 读取 Windows 应用明暗设置并应用到 AntdUI。
        /// 注意：AntdUI.Config.Mode 只有 Light/Dark 两个值，没有 Auto，所以"跟随系统"必须自己读注册表。
        /// </summary>
        public static void ApplySystemTheme()
        {
            IsLight = IsSystemLightMode();
            AntdUI.Config.IsDark = !IsLight;
        }

        /// <summary>读取 HKCU 的应用明暗主题；读不到时按浅色处理。</summary>
        public static bool IsSystemLightMode()
        {
            try
            {
                using (RegistryKey key = Registry.CurrentUser.OpenSubKey(
                    @"Software\Microsoft\Windows\CurrentVersion\Themes\Personalize"))
                {
                    if (key?.GetValue("AppsUseLightTheme") is int value) return value == 1;
                }
            }
            catch
            {
                // 权限或平台限制：退回浅色
            }
            return true;
        }

        /// <summary>切换明暗模式。</summary>
        public static void SetDark(bool dark)
        {
            IsLight = !dark;
            AntdUI.Config.IsDark = dark;
        }

        #endregion

        #region 字体

        /// <summary>
        /// 按 <see cref="DefaultFontFamilies"/> 的顺序返回第一个可用的字体，都不可用时退回系统默认字体。
        /// 迁移时用于把原有界面字体统一成中文字体，避免 fallback 到宋体/点阵字体。
        /// </summary>
        public static Font GetDefaultUIFont(float size, FontStyle style = FontStyle.Regular,
            string[] fontFamilies = null)
        {
            foreach (string name in fontFamilies ?? DefaultFontFamilies)
            {
                try
                {
                    var font = new Font(name, size, style);
                    if (string.Equals(font.Name, name, StringComparison.OrdinalIgnoreCase)) return font;
                    font.Dispose();
                }
                catch
                {
                    // 字体不存在，继续试下一个
                }
            }
            return new Font(Control.DefaultFont.FontFamily, size, style);
        }

        #endregion

        #region 主题切换按钮

        /// <summary>
        /// 把按钮变成主题切换按钮：点击在 Sun/Moon 图标间切换，并同步 AntdUI.Config.IsDark。
        /// </summary>
        /// <param name="onThemeChanged">切换后回调，用于刷新不自动跟随主题的自定义配色。</param>
        public static void MakeThemeToggle(this AntdUI.Button button, Action onThemeChanged = null)
        {
            if (button == null) return;

            button.AutoToggle = true;
            button.Toggle = AntdUI.Config.IsDark;
            button.IconSvg = "SunOutlined";
            button.ToggleIconSvg = "MoonOutlined";

            button.Click += (sender, e) =>
            {
                SetDark(button.Toggle);
                onThemeChanged?.Invoke();
            };
        }

        #endregion

        #region 表格主题

        /// <summary>表格行配色配置，未指定的项使用内置默认值。</summary>
        public class TableThemeOptions
        {
            public Color LightSelectedBack { get; set; } = ColorTranslator.FromHtml("#CCE5FF");
            public Color DarkSelectedBack { get; set; } = ColorTranslator.FromHtml("#3182CE");
            public Color? LightSelectedFore { get; set; } = null;
            public Color? DarkSelectedFore { get; set; } = Color.White;

            public Color LightRow1 { get; set; } = ColorTranslator.FromHtml("#FFFFFF");
            public Color LightRow2 { get; set; } = ColorTranslator.FromHtml("#F7F8FA");
            public Color DarkRow1 { get; set; } = ColorTranslator.FromHtml("#1E1E1E");
            public Color DarkRow2 { get; set; } = ColorTranslator.FromHtml("#242424");
        }

        /// <summary>
        /// 让表格的选中行/交替行配色跟随明暗主题。
        /// 交替行在每次绘制时实时读取当前主题，切换后自动生效；
        /// 选中行配色（RowSelectedBg/Fore）是普通属性，**切换主题后要再调用一次 ApplySelectedRowStyle(table)**，
        /// 通常把它传进 MakeThemeToggle 的 onThemeChanged 回调。
        /// </summary>
        public static void ApplyTableTheme(this AntdUI.Table table, TableThemeOptions options = null)
        {
            if (table == null) return;
            var o = options ?? new TableThemeOptions();

            ApplySelectedRowStyle(table, o);
            table.SetRowStyle += (sender, e) =>
            {
                bool dark = AntdUI.Config.IsDark;
                Color back = dark
                    ? (e.Index % 2 == 0 ? o.DarkRow1 : o.DarkRow2)
                    : (e.Index % 2 == 0 ? o.LightRow1 : o.LightRow2);
                return new AntdUI.Table.CellStyleInfo { BackColor = back };
            };
        }

        /// <summary>只应用选中行配色（不设置交替行）。主题切换后需要重新调用。</summary>
        public static void ApplySelectedRowStyle(this AntdUI.Table table, TableThemeOptions options = null)
        {
            if (table == null) return;
            var o = options ?? new TableThemeOptions();
            bool dark = AntdUI.Config.IsDark;

            // 深色模式下 AntdUI 默认的浅色高亮配浅色文字会看不清，所以单独指定
            table.RowSelectedBg = dark ? o.DarkSelectedBack : o.LightSelectedBack;
            table.RowSelectedFore = dark ? o.DarkSelectedFore : o.LightSelectedFore;
        }

        #endregion

        #region 弹窗（替代 MessageBox.Show）

        /// <summary>单按钮提示：只有"确定"，对应 MessageBox.Show 的默认行为。</summary>
        public static void ShowInfo(this Form owner, string title, string content)
            => OpenSingleButton(owner, title, content, AntdUI.TType.Info);

        /// <summary>单按钮成功提示。</summary>
        public static void ShowSuccess(this Form owner, string title, string content)
            => OpenSingleButton(owner, title, content, AntdUI.TType.Success);

        /// <summary>单按钮警告提示。</summary>
        public static void ShowWarning(this Form owner, string title, string content)
            => OpenSingleButton(owner, title, content, AntdUI.TType.Warn);

        /// <summary>单按钮错误提示。</summary>
        public static void ShowError(this Form owner, string title, string content)
            => OpenSingleButton(owner, title, content, AntdUI.TType.Error);

        static void OpenSingleButton(Form owner, string title, string content, AntdUI.TType icon)
        {
            AntdUI.Modal.open(new AntdUI.Modal.Config(owner, title, content)
            {
                Icon = icon,
                // CancelText 为 null 时 Modal 不创建取消按钮，行为等同 MessageBox.Show 的"仅确定"
                CancelText = null,
                Font = GetDefaultUIFont(9F),
            });
        }

        /// <summary>确认框，返回值与 MessageBox.Show 一致（OK / Cancel）。</summary>
        public static DialogResult ShowConfirm(this Form owner, string title, string content,
            string okText = "确定", string cancelText = "取消", Action onOk = null)
        {
            return AntdUI.Modal.open(new AntdUI.Modal.Config(owner, title, content)
            {
                Icon = AntdUI.TType.Info,
                OkText = okText,
                CancelText = cancelText,
                Font = GetDefaultUIFont(9F),
                OnOk = config =>
                {
                    onOk?.Invoke();
                    return true;      // 返回 false 可阻止关闭
                },
            });
        }

        /// <summary>把任意控件塞进模态框，用于替代"动态拼一个 Form 当对话框"的老写法。</summary>
        public static DialogResult ShowModal(this Form owner, string title, Control content,
            string okText = "确定", string cancelText = "取消",
            AntdUI.TType icon = AntdUI.TType.None,
            Func<AntdUI.Modal.Config, bool> onOk = null)
        {
            var config = new AntdUI.Modal.Config(owner, title, content)
            {
                Icon = icon,
                OkText = okText,
                CancelText = cancelText,
                ContentPadding = new Size(0, 0),
                Font = GetDefaultUIFont(9F),
            };
            if (onOk != null) config.OnOk = onOk;
            return AntdUI.Modal.open(config);
        }

        #endregion
    }

    /// <summary>
    /// UI 线程上的同步桥：把异步取数安全地变成同步调用。
    ///
    /// 迁移期最常见的死锁来源是对话框构造函数里写 api.GetTreeAsync().GetAwaiter().GetResult()：
    /// await 的续体默认要排回 UI 线程，而 UI 线程正卡在等结果，两边互等 —— 表现是
    /// "点了新增/编辑，窗口永远不出来"，整个程序失去响应。
    ///
    /// 包一层 Task.Run 后，异步链落在没有同步上下文的线程池线程上，就不会再排回 UI 线程。
    /// 更好的做法是把取数挪进 Load/Shown 用 await；实在改不动结构时用这个。
    /// </summary>
    public static class Sync
    {
        public static T Run<T>(Func<System.Threading.Tasks.Task<T>> work)
        {
            return System.Threading.Tasks.Task.Run(work).GetAwaiter().GetResult();
        }

        public static void Run(Func<System.Threading.Tasks.Task> work)
        {
            System.Threading.Tasks.Task.Run(work).GetAwaiter().GetResult();
        }
    }
}
