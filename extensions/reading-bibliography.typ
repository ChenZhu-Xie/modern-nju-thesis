// Narrow, tested adapter for numeric CSL grids. Retains Typst's rich content.
// Sorting uses the MIT-licensed retrofit 0.3.0 WASM; see vendor/retrofit.
#import "reading.typ": records, record, margin-note, span-mark
#let sorter = plugin("vendor/retrofit/retrofit.wasm")
#let bibliography-backlinks(read: none, body) = {
  show bibliography: bib => context {
    assert(bib.style in ("gb-7714-2015-numeric", "ieee"),
      message: "Bibliography adapter supports tested numeric CSL grids only")
    let keys = records("reading-use").filter(m => m.value.category == "citation").map(m => m.value.key).dedup()
    let sources = bib.sources.map(s => if type(s) == bytes { str(s) } else { read(s) })
    let ordered = str(sorter.sorted_bib_keys(bytes(sources.join("%%%")),
      bytes(if bib.full { "true" } else { "false" }), bytes(bib.style), bytes("text"), bytes(text.lang),
      bytes(if keys.len() == 0 { "" } else { keys.join(",") }))).split()
    let row-counter = counter("reading-bib-row")
    row-counter.update(0)
    show grid.cell.where(x: 1): cell => {
      row-counter.step()
      context {
        let index = row-counter.get().first()-1
        assert(index < ordered.len(), message: "CSL entry count differs from key order")
        let key = ordered.at(index)
        record("reading-bib-row", (key: key, index: index))
        margin-note(key, side: if calc.even(index) { left } else { right }, category: "bibliography", empty: true)
        place(top + left, box[
          #set text(top-edge: "bounds", bottom-edge: "bounds")
          #place(top + left, span-mark(key, "top"))
          #place(bottom + left, span-mark(key, "bottom"))
          #hide[\[0\]]
        ])
      }
      cell
    }
    bib
    context assert(row-counter.get().first() == ordered.len(), message: "CSL layout changed; bibliography backlinks not attached")
  }
  body
}
