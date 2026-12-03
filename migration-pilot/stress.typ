#import "../extensions/lib.typ": *
#set page(width: 150mm, height: 145mm, margin: 14mm, numbering: "1")
#set text(font: "New Computer Modern", size: 10pt)
#set heading(numbering: "1.1")
#show: linked-headings
#chapter[Stress]
#linked-outline(title: [Contents])
#pagebreak()
== Repeated title <stress:first>
#for i in range(40) {
  [Occurrence #(i + 1): #xref("eq:stress", body: [TARGET]); ]
}
#myfootnote[Return to this footnote marker.]
#pagebreak()
== Repeated title <stress:second>
#subequations("stress:group", (
  (id: "eq:stress", body: $sum_(i=1)^n i = n(n+1)/2$),
  ..range(1, 25).map(i => (id: "eq:row-" + str(i), body: $integral_0^1 x^#i dif x = 1/(#i+1)$)),
))
#pagebreak()
#chapter[Counter reset]
#subequations("stress:reset", ((id: "stress:reset-row", body: $a = b$),))
#subequations("stress:appendix", ((id: "eq:appendix/path'", body: $c = d$),), prefix: "A.1")
#xref("eq:appendix/path'")
#xref("stress:first") and #xref("stress:second").
