# 完整复杂小节迁移：多极理论

入口是 [main.typ](main.typ)，编译结果为 `build/section.pdf`。原 LaTeX 项目没有改动；本次没有替换全文，也没有把扩展注入上游模板的默认入口。

## 范围与原文完整性

完整迁移 `docs/chapters/chapter2.tex:93–148` 的“P、M 极磁化，Q、N 多极理论”小节，包括所有段落、15 行显示公式、4 个脚注、原有公式/组标签、全部引用。正文在样本第 2–3 页。其余页面是目录、前置定义、独立功能验收附录和参考文献，不冒充原论文内容。

- [source-section.tex](source-section.tex) 保留完整源片段。
- [section.typ](section.typ) 是可直接阅读和修改的 Typst 正文；常见场量已经归一为 `field`，导数为 `derivative`，张量为 `tensor`，颜色为语义函数。
- [prepare.py](prepare.py) 是仅适用于这一个小节的严格转换器。未知命令直接失败，不静默丢弃。它只写本目录，不修改 LaTeX。重新运行会覆盖生成的 `section.typ`，手工修改前应明确选择以哪一份为准。
- [provenance.json](provenance.json) 记录源文件哈希、行号、标签、引用和显式修复。
- 原 `OriginDependenceMaterial` 文献键不存在；本次明确修复到原库中 `anelliOriginDependenceMaterial2015`，不是伪造条目。
- 原文强度顺序使用 `≪`，文字写作“电偶、磁四极矩”；这些疑似科学/文字错误均保留，等待作者单独审定。
- 前置方程以等式形式列出，省略原式箭头上的推导引用；符号表摘取二阶、三阶张量定义。它们是支撑材料，不属于所承诺完整迁移的小节。

## 四个仓库带来的设计选择

本次查阅 README、实现代码和相关示例，而不只是根据项目名称推断功能。以下 commit 是本机只读审阅快照；实际采用的依赖另行固定版本。

