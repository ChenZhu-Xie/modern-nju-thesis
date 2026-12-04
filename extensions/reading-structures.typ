#import "reading.typ": target, margin-note, backlinks, record, span-mark
#let eq-counter = counter("reading-equation")
#let equation-group(id, rows, prefix: auto, numbered: true) = {
  eq-counter.step()
  context {
    let base = if prefix == auto {
      str(counter(heading).get().first()) + "." + str(eq-counter.get().first())
    } else { prefix }
    if id != none {
      target(id, [式], number: base, kind: "equation-group")
      if rows.len() == 0 { margin-note(id, side: left, category: "equation", empty: true) }
    }
    let last-idx = rows.len() - 1
    let cells = ()
    for (i, row) in rows.enumerate() {
      let n = base + if numbered { numbering("a", i+1) } else { "" }
      cells.push(box(width: 100%)[
        #if i == 0 and id != none {
          margin-note(id, side: left, category: "equation", empty: true)
          place(top + left, span-mark(id, "top"))
        }
        #if i == last-idx and id != none {
          place(bottom + left, span-mark(id, "bottom"))
        }
        #record("reading-equation-row", (id: row.id, number: n))
        #if row.id != none {
          target(row.id, [式], number: n, kind: "equation")
          margin-note(row.id, category: "equation", empty: true)
          place(top + left, span-mark(row.id, "top"))
          place(bottom + left, span-mark(row.id, "bottom"))
        }
        #math.equation(block: false, math.display(row.body))
      ])
      cells.push(if row.at("number", default: true) { [(#n)] })
    }
    table(columns: (1fr, 17mm), align: (left + horizon, right + horizon), stroke: none,
      inset: (y: 7pt), column-gutter: 3pt, ..cells)
  }
}
#let reading-figure(id, body, zh: [], en: none, kind: image) = context {
  let chap = numbering(heading.numbering, counter(heading).get().first())
  margin-note(id, side: left, category: "figure", empty: true)
  [#figure(body, kind: kind, numbering: n => [#chap.#n],
    caption: [#zh #if en != none { linebreak(); text(lang: "en", en) }])#label(id)]
}
