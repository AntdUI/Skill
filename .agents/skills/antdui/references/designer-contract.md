# WinForms 设计器契约（`*.Designer.cs` / `InitializeComponent`）

> 改编自 [dotnet/skills · winforms-expert](https://github.com/dotnet/skills/blob/main/plugins/dotnet-winforms/skills/winforms-expert/SKILL.md)（MIT），原文见 `upstream/winforms-expert.SKILL.md`。
> 核心思想：把 `InitializeComponent` 和 `*.Designer.*` 当作**序列化格式**而不是普通代码；行为放在主 partial 类；构建成功不代表设计器能打开。

## 1. 两种代码上下文

| 上下文 | 文件 | 规则 |
|:---|:---|:---|
| 设计器序列化 | `*.Designer.cs`、`InitializeComponent` | 只写设计器能解析并重新生成的简单、确定性语句 |
| 应用行为 | 主 partial 类、服务、ViewModel | 可用项目 TFM / 语言版本支持的任何语法 |

`InitializeComponent` 内允许：控件/组件构造、属性赋值、加入集合、`SuspendLayout`/`ResumeLayout`、资源应用、命名事件处理函数绑定。
禁止：流程控制（`if`/循环/`switch`/`try`/`lock`/`await`）、局部函数、lambda / 匿名委托、表达式体逻辑、`?.` / `??`、业务逻辑、数据加载、除 `InitializeComponent` 与 `Dispose` 外的方法。
用局部变量把控件加进 `Controls`/`Items`/`Columns` 也是禁止的——必须是类级字段。

安全顺序：实例化控件 → 需要时创建 `IContainer components` → `BeginInit`/`SuspendLayout` → 赋子控件属性 → 加入集合并绑定命名处理函数 → 配置容器自身 → `EndInit`/`ResumeLayout`/`PerformLayout` → 声明字段。
保持 `BeginInit`/`EndInit`、`SuspendLayout`/`ResumeLayout` 成对；保留设计器已有的命名空间、限定、顺序与可空风格，不要"现代化"生成代码；保留无参构造路径（设计器要实例化 Form/UserControl）。

## 2. 症状 → 修复

| 症状 | 做 | 不做 | 验证 |
|:---|:---|:---|:---|
| 能编译但设计器无法实例化 Form/UserControl | 保留运行时构造，增加设计器可用的无参路径，依赖推迟到运行时（`DesignMode` 判空） | 在设计器路径里构造服务、打开文件、查数据 | 运行时组合根仍注入真实依赖；设计路径能走到 `InitializeComponent` |
| 设计器保存/重开后控件消失或重复 | 恢复生成字段/集合形状，平衡 `BeginInit/EndInit`、`SuspendLayout/ResumeLayout` | 在 `OnLoad` 里补控件，或把控件放进局部变量 | 保存→关闭→重开，检查重新生成的 diff |
| `Timer`/`BindingSource`/`ImageList` 比窗体活得久 | 创建 `components` 容器并传给组件构造函数 | 临时单独 `Dispose` 而容器归属不一致 | 关闭窗体后组件被释放且仍受设计器管理 |
| 增删列表项不刷新绑定控件 | 用 `BindingList<T>` 或能触发列表变更通知的适配器 | 把 `ObservableCollection` 当作 WinForms `DataSource` | 绑定后修改列表，观察控件更新 |
| DPI / 字体 / 本地化变化时嵌套内容被裁切 | 从叶子到根逐级检查 `AutoSize`、`AutoSizeMode`、`Dock`、`MinimumSize`、`MaximumSize`、行列样式，移除真正的增长上限 | 以为 `AutoSize = true` 就够了、单纯加大 `Size` | 缩放 + DPI/字体/文本扩展一起测 |
| UI 工作已 post 但完成/错误丢失 | 写成返回 `Task` 的方法供调用方 `await`；`async void` 事件处理函数只 `await RefreshAsync()`；`finally` 恢复控件状态 | 把整个操作放 `async void`、`_ =`、`BeginInvoke`、用全局异常钩子当正常路径 | 成功与失败路径都能被 await 到 |
| 需要本地化文本 | 用现有 `.resx` + `ComponentResourceManager.ApplyResources` 模式 | 回退文案硬编码在 `InitializeComponent` | 构建并切换文化 |
| 审查发现并无设计器缺陷 | 保持源文件字节不变并说明原因 | 清理警告、重排生成代码 | 跑窄检查 + 聚焦构建，确认 diff 为空 |

## 3. 与 AntdUI 结合的注意点

- AntdUI 自绘控件（`IControl`）把 UI 状态放 Designer 没问题，但 **`Table.Columns` 中的委托、`DataSource` 绑定、`ChartDataset`、`Modal`/`Drawer`/`Message` 调用属于运行时行为**，必须放在 `*.cs` 的 `InitializeComponent()` 之后或 `Load` 事件里。
- 窗体类 `public partial class MainForm : AntdUI.Window` 的第一个类定义必须是窗体本身，否则 VS 设计器报错。
- 混用原生与 AntdUI 同名类型时，Designer 文件里统一写 `AntdUI.Xxx`（迁移项目尤其如此）。
- 窗体 `AutoScaleMode`：AntdUI 2.2.10+ 已适配 `Dpi` / `Font`；布局异常时先移除 `.Designer.cs` 中的 `AutoScaleMode`，再试 `Config.DpiMode = DpiMode.Compatible`。

## 4. 按成本递增的验证顺序

1. 重读设计器 diff：每条语句都是序列化安全的，引用的字段/处理函数都存在于正确的 partial 类。
2. 若仓库有针对该任务的校验脚本/测试，先跑它（通用构建不能替代设计器/布局/绑定校验）。
3. 最小 `dotnet build`（老式 csproj 或 .NET Framework 依赖用 VS MSBuild）。
4. 其余相关自动化测试。
5. 尽可能启动 UI：创建、加载、缩放、键盘导航、绑定、异步/错误路径、关闭释放。
6. 有 VS 设计器时：打开每个改动的 Form/UserControl → 做一次无害可逆的属性修改 → 保存 → 关闭 → 重开 → 只回滚那次验证性修改 → 再构建一次。

## 5. 完成标准与验证记录

变更"完成"的条件：构建无新增错误；相关测试通过；UI 实际运行并演练了目标行为；`InitializeComponent` 无运行时逻辑、无未解析字段/处理函数/资源、初始化调用成对；自定义属性在属性网格保存/重开往返中存活；每个改动的 Form/UserControl 在设计器中打开并重载。

环境不具备（无 VS / 无设计器 / 无桌面）时，明确报告 **not run** 及原因，列出实际做过的检查。命令失败时：报告命令与第一条可操作错误，区分"变更导致"与"缺工具/平台不符/文件锁定/网络/仓库既有失败"，不得用成功形态的兜底替代失败的检查。
