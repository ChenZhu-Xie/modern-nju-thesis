// Generated from the complete source subsection. See prepare.py.

#import "../extensions/semantics.typ": *

#import "../extensions/reading.typ": xref, xcite, myfootnote, margin-note

#import "../extensions/reading-structures.typ": equation-group

=== $tensor(P) comma tensor(M)$ 极磁化、$tensor(tensor(Q)) comma tensor(tensor(N))$ 多极理论 <ssec:PMQN>

#margin-note("ssec:PMQN", side: left, category: "heading")

在#foundation[高斯定律（电）] #xref("eq:Div-E") 和#foundation[电荷守恒]定律 #xref("eq:Div-e") 中，总电荷源 $field(rho)$ 分为自由电荷源 $field(rho, source: "f")$ 和束缚电荷源 $field(rho, source: "b")$#xcite("langeMultipoleTheoryHehl2015", "raabMultipoleTheoryElectromagnetism2004")，即：

#equation-group(none, (
(id: "eq:p=f+b", body: $ field(rho) = field(rho, source: "f") + field(rho, source: "b") comma $),
), numbered: false)

其中，对动态电荷源分布所产生的标势场 $field(phi)$，在场点 $independent(tensor(r))$ 邻域（无须在源分布体系的平衡态附近），进行三元泰勒展开#myfootnote[本文将#mathematical[多极]、#mathematical[非局域]、#mathematical[非线性]展开系数，全纳入#physical[物理量]内，以降低心智负担。]，得束缚电荷体密度 $field(rho, source: "b")$ 的表达式#xcite("raabMultipoleTheoryElectromagnetism2004", "delangeTranslationalInvariancePost2012", "chen-zhuChenZhuxieUndergraduate_courses2024")#myfootnote[定义了二、三阶张量 $tensor(tensor(Q)) comma tensor(tensor(tensor(O)))$，见 #xref("hook:2bar", "hook:3bar")。]：

#equation-group(none, (
(id: "eq:P-b", body: $ #[wherein] field(rho, source: "b") = - gradient dot ( field(P, rank: #1) - gradient dot field(Q, rank: #2) + gradient gradient colon field(O, rank: #3) - dots.c ) $),
(id: "eq:p-b", body: $ = - derivative(iota) ( P^(independent(t))_(independent(upright(iota)) independent(z)) - derivative(hat(1)) Q^(independent(t))_(independent(upright(iota) hat(1)) independent(z)) + derivative(hat(1)) derivative(hat(2)) O^(independent(t))_(independent(upright(iota) hat(1) hat(2)) independent(z)) - dots.c ) . $),
), numbered: true)

同样，在安倍环路定律 #xref("eq:Curl-B") 和 #foundation[电荷守恒]定律 #xref("eq:Div-e") 中，总电流源 $field(J, rank: #1)$ 内包含了自由项 $field(J, rank: #1, source: "f")$ 和束缚项 $field(J, rank: #1, source: "b")$#xcite("langeMultipoleTheoryHehl2015", "raabMultipoleTheoryElectromagnetism2004")，而束缚源 $field(J, rank: #1, source: "b")$ 又由电源 $field(J, rank: #1, source: "e")$ 和磁源 $field(J, rank: #1, source: "m")$ 构成，即：