| 仓库 / 审阅 commit | 启发与取舍 |
| --- | --- |
| [GabrielDTB/basalt-backlinks](https://github.com/GabrielDTB/basalt-backlinks/tree/374dfcbe6c78f67d89e4529cffdcb1bfd8f66a2b) | 利用 show rule 自动观察原生 label 链接。我们也收集原生 `@ref`、`link(<label>)` 与 cite，但把标记与可见链接放在同一个 box 中，避免行尾标记漂移；返回链接使用 location，不再次收集而形成递归。没有引入该包。 |
| [xkevio/retrofit](https://github.com/xkevio/retrofit/tree/0b8f55cc75e507640efaebdc7fb40ea7f8a3ec4c) | 原生 bibliography 的排序必须与键对应。采用 0.3.0 的 WASM 排序插件，保留原生条目、DOI 和格式；自己编写数字型 CSL 行适配器。没有沿用默认的按页去重，仍逐次返回。MIT 许可和哈希在 vendor 目录。 |
| [inspiros/typst-deixis](https://github.com/inspiros/typst-deixis/tree/9da1a8bcde870c37a0018440101a43eb450ba6d5) | 注记声明、测量、排布、绘制应分离，密集边注必须处理碰撞和溢出。当前实现了窄范围 A4 双边栏分配器：只向已有后续页延展、空间不足明确失败、测量不生成引用事件。没有引入其完整包，也没有宣称已经重现其全部自适应排版能力。 |
| [Jinwen-XU/cleveref-forward](https://github.com/Jinwen-XU/cleveref-forward/tree/3b03cc4a13c5ef86d6855efa66abb98e9c545cf3) | 区分“在哪里用到”和“被哪一节用到”。默认按页交替着色的极简页码列表；`backlinks(details: true)` 另外展示来源标题。每个公式行有独立目标，避免只在整个数学环境末尾挂一个反链。没有复制 LaTeX 补丁机制。 |

这些项目解决不同层面的问题，简单把四套机制同时套上去会重复计数。现在由一个收集器维护引用事实，再分别生成边注、内联返回和目录导航。

## 原 sty 正反链能力验收矩阵

| 原文件 / 能力 | Typst 实现 | 样本实际使用 |
| --- | --- | --- |
| `amseqfloatbackref.sty`：公式/子式/组、逗号多目标、数学内部引用 | `equation-group`、`xref`、原生 `@`；独立行目标与右边注 | 原小节全部公式；末组箭头上下引用；附录再次引用组和行 |
| 同页多次、跨页、次数、逐次返回、按页换色 | `reading-use` 事件 + `backlinks` | 同一式、文本锚点、同一文献重复与跨页引用；按页交替着色的极简页码列表，统计次数/页数分列竖线内侧，边注错位时自动牵引连线 |
| 单语/双语图、表、左边注、图表顶部定位、题内引用 | 原生 figure + `reading-figure` | 附录单语图、双语图、表；图题引用公式、表题引用文字定义 |
| 章节左边注 | `margin-note(..., side: left, category: "heading")` | 主文与附录章、节、小节、细分标题 |
| `textbackref.sty`：`blabel`、`bypertarget`、`byperref` | `target`、`text-target`、`byperref`；亦支持原生 label 链接 | 原脚注引用符号定义；算符锚点任意文本链接及未引用状态 |
| `bibbackref.sty`：原生条目处、按条目奇偶换边、Cited 次数、彩色逐次返回 | `bibliography-backlinks` + 排序插件 | 7 篇原文文献；正文、脚注和验收页共 17 次 cite，实际 PDF 逐项核对原生条目 |
| `footnotebacklink.sty`：正文标记↔脚注 | 原生 footnote + `myfootnote` | 原文 4 个和验收 1 个；保留原生脚注编号返回，并增加可见“返回”入口 |
| `secbacklinktoc.sty`：目录↔章/节/各级小节；页眉/页脚导航 | `contents`、`heading-links`、`current-heading-link` | 两套目录；标题与编号整体返回准确目录项；页眉返回当前位置目录项（同函数可放页脚） |
| `apptoc.sty`：独立附录目录与编号 | selector 分开目录；`heading(numbering: "A.I.1.1")` | 附录各级标题、罗马数字节号；不依赖辅助 `.app` 文件 |
| `optsection.sty`：可选标题前置星号、目录数字对齐 | `optional-heading(level: ...)` | 附录可选小节；零宽前置星号不挤动数字位置，引用中也保留标记 |
| `tocformat.sty`：目录样式 | 局部 `outline.entry` show rule | 各级缩进、标题和页码共同可点击；这是重新设计的样式，没有机械复制负间距 |
| `tikzsetup.sty` | 非正反链组件 | 原小节没有 TikZ 图；验收图使用 Typst 原生矢量图元。本轮未承诺迁移所有 TikZ 绘图语法 |

旧样本 `migration-pilot` 继续保留；新功能集中在 `extensions/reading*.typ`，与旧 `navigation.typ` 分开，避免误改先前验证结果。

## 作者接口

```typst
#import "../extensions/semantics.typ": *
#import "../extensions/reading.typ": *
#import "../extensions/reading-structures.typ": *
#import "../extensions/reading-bibliography.typ": bibliography-backlinks
#show: collect
#show: bibliography-backlinks.with(read: path => read(path))
#show: heading-links

#xref("eq:one", "eq:two")
#byperref("operator")[算符说明]
#myfootnote[脚注中也可以引用 @eq:one。]
$field(J, rank: #1, source: "b") = derivative(t) field(P, rank: #1)$
```

`collect` 必须覆盖整个正文和文献区；`reading-end` 提供物理末页位置，不能用可能重置的逻辑页码判断边注溢出。标签是稳定标识，编号由排版产生。不要同时在同一段正文上启用旧导航收集器和新收集器。

`semantic`/`foundation`/`physical`/`mathematical`/`crystal`/`independent` 把色彩语义与颜色值分开。`tensor(rank:)` 表示张量阶数；`field` 统一时空变量、源类别和分量；`derivative` 统一导数。特殊指标排列仍明确写出，以免“抽象”意外改变原式含义。

## 编译和验证

### Zed 中编辑正文

`source-section.tex` 和旧样本的 `source-excerpts.tex` 只是原文摘录，不是独立 LaTeX 工程。项目配置将这两个精确文件名按纯文本打开，避免 texlab 把缺少原论文导言区和 bib 配置的摘录报为 `Undefined reference`。这不关闭 Typst 或其他 LaTeX 文件的诊断；已打开的摘录需关闭再打开以重新识别语言。

请将 `modern-nju-thesis` 文件夹作为 Zed 工程打开。仓库的 `.zed/settings.json` 将 Tinymist 诊断入口固定为 `migration-section/main.typ`。项目任务 `Migration sample: save and open PDF` 先保存当前文件，再由 `node.exe` 直接运行相邻桥接的 `save-jump`，等待 PDF 和映射就绪，按 Zed 光标位置正向搜索到 Sumatra。编译和映射使用同一个 Tinymist 0.15.12（内嵌 Typst 0.15.1）。

当前机器的 Typst Ctrl+S 绑定全局任务 `Typst / Sumatra: save and jump`，已转接到 Node `save-jump`，保留 `save: current`。对本工程以外的文件路由到原论文配置。全局 tasks 修改前已在 `%APPDATA%/Zed` 备份。其他机器可从命令面板运行上述项目任务，并按需绑定 Ctrl+S；仓库不会自动改写其他机器的全局快捷键。

保存跳转的常用路径不启动 PowerShell/cmd.exe，也不重复启动两个 Node 客户端。任务的 `shell.with_arguments` 直接指定 `node.exe`；`command` 为显示标记，Zed 追加的参数作为脚本尾部参数处理，不执行 shell 文本。`reveal: never` 避免打开终端面板；成功后隐藏任务标签。错误可手动查看任务终端和桥接日志。

Tinymist 的自动 PDF 导出设为 `never`，诊断照常运行，由常驻桥接独占发布 PDF 和 SyncTeX，避免两个编译器同时写同一文件。`build/section.synctex`、`section.sync.json`、`section.records.local.json` 是必要的定位数据；只保留 PDF 不能反查源码。桥接日志在 `build/section.watch*.log`（当前手动启动实例也可能位于相邻桥接项目 `.runtime/section-watch*.log`），光标跳转日志在相邻工程 `.runtime/forward.log`。首次加入配置后，如旧诊断未清除，执行 Zed 的 `editor: restart language server` 或重新打开工程。

首次配置仍可手动运行 `scripts/zed-save-open.ps1`：它从原桥接 `thesis.local.json` 读取 Python、Poppler 和 Zed 路径，将样本配置写入忽略目录 `build/section.local.json`。配置默认使用相邻桥接项目 `.runtime/reference-repos/compiler/tinymist-0.15.12.exe`；它是 Zed 安装版本的同内容副本，增加 `.exe` 扩展名供 Node 启动。首次配置时可用 `TINYMIST_SECTION_COMPILER` 指定同版本 Tinymist 路径。`ignorePaths` 排除两个 build 目录，避免 JSON 索引触发编译循环。PowerShell 仅用于这类一次性配置，不再参与 Ctrl+S 热路径。

在专用 Sumatra 中双击**实际正文文字**反查。正文、公式内的原始文字和脚注正文已经做了真实 SyncTeX 往返测试。PDF 文字块可能覆盖整句中文，所以返回附近列，不能承诺逐字精确。`field` 等函数生成的部分字形可能回到 `extensions/semantics.typ` 的定义位置；自动编号和“返回”文字可能没有源码 span。这里是 Typst 生成内容的定位边界，不应伪装成某一处正文坐标。正文中的引用导航与编辑器源码同步是两套独立功能。

不要在 watcher 运行时用 `just section` / `just section-test` 覆盖它管理的 PDF。要做排版测试，先执行相邻桥接的 `node src/cli.mjs stop <样本绝对路径>/build/section.sync.json`，测试结束后再 Ctrl+S 自动恢复桥接。

`section.typ` 是被包含的正文，不是独立入口。单独编译会出现缺失前置公式、符号定义、bibliography 和 metadata 引用规则等 7 个诊断。切换到旧样本或正式论文入口时，应同步修改 `.zed/settings.json` 中两处 `typstExtraArgs` 和输出路径。配置只影响本工程，不修改全局 Zed 设置。

本轮使用独立 Typst **0.15.1**；没有覆盖 Zed/Tinymist 的原 0.14.2 工具链。retrofit 0.3.0 所需能力比旧编译器新。当前机器默认编译器位于相邻工程的 `.runtime/reference-repos/compiler/typst.exe`。其他机器设置环境变量即可：

```powershell
$env:TYPST_SECTION_COMPILER = 'C:\Tools\typst.exe'
just section
just section-test
```

`just section-prepare` 需要相邻原 LaTeX 工程；编译已经生成的文件不需要原工程。PDF 检查需 Python 与 PyMuPDF。字体使用 Libertinus Serif、SimSun，公式字体由 Typst 默认数学字体提供。

`validate.py` 会验证真实 PDF 注释和目标坐标，而不只看是否编译成功：

- 每一条记录的正链、反链、目录、脚注和页眉链接都有对应 PDF 链接；考虑 Typst 0.15.1 导出目标默认上移 10pt。
- 每次 cite 到达正确的原生 bibliography 行，且条目有返回该次位置的链接。
- 同页的不同出现位置确实不同；彩色页码字符串不能替代链接目标。
- 所有原公式标签只生成一次，脚注数一致，边栏矩形不碰撞、不越页。
- 增加一页和重置页码两种扰动；密集边栏向后续页溢出；缺失/重复标签、末页无容纳空间的失败行为。

最新机器结果见 `build/validation.json`。构建 PDF/图片/测试夹具不入版本控制。截图复核覆盖正文、数学内部链接、目录星号、图表和文献边栏。

## 结论与边界

现在可以继续逐小节迁移：原自定义 sty 的正反链功能已经有可运行的 Typst 对应实现，且本轮在完整真实小节中验证，而不仅是零散公式拼贴。

暂不据此宣布全文迁移完成或提交版格式合规。此入口采用为边注验证配置的 A4 阅读版，而不是南京大学提交版封面与全部版式；与 `modern-nju-thesis` 的前置页、i-figured、正式目录布局仍需下一轮整体集成。当前边栏参数绑定 A4 坐标，改变纸张/页边距要同步配置；过长单条边注直接失败，不做自动跨页拆分。文献适配器只开放数字型 CSL 网格（GB/T 7714 已做本样本回归；IEEE 需针对实际文献另测），不支持任意 author-date 样式。新增场景应补实际 PDF 验收后再扩大使用范围。
