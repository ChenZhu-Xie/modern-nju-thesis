# 博士论文迁移样章

8 页原生 Typst 样章，来自 `NJU_thesis_doctor__xcz` 第 2、3 章与符号约定附录。目标是验证复杂数学和双向阅读功能，并建立新的写作接口，不是全文迁移完成版。

## 查看与复现

- 入口：[main.typ](main.typ)。
- 本机成品：[build/pilot.pdf](build/pilot.pdf)。生成文件不提交 Git。
- 功能模块：[extensions/lib.typ](../extensions/lib.typ)。独立导入，不改变上游默认行为。
- 来源摘录：[source-excerpts.tex](source-excerpts.tex)，仅供对照，不参与构建。
- 来源文件 SHA-256、原文行范围：[provenance.json](provenance.json)。
- 自动化结果：`build/validation.json`；每次编译日志在 `build/*.log`。

在仓库根目录执行：

```powershell
just pilot
just pilot-test
```

默认编译器为相邻桥接项目中的 `../typst-zed-sumatra/.tools/tinymist.exe`，实测版本 Tinymist 0.14.20 / 内嵌 Typst 0.14.2。它不要求系统 PATH 中安装 `typst`。可覆盖路径：

```powershell
just --set compiler 'C:/your-path/tinymist.exe' pilot-test
```

样章使用 Windows 的 SimSun、SimHei、KaiTi、FangSong 和编译器的 New Computer Modern Math。复制到其他机器需配置相应字体。模板的 `i-figured:0.2.4` 依赖需可用或已缓存。

首次准备资源需要 Python 和 PyMuPDF：

```powershell
python -m pip install pymupdf
python migration-pilot/prepare.py --source '../NJU_thesis_doctor__xcz' --figure 'D:/your-path/fig_1.主流程图-half-大论文.pdf'
```

准备脚本只读原论文及图像，写入本目录。保留原始图像的矢量路径，转成 SVG 供 Typst 使用。原论文外置图像未纳入版本控制；因此全新克隆需执行准备步骤。四条引用的 `.bib` 原始条目和选定原文摘录已提交，未复制整份文献库。

## 新接口的设计

| 模块 | 职责 |
| --- | --- |
| `extensions/semantics.typ` | 语义配色、张量阶数、域标记、场与源、参考系装饰 |
| `extensions/navigation.typ` | 引用实例、精确反链、目录双向链接、脚注、引用位置索引 |
| `extensions/structures.typ` | 自动编号公式组、双语图表、带反链的概念条目 |

核心数据是“引用实例 → 目标”，而不是“某目标在哪些页出现”。每次 `xref` / `xcite` 放置一条不可见 metadata，由 Typst 的 `query` 和 location 计算位置。没有 `.aux`、全局字符串列表、宏加载顺序或私有命令补丁。

前向引用和记录位于同一个不可断行盒子里，避免文字换行而返回目标还停在上一行。反链展示区不会再记录引用，避免索引把自己统计进去。页码读取当地 page counter；位置仍使用实际 location，同页引用保持独立。

### 正文示例

```typst
#import "../extensions/lib.typ": *

这里讨论 #physical[非线性光学] 与 #mathematical[卷积]。
自变量为 $independent(omega)$，自由电流为
$field(J, rank: #1, source: "f")$。

正文 #myfootnote[脚注内容，也可以包含 #xref("eq:example")。]
引用 #xref("eq:example")，文献 #xcite("boydNonlinearOptics2019")。

#subequations("eq:group", (
  (id: "eq:example", body: $gradient times field(E, rank: #1) = 0$),
))
```

数学模式中的数值／布尔配置使用 `#1`、`#true`；数学表达式参数直接写数学内容。带连字符的函数在数学中用 `#other-frame($t$)` 形式调用。

颜色名不出现在论文正文接口中：

- `independent`：自变量、微分算子或相关分量，原 gray。
- `foundation`：基础通用概念，原 Maroon。
- `crystal`：晶体光学概念，原 PineGreen。
- `mathematical`：数学概念，原 Plum。
- `physical`：物理术语，原 NavyBlue。

这些函数表示作者明确选择的角色，不自动从字母、上下标位置推断物理意义。颜色集中于 `palette`。`field` 是常见“符号 + 阶数 + 时空参数 + 分量 + 源类别”的便捷组合；特殊表达式仍可使用原生 `math.attach`，不强塞进万能函数。

`tensor` 的零至三条短线与 `grouped` 的长线分开；`spectral` 使用原生数学绘线实现横向频域标记，可随上下标和矩阵缩放。它是语义替代，不复刻原 `xint` 的逐字形负 kern；需要作者确认视觉习惯。参考系下装饰使用居中下方附着物，也不保证与 LaTeX `underaccent` 的间距相同。

