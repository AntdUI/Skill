# AntdUI Skill

面向 AI 编程助手（Claude Code、Codex、Antigravity、Cursor、WorkBuddy 等）的 **[AntdUI](https://github.com/AntdUI/AntdUI)** 专家技能（Agent Skill）。

> **AntdUI** 是基于 Ant Design 5.0 设计语言的 WinForms 界面库：纯 GDI 矢量绘制、无图片资源、深浅主题、高 DPI 自适应、原生 AOT，支持 `.NET Framework 4.0 / 4.6 / 4.8` 与 `.NET 6 ~ 11`。

让 AI 写 WinForms 界面时，它默认会拼出原生 `System.Windows.Forms` 控件，或者编造不存在的 AntdUI 属性。安装本 Skill 后，AI 会按 **AntdUI 官方仓库源码与文档** 写代码：控件名、属性、事件签名、默认值都来自当前版本的真实 API。

---

## 📖 目录

- [🎯 这个 Skill 能做什么](#-这个-skill-能做什么)
- [🧠 它凭什么准确](#-它凭什么准确)
- [🚀 安装](#-安装)
- [💡 提问示例](#-提问示例)
- [📂 仓库结构](#-仓库结构)
- [🔧 维护与更新](#-维护与更新)
- [📚 文档导航](#-文档导航)
- [📄 许可证](#-许可证)

---

## 🎯 这个 Skill 能做什么

| 场景 | AI 会做什么 |
|:---|:---|
| **新建 AntdUI 应用** | 窗口继承 `Window` / `BorderlessForm`，`PageHeader` 做标题栏，`*.cs` + `*.Designer.cs` + `*.resx` 三文件结构（兼容 Visual Studio 设计器），`Program.cs` 里的 DPI、字体、主题初始化一次写对 |
| **界面与布局** | `GridPanel`（`Span` 栅格）、`FlowPanel`、`StackPanel`、`VirtualPanel`、`DockPanel`、`Splitter` 按场景选型；窗口缩放与高分屏自适应，不写死坐标 |
| **主题与深色模式** | 注册配色 → 定模式 → 设品牌色的完整切换流程，避免"深色模式黑白重叠 / 浅底浅字"；.NET 10 跟随系统深浅色 |
| **数据与图表** | `Table`（含 `VirtualMode`、固定列、`AntItem[]` 零反射 AOT 绑定）、`EditableTable`、`Tree`、`Chart` / `AxisChart`、`Markdown`、`ChatList` |
| **迁移原生 WinForms** | 只读侦察扫描 → 基类 → 标题栏 → 容器 → 控件 → 数据 → 弹窗分批替换，附带控件映射表、API 速查、坑点清单与验证方法 |
| **为 AntdUI 库开发控件** | 继承 `IControl`、`OnDraw` / `OnDrawBg` 中用 `Canvas` 绘制、色卡取色、DPI 缩放、滚动条与触屏事件链、分层窗口（`ILayeredForm`）、全局事件、动画、多目标框架编译与贡献规范 |
| **排错** | 设计器打不开、`InitializeComponent` 里的非法代码、字体模糊、DPI 错位、`Table` 不刷新、`Modal` 回调异常被吞等，按症状表定位 |

---

## 🧠 它凭什么准确

Skill 里的参考材料分三层，冲突时按上面的优先：

1. **API 索引（脚本从源码生成）**：`references/control-index.md` 和 `references/api/` 覆盖当前版本全部公共类（控件、配置对象、事件参数等）的属性说明、类型、默认值，并标记 `[Obsolete]` 成员。
2. **官方文档副本**：`references/official/` 是 AntdUI 仓库 `doc/wiki/zh`（`Config`、`Theme`、`DPI`、`Install`、`SVG`、`AOT`、每个控件的文档）与贡献规范的完整拷贝。
3. **手写指南**：快速开始、铁律、重要提示、控件开发模板、设计器契约、检查清单、场景模板、迁移指南。

这两类生成内容由 `scripts/Update-Skill.ps1` 从仓库内的 AntdUI 子模块产出，所以 **Skill 的版本基线永远等于它生成时的 AntdUI 提交**（见 `references/control-index.md` 头部）。

---

## 🚀 安装

先把仓库克隆到本地（普通克隆即可，**不需要** `--recurse-submodules`；子模块只供维护者更新内容时使用）：

```powershell
git clone https://github.com/AntdUI/Skill.git
cd Skill
```

### 方式一：放进项目（推荐，团队共享）

把仓库里的 `.agents` 文件夹复制到你的解决方案根目录（与 `.git` 同级），提交后团队成员自动生效。支持读取 `.agents/skills/` 的工具（Codex、Antigravity、Cursor 等）打开该目录时会自动激活技能。

```powershell
Copy-Item -Recurse -Force .agents  "D:\你的项目\.agents"
```

### 方式二：安装到全局（所有项目通用）

```powershell
./install.ps1 -Agent workbuddy     # 按工具名安装到对应的全局技能目录
./install.ps1 -Agent claude
./install.ps1 -Target "D:\任意\skills"   # 或指定任意目录
```

`-Agent` 可选值与目标目录（各工具可能调整目录，以其官方文档为准；也可用 `-Target` 兜底）：

| `-Agent` | 目标目录 | 工具 |
|:---|:---|:---|
| `agents` | `~/.agents/skills/antdui` | 采用跨工具 `.agents` 约定的工具（默认值） |
| `claude` | `~/.claude/skills/antdui` | Claude Code |
| `codex` | `~/.codex/skills/antdui` | OpenAI Codex |
| `cursor` | `~/.cursor/skills/antdui` | Cursor |
| `workbuddy` | `~/.workbuddy/skills/antdui` | WorkBuddy |
| `antigravity` | `~/.gemini/config/skills/antdui` | Google Antigravity |

也可以用通用的 [skills](https://github.com/vercel-labs/agent-skills) 命令行安装，按提示选择你的工具：

```bash
npx skills add https://github.com/AntdUI/Skill
```

### 方式三：手动复制

任何支持 Agent Skills 约定（`SKILL.md`）的工具，只要把 `.agents/skills/antdui` 整个文件夹放进它的技能目录即可。注意必须连同 `references/` 一起复制，Skill 的准确性依赖这些参考文件。

---

## 💡 提问示例

安装后直接用自然语言提需求：

- *"用 AntdUI 写一个登录窗口：继承 `Window`，账号密码输入框带前缀图标，记住密码开关，圆角主色登录按钮，空值校验用 `Modal` 提示。"*
- *"做一个后台管理界面：顶部 `PageHeader`，左侧 `Menu` 在宽度小于 768 时自动折叠，中间 `GridPanel` 统计卡片自适应，下方 `Table` 铺满并支持虚拟滚动。"*
- *"把这个 `System.Windows.Forms` 项目迁移到 AntdUI，先扫描列出所有原生控件和风险点，再一个窗体一个窗体地改。"*
- *"给 AntdUI 新增一个 `IControl` 控件，支持深浅主题、DPI、悬停和点击动画，并补充 Demo 示例。"*
- *"为什么切到深色模式后表格选中行是浅底浅字？.NET 10 下怎么跟随系统深浅色？"*

---

## 📂 仓库结构

```text
Skill/
├── README.md                          # 本文档
├── NOTICE.md                          # 第三方内容署名
├── install.ps1                        # 全局安装脚本
├── AntdUI/                            # AntdUI 官方仓库（git submodule，仅维护者使用）
└── .agents/
    └── skills/
        └── antdui/
            ├── SKILL.md               # 技能入口：任务路由、铁律、快速开始、重要提示
            ├── references/
            │   ├── control-index.md   # [生成] 全部公共类索引
            │   ├── api/               # [生成] 每个类一份属性表
            │   ├── official/          # [生成] 官方 wiki 与贡献规范副本
            │   ├── control-development.md   # 开发库内控件（IControl + Canvas）
            │   ├── designer-contract.md     # *.Designer.cs 序列化契约
            │   ├── checklist.md             # 交付前检查清单
            │   ├── controls-quickstart.md   # 高频控件写法
            │   ├── controls.md / patterns.md / adaptation.md / design.md / code-style.md
            │   ├── winforms-fundamentals.md
            │   └── migration/         # WinForms → AntdUI 迁移指南
            ├── assets/AntdUIExtensions.cs   # 可直接复制进项目的初始化与主题切换代码
            └── scripts/
                ├── Update-Skill.ps1         # [维护] 从子模块重新生成官方文档副本与 API 索引
                ├── Build-ControlIndex.ps1   # [维护] 仅生成 API 索引
                ├── Scan-WinFormsToAntdUI.ps1    # 迁移前只读扫描原生控件
                └── Capture-AntdUIWindow.ps1     # 启动并截图窗口，用于视觉验证
```

---

## 🔧 维护与更新

生成内容（`references/official/`、`references/api/`、`references/control-index.md`）来自仓库根目录的 `AntdUI` 子模块：

```powershell
git submodule update --init                                  # 首次：检出 AntdUI 源码（体积较大，只有维护者需要）
./.agents/skills/antdui/scripts/Update-Skill.ps1 -Pull       # 子模块前进到 AntdUI main 最新提交，并重新生成
git add -A                                                   # 生成文件 + 子模块指针一起提交
```

| 命令 | 作用 |
|:---|:---|
| `Update-Skill.ps1` | 用当前子模块提交重新生成（离线，结果可重复：同一提交生成的内容完全一致） |
| `Update-Skill.ps1 -Pull` | 先把子模块更新到 `main` 最新提交，再重新生成 |
| `Update-Skill.ps1 -Pull -Check` | 只报告会有哪些变化，不写入 |
| `Update-Skill.ps1 -AntdUIDir <路径>` | 改用本机已有的 AntdUI 源码目录，不用子模块 |
| `Build-ControlIndex.ps1` | 只重新生成 API 索引 |

新建仓库时的子模块挂载命令：`git submodule add -b main https://github.com/AntdUI/AntdUI.git AntdUI`。

手写指南（`SKILL.md` 与 `references/` 下不带 `[生成]` 标记的文件）不随脚本变化，直接编辑即可。

---

## 📚 文档导航

- [技能入口 SKILL.md](.agents/skills/antdui/SKILL.md)
- [API 索引 control-index.md](.agents/skills/antdui/references/control-index.md)
- [开发库内控件 control-development.md](.agents/skills/antdui/references/control-development.md)
- [场景模板 patterns.md](.agents/skills/antdui/references/patterns.md)
- [迁移指南 migration/README.md](.agents/skills/antdui/references/migration/README.md)
- [AntdUI 官方源码仓库](https://github.com/AntdUI/AntdUI) · [Gitee](https://gitee.com/AntdUI/AntdUI) · [NuGet 包 AntdUI](https://www.nuget.org/packages/AntdUI)

---

## 📄 许可证

本仓库以 [MIT](LICENSE) 发布。其中合并自社区的指南保留原许可证与署名，详见 [NOTICE.md](NOTICE.md)；AntdUI 本身以 Apache-2.0 发布。
