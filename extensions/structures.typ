#import "navigation.typ": anchor, backrefs, with-backrefs
#let equation-counter = counter("xcz-equation")
#let chapter(body, id: none) = {
  equation-counter.update(0)
  counter(figure.where(kind: image)).update(0)
  counter(figure.where(kind: table)).update(0)
  if id == none { heading(level: 1, body) }
  else { [#heading(level: 1, body)#label(str(id))] }
}
#let subequations(id, rows, prefix: auto, rail: 23mm) = {
  equation-counter.step()
  context {
    let chapter-no = counter(heading).get().first()
    let n = if prefix == auto { str(chapter-no) + "." + str(equation-counter.get().first()) } else { prefix }
    anchor(id, [式], number: [ (#n)], kind: "equation-group")
    backrefs(id)
    let cells = ()
    for (i, row) in rows.enumerate() {
      let num = n + numbering("a", i + 1)
      cells.push([
        #anchor(row.id, [式], number: [(#num)], kind: "equation")
        #math.equation(block: false, math.display(row.body))
      ])
      cells.push(align(right, [(#num)]))
      cells.push(backrefs(row.id))
    }
    table(columns: (1fr, 15mm, rail), column-gutter: 2mm,
      stroke: none, inset: (top: 7pt, bottom: 7pt), align: (left, right, left),
      ..cells)
  }
}
#let bilingual-figure(id, body, zh: [], en: [], kind: image) = context {
  let chap = counter(heading).get().first()
  [#figure(body, kind: kind, numbering: n => numbering("1.1", chap, n), caption: [#zh #linebreak() #text(lang: "en", en)])#label(str(id))]
  block(above: 3pt, backrefs(id))
}
#let concept(id, title, body) = with-backrefs(id)[
  #anchor(id, title)
  #strong(title) #body
]
