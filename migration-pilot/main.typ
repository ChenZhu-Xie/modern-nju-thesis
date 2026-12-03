#import "../lib.typ": documentclass
#import "../extensions/lib.typ": *
#let thesis = documentclass(doctype: "doctor", fonts: (
  宋体: "SimSun", 黑体: "SimHei", 楷体: "KaiTi", 仿宋: "FangSong", 等宽: "Consolas",
), info: (title: "博士论文迁移样章", author: "谢尘竹"))
#show: thesis.doc.with(margin: (x: 22mm, y: 20mm))
#show: thesis.mainmatter.with(heading-pagebreak: (false,), reset-footnote: false,
  show-figure: it => it,
  text-args: (font: "SimSun", size: 10.5pt), heading-size: (16pt, 12pt),
  heading-above: (12pt,), heading-below: (8pt,), leading: 5pt, spacing: 8pt)
#show: linked-headings
#set page(header: [#text(size: 8pt, fill: gray)[南京大学博士论文 · Typst 迁移样章 / 2026-12-04]], footer: context [#align(center, counter(page).display("1"))])
#set math.equation(numbering: none)
#show math.equation: set text(font: "New Computer Modern Math")
#let source-note(body) = block(inset: 7pt, fill: luma(96%), text(size: 8pt, body))

#chapter[迁移样章：符号、公式与双向阅读]
本样章从原论文第 2、3 章与符号约定附录抽取高复杂度对象，重新组织为可审阅的阅读路径。公式为原生 Typst；沿用原标签，重新生成编号。文字有节选和压缩，原文范围与公式对应关系见随附清单。

#linked-outline(title: [样章目录], depth: 2)

== 阅读约定 <sec:reading>
正文中的蓝色引用跳到目标；目标旁的绿色页码返回每一次引用的具体位置。标记“2·3”表示第 2 页上的第 3 次引用，末尾序号是该目标的全局引用顺序，同页引用不会合并。

第一处引用：#xref("eq:Curl-EK")。同页第二处引用：#xref("eq:Curl-EK")。整个公式组也可引用：#xref("eq:Curl-EH")。稍后可从公式旁分别返回这两个位置。

语义颜色依次为 #independent[自变量]、#foundation[基础概念]、#crystal[晶体光学]、#mathematical[数学概念]、#physical[物理术语]。配色由统一词汇表控制；不会通过字体颜色自动推断变量的物理意义。

#source-note[这是功能验证样章，不是提交版封面。正文重排不追求旧 PDF 的逐行分页；数学语义、引用目标和可读性是验收对象。公式右侧使用参与排版的反链栏，避免原来绝对位置边注的碰撞。]

#pagebreak()
#if sys.inputs.at("shift", default: "false") == "true" {
  [分页扰动：此页仅用于验证所有引用及反链是否跟随内容移动。]
  pagebreak()
}
== 双旋度与自由源连续性 <sec:maxwell>
#source-note[原文：chapter2.tex 19–46 行。抽取旋度方程及连续性方程；保留自由磁流项，不额外假设其为零。]

相对观察者静止的三维空间坐标系下，电磁场满足两个旋度假设。本文用上短线表示矢量，而不用粗体；自变量用灰色，源的类别用基础概念色。#myfootnote[原论文区分“标量、矢量、张量”与“细体、粗体强调”：细体也可以表示矢量。符号说明见 #xref("hook:rank")。]