#equation-group("eq:j-fbem", (
(id: "eq:j=f+b", body: $ field(J, rank: #1) = field(J, rank: #1, source: "f") + field(J, rank: #1, source: "b") comma $),
(id: "eq:b=e+m", body: $ #[wherein] field(J, rank: #1, source: "b") = field(J, rank: #1, source: "e") + field(J, rank: #1, source: "m") . $),
), numbered: true)

其中，考虑有限区域内#mathematical[连续]分布的时变电流源所产生的矢势场 $field(A, rank: #1)$，等价于源全集中于其荷心时，在原点处的永久/自发#mathematical[多极]矩和（受到外场如 $field(E, rank: #1)$ 和/或 $field(B, rank: #1)$、应力场 $field(T, rank: #1)$ 等后反作用出的）感应#mathematical[多极]矩（的各项#mathematical[多极]展开之和）之和，朝心外某一场点激发的矢势场#xcite("raabMultipoleTheoryElectromagnetism2004", "delangeTranslationalInvariancePost2012", "chen-zhuChenZhuxieUndergraduate_courses2024")，可分别得到束缚电源 $field(J, rank: #1, source: "e")$ 和磁源 $field(J, rank: #1, source: "m")$ 体密度：

#equation-group("eq:J-em", (
(id: "eq:J-e", body: $ #[wherein] field(J, rank: #1, source: "e") = derivative(t) ( field(P, rank: #1) - gradient dot field(Q, rank: #2) + gradient gradient colon field(O, rank: #3) - dots.c ) $),
(id: "eq:j-e", body: $ = derivative(t) ( P^(independent(t))_(upright(iota) independent(z)) - derivative(hat(1)) Q^(independent(t))_(upright(iota) independent(hat(1)) independent(z)) + derivative(hat(1)) derivative(hat(2)) O^(independent(t))_(upright(iota) independent(hat(1) hat(2)) independent(z)) - dots.c ) hat(upright(e))^(i) comma $),
(id: "eq:J-m", body: $ field(J, rank: #1, source: "m") = gradient times ( field(M, rank: #1) - gradient dot field(N, rank: #2) + dots.c ) $),
(id: "eq:j-m", body: $ = epsilon.alt^(phantom(upright(iota) hat(1)) hat(2))_(upright(iota) independent(hat(1))) derivative(hat(1)) ( M^(independent(t))_(hat(2) independent(z)) - derivative(hat(3)) N^(independent(t))_(hat(2) independent(hat(3)) independent(z)) + dots.c ) hat(upright(e))^(i) . $),
), numbered: true)

其中，$field(P, rank: #1) comma field(M, rank: #1)$ 为电/磁偶极矩，$field(Q, rank: #2) comma field(N, rank: #2)$ 为电/磁四极矩、$field(O, rank: #3)$ 为电八极矩。

然而，在强度#myfootnote[相邻阶#mathematical[多极]矩的强度比大约为 $10^(- 6) = ( 2 upright(pi) slash 1 upright(mu) #[m] dot 1 #[Å] )^(2)$。]上，#mathematical[多极]矩的正确分组应是#xcite("grahamMultipoleSolutionMacroscopic2000")#myfootnote[从同阶磁矩弱于电矩、电子受到的电场力是洛伦兹力的c$slash v$倍的角度，物质 和 CCD（电荷耦合器件）对电场的响应比对同等量级的磁场的响应大（至少对于高频电磁场=光的相互作用）。然而，电四/磁偶极矩的强度和其造成的影响，不一定比电偶极矩的小#xcite("raabMultipoleTheoryElectromagnetism2004", "anelliOriginDependenceMaterial2015")，包括其表面效应、响应的#mathematical[线性]和#mathematical[非线性]行为#xcite("bethuneOpticalQuadrupoleSumfrequency1976")。]:

#equation-group(none, (
(id: "eq:PQMON", body: $ field(P, rank: #1) << field(Q, rank: #2) comma field(M, rank: #1) << field(O, rank: #3) comma field(N, rank: #2) $),
(id: none, body: $ foundation(#[电偶极矩]) << foundation(#[电偶、磁四极矩]) << foundation(#[电八、磁四极矩]) . $),
), numbered: true)

相应地将束缚电流源 #xref("eq:b=e+m") 展开并整理为：

#equation-group(none, (
(id: "eq:J-b", body: $ field(J, rank: #1, source: "b") #math.attach($arrow.r.long$, t: $#[#xref("eq:J-e", "eq:J-m")]$, b: $#[#xref("eq:b=e+m")]$) derivative(t) field(P, rank: #1) - ( gradient dot derivative(t) field(Q, rank: #2) - gradient times field(M, rank: #1) ) $),
(id: none, body: $ + [ gradient gradient colon derivative(t) field(O, rank: #3) - gradient times ( gradient dot field(N, rank: #2) ) ] - dots.c comma $),
(id: "eq:j-b", body: $ J^(independent(t))_(foundation(#[b]) upright(iota) independent(z)) = derivative(t) P^(independent(t))_(upright(iota) independent(z)) - derivative(hat(1)) ( derivative(t) Q^(independent(t))_(upright(iota) independent(hat(1)) independent(z)) - epsilon.alt^(phantom(upright(iota) hat(1)) hat(2))_(upright(iota) independent(hat(1))) M^(independent(t))_(hat(2) independent(z)) ) $),
(id: none, body: $ + derivative(hat(1)) derivative(hat(3)) [ derivative(t) O^(independent(t))_(upright(iota) independent(hat(1) hat(3)) independent(z)) - epsilon.alt^(phantom(upright(iota) hat(1)) hat(2))_(upright(iota) independent(hat(1))) N^(independent(t))_(hat(2) independent(hat(3)) independent(z)) ] - dots.c . $),
), numbered: true)
