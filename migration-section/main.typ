#import "../extensions/semantics.typ": *
#import "../extensions/reading.typ": *
#import "../extensions/reading-structures.typ": *
#import "../extensions/reading-bibliography.typ": bibliography-backlinks
#set document(title: "完整小节迁移 · 多极理论与双向链接验收", author: "陈竹")
#set text(font: ("Libertinus Serif", "SimSun"), size: 10.5pt, lang: "zh")
#set page(paper: "a4", margin: (left: 36mm, right: 36mm, top: 24mm, bottom: 23mm),
  numbering: "1", background: margin-layer(), header: align(right, text(size: 8pt, current-heading-link())))
#set par(justify: true, leading: .7em, first-line-indent: 2em)
#set heading(numbering: "1.1.1.1")
#show: collect
#show: bibliography-backlinks.with(read: path => read(path))
#show: heading-links

#align(center)[#text(size: 18pt, weight: "bold")[完整小节迁移与链接验收]]
本样本完整迁移原第二章“极磁化、多极理论”小节；后面的支撑材料与验收附录不属于原小节。公式保留原始科学内容，重新排版和编号。边栏列出引用次数、页数和逐次返回入口。
#contents(target: selector(heading).before(<appendix-start>))
#pagebreak()
#if sys.inputs.at("shift", default: "false") == "true" { [分页扰动测试页]; pagebreak() }
= 电磁场与多极展开 <chapter:main>
#margin-note("chapter:main", side: left, category: "heading")
== 经典场论 <section:main>
#margin-note("section:main", side: left, category: "heading")
#record("reading-source-boundary", (phase: "start"))
#include "section.typ"
#record("reading-source-boundary", (phase: "end"))

#pagebreak()
== 前置定义与方程（原文摘录） <section:support>
下面三式摘自原第二章第 63、71、81 行，符号定义摘自原主文件第 413—414 行。这里保留真实定义，使小节的前置引用具有可达目标。
#equation-group(none, (
  (id: "eq:Curl-B", body: $ upright(mu)_0^(-1) gradient times field(B, rank: #1) - upright(epsilon)_0 derivative(t) field(E, rank: #1) = field(J, rank: #1) $),
  (id: "eq:Div-E", body: $ upright(epsilon)_0 gradient dot field(E, rank: #1) = field(rho) $),
  (id: "eq:Div-e", body: $ gradient dot field(J, rank: #1) + derivative(t) field(rho) = 0 $),
))
#text-target("hook:2bar", [二阶张量], [两条上短线，例如 $tensor(Q, rank: #2)$、$tensor(epsilon, rank: #2)$。])

#text-target("hook:3bar", [三阶张量], [三条上短线，例如 $tensor(chi, rank: #3)$、$tensor(O, rank: #3)$。])

#pagebreak()
#metadata("appendix-start") <appendix-start>
#if sys.inputs.at("reset", default: "false") == "true" { counter(page).update(1) }
#set page(numbering: if sys.inputs.at("reset", default: "false") == "true" { "i" } else { "1" })
#counter(heading).update(0)
#set heading(numbering: "A.I.1.1")
#contents(title: [附录目录], target: selector(heading).after(<appendix-start>))
= 双向链接功能验收 <appendix:links>
#margin-note("appendix:links", side: left, category: "heading", empty: true)
本附录为新写的验收内容，不冒充原论文正文。
== 章、节、可选标题与页眉 <app:section>
#margin-note("app:section", side: left, category: "heading", empty: true)
#optional-heading("app:optional", [可选推导标题])
#margin-note("app:optional", side: left, category: "heading", empty: true)
==== 更细一级标题 <app:deep>
#margin-note("app:deep", side: left, category: "heading", empty: true)
标题和编号可返回对应的目录项；页眉返回当前位置的目录项。正文也能引用 @chapter:main、@section:main、@ssec:PMQN、@appendix:links、@app:section、@app:optional、@app:deep。

== 文本锚点、同页重复与跨页引用 <app:text>
#text-target("anchor:operator", [算符顺序], [从右到左作用。])
#text-target("anchor:unused", [未引用锚点], [保留“未被引用”状态。])

第一处 #byperref("anchor:operator")[算符说明]，第二处 #byperref("anchor:operator")[任意文字链接]，第三处原生 #link(<anchor:operator>)[label 链接]，第四处原生 @anchor:operator。
方程组 @eq:J-em 与各行 #xref("eq:J-e", "eq:J-m")；同页再次 @eq:J-e。
脚注内也可引用。#myfootnote[返回到这一处正文的脚注标记，并引用 @eq:P-b 和 #byperref("anchor:operator")[算符顺序]。]
文献重复引用 #xcite("raabMultipoleTheoryElectromagnetism2004")，再次 #xcite("raabMultipoleTheoryElectromagnetism2004")。

#pagebreak()
== 图表、双语图题和题内引用 <app:figures>
跨页再读 @eq:J-e、#byperref("anchor:operator")[算符说明]、#xcite("raabMultipoleTheoryElectromagnetism2004")。图 @fig:single、@fig:double 和表 @tab:rank 各有独立反链。
#reading-figure("fig:single", rect(width: 65mm, inset: 9pt)[总源 → 自由源 + 束缚源], zh: [源的分解示意；对应 @eq:j-fbem。])
#reading-figure("fig:double", rect(width: 65mm, inset: 9pt)[电多极矩 ↔ 磁多极矩], zh: [多极矩分组；见 @eq:PQMON。], en: [Grouping of electric and magnetic multipoles.])
#reading-figure("tab:rank", table(columns: 2, [阶数], [示例], [二阶], [$tensor(Q, rank: #2)$], [三阶], [$tensor(O, rank: #3)$]), kind: table,
  zh: [张量标记，定义见 #byperref("hook:2bar")[二阶张量] 和 #byperref("hook:3bar")[三阶张量]。])
再次引用 @fig:single、@fig:double、@tab:rank。引用来源视图：#backlinks("anchor:operator", details: true)

#pagebreak()
#bibliography("references.bib", style: "gb-7714-2015-numeric", title: [参考文献])