#foundation[Faraday 电磁感应定律与 Ampère–Maxwell 环路定律]
#subequations("eq:Curl-EH", (
  (id: "eq:Curl-EK", body: $gradient times field(E, rank: #1) + derivative(t) field(B, rank: #1) = -field(K, rank: #1, source: "f")$),
  (id: "eq:curl-EK", body: $epsilon.alt_(upright(iota) independent(hat(1)))^(hat(2)) derivative(hat(1)) field(E, component: hat(2)) + derivative(t) field(B, component: upright(iota)) = -field(K, component: upright(iota), source: "f")$),
  (id: "eq:Curl-H", body: $gradient times field(H, rank: #1) - derivative(t) field(D, rank: #1) = field(J, rank: #1, source: "f")$),
  (id: "eq:curl-H", body: $epsilon.alt_(upright(iota) independent(hat(1)))^(hat(2)) derivative(hat(1)) field(H, component: hat(2)) - derivative(t) field(D, component: upright(iota)) = field(J, component: upright(iota), source: "f")$),
))

为数学形式的对称性，并不排除磁单极子的可能性，除自由电荷、电流外还保留自由磁荷、磁流。#xcite("lakhtakiaCovariancesInvariancesMaxwell1995") 两组自由源分别满足连续性假设：

#subequations("eq:Div-em-f", (
  (id: "eq:Div-e-f", body: $gradient dot field(J, rank: #1, source: "f") + derivative(t) field(rho, source: "f") = 0$),
  (id: "eq:Div-m-f", body: $gradient dot field(K, rank: #1, source: "f") + derivative(t) field(kappa, source: "f") = 0$),
))

对 #xref("eq:Curl-H") 取散度并结合 #xref("eq:Div-e-f")，可检查电荷连续性与电场散度关系的相容性。再次引用 #xref("eq:Curl-EK")，验证同一目标的跨页返回。

#pagebreak()
== 多极矩与束缚电流 <ssec:PMQN>
#source-note[原文：chapter2.tex 105–146 行。保留电八极矩与磁四极矩贡献；长表达式按数学项换行。]

束缚源由电、磁多极矩组成：$tensor(P), tensor(M)$ 为偶极矩，$tensor(Q, rank: #2), tensor(N, rank: #2)$ 为四极矩，$tensor(O, rank: #3)$ 为电八极矩。#xcite("raabMultipoleTheoryElectromagnetism2004")

#subequations("eq:bound-sources", (
  (id: "eq:P-b", body: $field(rho, source: "b") = -gradient dot (field(P, rank: #1) - gradient dot field(Q, rank: #2) + gradient gradient colon field(O, rank: #3) - dots.c)$),
  (id: "eq:J-e", body: $field(J, rank: #1, source: "e") = derivative(t) (field(P, rank: #1) - gradient dot field(Q, rank: #2) + gradient gradient colon field(O, rank: #3) - dots.c)$),
  (id: "eq:J-m", body: $field(J, rank: #1, source: "m") = gradient times (field(M, rank: #1) - gradient dot field(N, rank: #2) + dots.c)$),
))

把 #xref("eq:J-e") 与 #xref("eq:J-m") 合并，束缚电流可以按多极矩贡献整理为：
#subequations("eq:bound-expansion", (
  (id: "eq:J-b", body: $field(J, rank: #1, source: "b") &= derivative(t) field(P, rank: #1) \
    &- (gradient dot derivative(t) field(Q, rank: #2) - gradient times field(M, rank: #1)) \
    &+ (gradient gradient colon derivative(t) field(O, rank: #3) \
    &quad - gradient times (gradient dot field(N, rank: #2))) - dots.c$),
  (id: "eq:j-b", body: $field(J, source: "b", component: upright(iota)) &= derivative(t) field(P, component: upright(iota)) \
    &- derivative(hat(1)) (derivative(t) field(Q, component: upright(iota) independent(hat(1))) \
    &quad - epsilon.alt_(upright(iota) independent(hat(1)))^(hat(2)) field(M, component: hat(2))) \
    &+ derivative(hat(1)) derivative(hat(3)) (derivative(t) field(O, component: upright(iota) independent(hat(1) hat(3))) \
    &quad - epsilon.alt_(upright(iota) independent(hat(1)))^(hat(2)) field(N, component: hat(2) independent(hat(3)))) - dots.c$),
))

这里的张量阶数并非非线性响应的阶数，也不是源的奇异层次；三者应独立表达。#myfootnote[例如电四极矩可以具有线性或非线性响应；不能从两条上短线推出二阶非线性。]

#pagebreak()
== 奇异层次与左右角标 <ssec:step-delta>
#source-note[原文：chapter2.tex 159–178、359–369 行。摘录阶跃函数与分布关系；下方仅列积分约束，未复制原文进一步推论。]

考虑分界面 #independent[$z=0$] 两侧的介质。源与场的分布可以用阶跃函数和各阶 delta 分布组织。#xcite("delangeElectromagneticBoundaryConditions2013")

#subequations("eq:interface", (
  (id: "eq:u", body: $bb(1)_(independent(z)) := cases(1 & independent(z) > 0, mathematical("undefined") & independent(z) = 0, 0 & independent(z) < 0)$),
  (id: "eq:u-1", body: $attach(bb(1), bl: foundation(1))_(independent(z)) = bb(1)_(independent(z))$),
  (id: "eq:u-0", body: $attach(bb(1), bl: foundation(0))_(independent(z)) = bb(1)_(-independent(z))$),
  (id: "eq:X-01", body: $X_(independent(z)) = attach(bb(1), bl: foundation(sans(z)))_(independent(z)) attach(X, tl: foundation(sans(z)))_(independent(z)), quad foundation(sans(z)) = foundation(0 comma 1)$),
))

对于各阶奇异项之和为零：
#subequations("eq:distribution", (
  (id: "eq:deltasum=0", body: $delta_(independent(z)) f_(independent(z)) + delta'_(independent(z)) g_(independent(z)) + delta''_(independent(z)) h_(independent(z)) = 0$),
  (id: "eq:intdeltasum=0", body: $f_(independent(0)) - g'_(independent(0)) + h''_(independent(0)) = 0$),
  (id: "eq:intzdeltasum=0", body: $-g_(independent(0)) + h'_(independent(0)) = 0$),
  (id: "eq:intzzdeltasum=0", body: $h_(independent(0)) = 0$),
))

#xref("eq:deltasum=0")、其乘以 #independent[$z$] 和 #independent[$z^2$] 的表达式，在跨越界面时积分并分部积分，给出上述约束。这里保留原稿供作者复核，不把排版迁移当作物理推导校订。

#myfootnote[左右角标通过原生数学附着位置表达，不再依赖负水平间距。参考 #xref("eq:X-01") 和 #xref("hook:frames")。]

#pagebreak()
== 频域非局域波动方程 <sec:spectral>
#source-note[原文：chapter2.tex 1051–1052 行，eq:wave_wkrho。抽取完整两侧，拆成可阅读的行；保留频域叠加标记、帽号、点号、上下大括号及两类卷积。]

#let jcheck = $caron(upright(ȷ))$
#let contracted = independent[$underbrace(k^nabla_jcheck)$]
#let E1 = field($E$, domain: $omega$, component: $hat(1)$, fourier: true)
#let E2 = field($E$, domain: $omega$, component: $hat(2)$, fourier: true)
#let coefficient(symbol, component, indices, degree) = math.attach(spectral(symbol),
  tr: independent($omega$) + indices + independent($overbrace(jcheck)$),
  br: component + independent($z$) + order(degree))
#let s1 = coefficient($sigma.alt$, $dot(2)$, $hat(1)$, 1)
#let s2 = coefficient($eta$, $dot(2)$, $hat(1) hat(2)$, 2)
#let e1 = coefficient($epsilon$, $upright(iota)$, $hat(1)$, 1)
#let e2 = coefficient($chi$, $upright(iota)$, $hat(1) hat(2)$, 2)
#let convolution = independent[$tilde(⊛)$]

对时空域波动方程作一维时间与二维横向空间的傅立叶变换，得到关于 #independent[$(omega, tensor(k)_(upright(rho)))$] 的表达式。叠加短横线表示横向空间频率依赖，不能与向量的上短线混淆，见 #xref("hook:spectral")。

#subequations("eq:wave-domain", (
  (id: "eq:wave_wkrho", body: $upright(c) epsilon.alt_(upright(iota))^(independent(dot(1)) dot(2)) independent(k^nabla_(dot(1))) contracted \
    quad [s1 independent(*) E1 \
    quad + s2 independent(*) (E1 convolution E2) + dots.c] \
    = -bb(i) independent(omega) contracted \
    quad [e1 independent(*) E1 \
    quad + e2 independent(*) (E1 convolution E2) + dots.c]$),
))

上式的两个括号分别对应电到磁与电到电的响应系数。第一阶和第二阶系数的阶标以 #foundation[基础概念色] 标识，场的分量索引保留黑色。#xcite("boydNonlinearOptics2019")

#subequations("eq:spectral-regression", (
  (id: "eq:decorations", body: $spectral(tensor(E))^(independent(omega))_(independent(z)) quad grouped(spectral(tensor(g)))^(mathematical(sans("T"))) quad #other-frame($t$) quad #proper-frame($t$)$),
  (id: "eq:matrix", body: $mat(spectral(E), spectral(chi); spectral(epsilon.alt), spectral(sigma.alt))$),
))

#source-note[末尾两式是额外的字体／装饰回归样本，并非论文中的新推导。小矩阵与上下标内的叠加标记必须一起检查。]

#pagebreak()
== 本征矩阵场与双语图题 <sec:figure>
#source-note[原文：chapter3.tex 193–205 行。使用原始流程图；图题有压缩，保留输入、材料、传播长度与初始偏振信息。]

任意两个横截面之间的矢量光场，可以在倒空间中顺序左乘三个本征系统矩阵场，再配合二维傅立叶正／逆变换回到正空间。#xref("fig:sandwich-eigen-matrices") 展示了输入、过程与输出。

#bilingual-figure("fig:sandwich-eigen-matrices",
  image("assets/eigen-flow.svg", width: 100%),
  zh: [任意介电张量材料内两个横截面之间的矢量光场计算。1064 nm 泵浦入射到长 15 mm、偏离光轴 2° 的 KTP 晶体；输入由垂直偏振的 $"LG"_(l=50)^(p=2)$ 和水平偏振的 $"HG"_(6,6)$ 组成。],
  en: [Vector optical fields between two sections of an arbitrary permittivity material, computed through three eigensystem matrix fields and 2D FT/IFT. The 1064 nm pump propagates through 15 mm of KTP, 2° off its optical axis.],
)

本页再次引用 #xref("eq:wave_wkrho")，以及定义材料响应的文献 #xcite("boydNonlinearOptics2019")。图题、图引用和公式引用在同一个文档查询系统中保留各自的返回位置。

#pagebreak()
== 符号约定与正文锚点 <sec:notation>
#source-note[来源：njuthesis-sample.tex 的数学字体、装饰符、颜色约定表。按语义重组，正文 API 与其一一对应。]

#concept("hook:rank", [标量、矢量与张量])[
  $tensor(E, rank: #0)$、$tensor(E)$、$tensor(Q, rank: #2)$、$tensor(O, rank: #3)$ 分别示例零至三条上短线；长线 $grouped(tensor(E))$ 用于广义列向量。粗体只用于强调，不自动代表矢量。
]

#concept("hook:spectral", [横向空间频率依赖])[
  中间短横线 $spectral(E)$ 表示横向频域中的量。作为上标 $A^(spectral(E))$、下标 $A_(spectral(E))$ 与矩阵元素 $mat(spectral(E), spectral(chi))$ 时应保持可辨认。
]

#concept("hook:frames", [参考系与装饰])[
  $E$ 与 $#crystal-frame($E$)$ 区分实验室和晶体参考系；$#other-frame($t$)$ 表示其他参考系，$#proper-frame($t$)$ 表示固有时间。下波浪／下圈在此实现为数学下方附着物，须与原稿逐字形比较。
]

#concept("hook:colors", [颜色与含义])[
  #independent[灰色：自变量、散度分量或微分算子。]
  #foundation[褐红：基础通用概念。]
  #crystal[松绿：晶体光学。]
  #mathematical[紫色：数学概念。]
  #physical[海军蓝：物理术语。]
]

#bilingual-figure("tab:semantics", table(columns: (1fr, 1fr),
  table.header([接口], [用途]),
  [独立变量], [$independent(omega), independent(z)$],
  [场与源], [$field(J, rank: #1, source: "f")$],
  [二阶响应], [$chi_(order(2))$],
), kind: table, zh: [符号接口的语义示例], en: [Semantic examples of the notation interface.])

从本页返回 #xref("sec:maxwell") 或 #xref("sec:spectral")；从标题返回对应目录条目。#xref("tab:semantics") 的反链与图片使用相同机制。

#pagebreak()
== 参考文献与引用位置 <sec:references>
#bibliography("references.bib", style: "gb-7714-2015-numeric", title: none)

=== 引用位置索引
下面的每个页码都指向一次引用，保留同页重复。文献由原生 CSL 排版；位置索引独立生成，不依赖文献内部单元格结构。
#citation-backlinks()

#source-note[本阶段采用独立引用位置索引，尚未把反链嵌入每条 CSL 文献旁。这是明确的功能差异，不把它记为旧版 bibbackref 的完整复刻。]