### 与模板集成

按 `main.typ` 的顺序，先应用 `doc` / `mainmatter`，再应用 `linked-headings`，目录用 `linked-outline`。

使用本模块的 `bilingual-figure` 时，为 `mainmatter` 传 `show-figure: it => it`。本地模板的 i-figured 会重建图对象并把标签加上 `fig:` / `tbl:` 前缀；若再次重写本模块的标签，会出现图题 `1.1` 而引用 `1` 的差异。这里使用原生 figure、原标签和捕获的章号，不依赖双前缀标签。

用 `chapter` 开章，它重置本模块的公式计数器以及图片、表格计数器。`subequations` 每组递增一次，组内自动生成 a、b、c 子号；长公式可在行内用原生数学对齐点和换行。`prefix: "A.1"` 可显式设置附录公式组前缀；自动附录分区尚未封装。

原生 `@label` / `cite` 仍能使用，但不会自动进入本模块反链统计。需要反链的调用应统一用 `xref` / `xcite`。当前 `xcite` 一次处理一个文献键，尚未实现成组文献的合并引用接口。

### 已验证的能力

- 8 页样章正常编译，无编译警告，89 个内部 PDF 链接注释（注释数不是语义引用数）。
- 目录到各节、各节标题到对应目录项的双向目标。
- 同页两次引用同一公式，反链到两个不同坐标。
- 下一行／另一页引用同一公式，返回位置跟随实际文本。
- 公式组、子公式、正文概念、图表与文献位置索引。
- 脚注标记与脚注正文中的“返回”链接。
- 增插一页后，9 页扰动版本的目标、目录和页码检查通过。
- 6 页压力文档：同一公式的 40 次引用均有独立返回目标，25 个公式行自然跨页；章计数重置、显式附录编号通过。
- 重复标题以位置区分；缺失／重复目标 ID 会使引用处编译失败。
- PDF 文字无 NUL 缺字，文字及链接没有超出纸张边界。

以上来自 PDF 注释和坐标检查；未声称已逐一在 Sumatra GUI 中点击所有链接。页面图片人工检查覆盖 8 页样章及密集反链页，并参考原 LaTeX 已有 PDF 的物理第 64 页。旧 PDF 不是本次从最新源文件重编译的基准。

本机一次验证中的编译进程耗时约 0.48 秒／样章，缓存已准备。不包括首次下载、字体安装、编辑器和查看器响应；也不是与 LaTeX 等量全文的性能对照。

## 有意改变与剩余工作

1. **反链位置**：使用参与排版的旁栏，密集反链会增高所在行。优先防止碰撞，未实现正文外侧的奇偶页边注。单个旁栏长于一页的极端情况还没有溢出索引策略。
2. **文献反链**：使用独立位置索引。保留原生 CSL，不依赖 bibliography 的内部 grid.cell，也不使用模板将文献内容转为字符串的中英文修补。逐条文献旁反链、中英文术语与完整 GB/T 7714 细节尚需处理。
3. **数学分页**：公式组按行自然跨页。一个多行数学对象内部尚不能在本模块中自动跨页，应显式拆为多个有意义的行；未实现 LaTeX `allowdisplaybreaks` 的所有语义。
4. **内容范围**：样章是非连续精选，文字有缩写，公式重编号。分布约束只摘录原文等式，未搬入后续推论；额外字形回归公式已明确标注，未当作原论文结论。
5. **模板范围**：未做博士封面、国家图书馆页、授权页、盲审与最终提交规范验收。未重写当前论文未使用的 TikZ 绘图、可选章节星号和独立附录目录。
6. **规模**：未迁移全文；未在约 1,456 次引用的完整文档上测量 query 开销和增量编辑性能。当前查询按需扫描 metadata，全文阶段应根据实测考虑索引缓存或批量查询。
7. **数学保真**：手工核对了所选公式的项与结构并查看渲染；这不是符号等价性证明。新叠加横线、参考系下装饰、字体和缩写方式仍需要作者审阅。

## 是否推进全文

**建议进入下一阶段，但先迁移一个完整复杂小节，尚不建议一次性替换全文。** 样章证明了原生数学、逐实例反链和自动重分页的可行性，也暴露了文献布局、单式跨页和全文规模三项尚未解决的问题。

下一阶段以第 2 章一个完整小节为单位：保留全部句子和脚注、核对所有标签和引用、统一文献格式，测量大规模链接对编译的影响。在作者接受新的符号外观与旁栏布局后，才适合批量转换其余章节。

参考：[Typst metadata](https://typst.app/docs/reference/introspection/metadata/)、[location](https://typst.app/docs/reference/introspection/location/)、[bibliography](https://typst.app/docs/reference/model/bibliography/)、[数学绘线参数](https://typst.app/docs/reference/math/cancel/)。
