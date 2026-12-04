// Full-reading layer, opt-in. The original pilot API remains available.
// Collection, presentation and margin allocation are separate responsibilities.
#import "semantics.typ": palette
#let key-of(key) = if type(key) == label { str(key) } else { key }
#let records(schema) = query(label(schema))
#let record(schema, data) = [#metadata((schema: schema, ..data))#label(schema)]
#let uses(key) = records("reading-use").filter(m => m.value.key == key-of(key))
#let marker(key, category) = record("reading-use", (key: key-of(key), category: category))
#let target(key, title, number: none, kind: "text") = [#metadata((schema: "reading-target", title: title, number: number, kind: kind))#label(key-of(key))]
#let page-text(loc) = {
  let pattern = loc.page-numbering()
  if pattern == none { str(loc.page()) } else { numbering(pattern, ..counter(page).at(loc)) }
}
#let audit-edge(source, destination, kind, key) = record("reading-edge", (
  kind: kind, key: key-of(key), source: source.position(), destination: destination.position()))
#let span-mark(key, edge) = record("reading-span", (key: key-of(key), edge: edge))
#let collect(body) = {
  show heading: it => {
    if it.has("label") {
      let k = str(it.label)
      block(sticky: true, breakable: false, width: 100%)[
        #set text(top-edge: "bounds", bottom-edge: "bounds")
        #place(top + left, span-mark(k, "top"))
        #place(bottom + left, span-mark(k, "bottom"))
        #it
      ]
    } else { it }
  }
  show figure: it => {
    if it.has("label") {
      let k = str(it.label)
      show figure.caption: cap => block(breakable: false)[
        #set text(top-edge: "bounds", bottom-edge: "bounds")
        #place(top + left, span-mark(k, "top"))
        #place(bottom + left, span-mark(k, "bottom"))
        #cap
      ]
      it
    } else { it }
  }
  show ref: it => context {
    let matches = query(it.target)
    // Bibliographic @keys become cites downstream and are collected there.
    if matches.len() == 0 { it } else {
      assert(matches.len() == 1, message: "Duplicate target: " + str(it.target))
      let dest = matches.first()
      let display = if dest.func() == metadata and dest.value.at("schema", default: none) == "reading-target" {
        let value = dest.value
        link(dest.location(), value.title + if value.number == none { [] } else { [ #value.number] })
      } else { it }
      box(context {
        marker(it.target, "reference")
        audit-edge(here(), dest.location(), "forward", it.target)
        text(fill: palette.link, display)
      })
    }
  }
  show link: it => {
    if type(it.dest) == label {
      box(context {
        let found = query(it.dest)
        assert(found.len() == 1, message: "Missing or duplicate link target: " + str(it.dest))
        marker(it.dest, "text-link")
        audit-edge(here(), found.first().location(), "forward", it.dest)
        link(found.first().location(), it.body)
      })
    } else { it }
  }
  show cite: it => box(context { marker(it.key, "citation"); it })
  body
  record("reading-end", (:))
}
#let xref(..keys) = {
  for (i, key) in keys.pos().enumerate() {
    if i > 0 { [、] }
    ref(label(key-of(key)))
  }
}
#let xcite(..keys) = {
  for key in keys.pos() { cite(label(key-of(key))) }
}
#let byperref(key, body) = link(label(key-of(key)), body)

#let backlink-alt-colors = (
  equation: rgb("73449b"),
  figure: rgb("a66b00"),
  bibliography: rgb("a12b78"),
  heading: rgb("785240"),
  text: rgb("b96122"),
)

#let backlink-pages(key, found, category: "text", details: false, audit: true) = {
  let pages = found.map(m => m.location().page()).dedup()
  let alt = backlink-alt-colors.at(category, default: rgb("785240"))
  for (i, use) in found.enumerate() {
    let loc = use.location()
    let shade = if calc.even(pages.position(p => p == loc.page())) { palette.return-link } else { alt }
    box(context {
      if audit { audit-edge(here(), loc, "backward", key) }
      link(loc, text(fill: shade, page-text(loc)))
    })
    if details {
      let headings = query(selector(heading).before(loc)).filter(h => h.outlined)
      if headings.len() > 0 { text(fill: gray, [（#headings.last().body）]) }
    }
    if i < found.len() - 1 { [, ] } else { [.] }
  }
}

#let backlinks(key, category: "text", empty: [未被引用], details: false, audit: true) = context {
  let found = uses(key)
  set text(size: 7pt)
  set par(first-line-indent: 0pt, leading: 2.5pt, justify: false)
  if found.len() == 0 { text(fill: gray, empty) } else {
    let pages = found.map(m => m.location().page()).dedup()
    text(fill: luma(40%), [#found.len() 引 · #pages.len() 页])
    linebreak()
    backlink-pages(key, found, category: category, details: details, audit: audit)
  }
}

// Declarative margin request. Measurement and painting never create uses.
#let margin-note(key, side: right, category: "text", empty: false, dy: 0pt) = context {
  if uses(key).len() > 0 or empty {
    record("reading-margin", (key: key-of(key), side: side, category: category, dy: dy))
  }
}
#let margin-tones = (
  (rule: luma(70%), summary: black, empty: black, leader: rgb("6b85a3"), fill: rgb("eef3f8")),
  (rule: luma(70%), summary: black, empty: black, leader: luma(68%), fill: none),
)

#let margin-layer(width: 27mm, summary-width: 8.5mm, gap: 5pt, top: 24mm, bottom: 23mm,
                  left-x: 5mm, right-x: 178mm, gutter: 4mm, text-left: auto, text-right: auto,
                  leader-threshold: 2.5pt, tones: margin-tones, page-height: 297mm) = context {
  let bottom-by-lane = (:)
  let count-by-lane = (:)
  let requested = records("reading-margin")
  let endings = records("reading-end")
  let final-page = if endings.len() > 0 { endings.last().location().page() } else { 1 }
  let current = here().page()
  let rule-inset = 5.5pt
  let pad-x = 2pt
  let pad-y = 1.5pt
  let resolved-text-left = if text-left == auto { left-x + width + gutter } else { text-left }
  let resolved-text-right = if text-right == auto { right-x - gutter } else { text-right }
  let spans = (:)
  for rec in records("reading-span") {
    let v = rec.value
    let pos = rec.location().position()
    let entry = spans.at(v.key, default: (:))
    entry.insert(v.edge, pos)
    spans.insert(v.key, entry)
  }
  for request in requested {
    let info = request.value
    let origin = request.location().position()
    let sp = spans.at(info.key, default: none)
    let has-span = sp != none and "top" in sp and "bottom" in sp and sp.top.page == sp.bottom.page
    let anchor-page = if has-span { sp.top.page } else if sp != none and "top" in sp { sp.top.page } else { origin.page }
    let side = if info.side == "outside" { if calc.odd(anchor-page) { right } else { left } } else { info.side }
    let found = uses(info.key)
    let pages = found.map(m => m.location().page()).dedup()
    let render(audit, tone) = {
      set text(size: 7pt, top-edge: "bounds", bottom-edge: "bounds")
      set par(justify: false, first-line-indent: 0pt, leading: 2.5pt)
      let rule-stroke = .4pt + tone.rule
      let stat-line(num, unit) = if side == left {
        [#text(fill: tone.summary)[#num] #text(fill: tone.rule)[#unit]]
      } else {
        [#text(fill: tone.rule)[#num] #text(fill: tone.summary)[#unit]]
      }
      let summary = if found.len() == 0 {
        stat-line(0, [引])
      } else {
        [#stat-line(found.len(), [引])#linebreak()#stat-line(pages.len(), [页])]
      }
      let entries = if found.len() == 0 {
        []
      } else {
        backlink-pages(info.key, found, category: info.category, audit: audit)
      }
      block(
        width: width,
        fill: tone.at("fill", default: none),
        radius: 1.5pt,
        inset: (x: pad-x, y: pad-y),
        if side == left {
          grid(
            columns: (1fr, summary-width),
            align: (right + horizon, left + horizon),
            stroke: none,
            grid.cell(stroke: (right: rule-stroke), inset: (left: 0pt, right: rule-inset, y: 0pt), entries),
            grid.cell(inset: (left: rule-inset, right: 0pt, y: 0pt), summary),
          )
        } else {
          grid(
            columns: (summary-width, 1fr),
            align: (right + horizon, left + horizon),
            stroke: none,
            grid.cell(stroke: (right: rule-stroke), inset: (left: 0pt, right: rule-inset, y: 0pt), summary),
            grid.cell(inset: (left: rule-inset, right: 0pt, y: 0pt), entries),
          )
        },
      )
    }
    let size = measure(render(false, tones.first()), width: width)
    assert(size.height <= page-height - top - bottom, message: "Margin note exceeds a page: " + info.key)
    let p = anchor-page
    let lane = str(p) + repr(side)
    let dy-adj = info.at("dy", default: 0pt)
    let anchor-y = if has-span {
      (sp.top.y + sp.bottom.y) / 2 + dy-adj
    } else if sp != none and "top" in sp {
      sp.top.y + 3.5pt + dy-adj
    } else {
      origin.y + dy-adj
    }
    let ideal-y = if has-span or (sp != none and "top" in sp) {
      anchor-y - size.height / 2
    } else {
      origin.y + dy-adj
    }
    let y = calc.max(top - 6pt, ideal-y, bottom-by-lane.at(lane, default: top - 6pt))
    while y + size.height > page-height - bottom {
      p += 1
      assert(p <= final-page, message: "Margin overflow requires an additional page: " + info.key)
      lane = str(p) + repr(side)
      y = calc.max(top, bottom-by-lane.at(lane, default: top))
    }
    let lane-idx = count-by-lane.at(lane, default: 0)
    count-by-lane.insert(lane, lane-idx + 1)
    bottom-by-lane.insert(lane, y + size.height + gap)
    if p == current {
      let tone = tones.at(calc.rem(lane-idx, tones.len()))
      let x = if side == left { left-x } else { right-x }
      if p == anchor-page and calc.abs(y - ideal-y) > leader-threshold {
        let has-fill = tone.at("fill", default: none) != none
        let sum-w = if has-fill { 0pt } else {
          measure({
            set text(size: 7pt)
            set par(leading: 2.5pt)
            if found.len() == 0 { [0 引] } else { [#found.len() 引#linebreak()#pages.len() 页] }
          }, width: summary-width - rule-inset).width
        }
        let y-item = if has-span or (sp != none and "top" in sp) { anchor-y } else { origin.y + 3.5pt + dy-adj }
        let y-note = y + size.height / 2
        let (x-item, x-note) = if side == left {
          let rule-x = left-x + width - pad-x - summary-width
          let note-edge = if has-fill {
            left-x + width
          } else {
            calc.min(left-x + width - pad-x, rule-x + rule-inset + sum-w + 1.5pt)
          }
          (resolved-text-left - 1.5pt, note-edge)
        } else {
          let rule-x = right-x + pad-x + summary-width
          let note-edge = if has-fill {
            right-x
          } else {
            calc.max(right-x + pad-x, rule-x - rule-inset - sum-w - 1.5pt)
          }
          (resolved-text-right + 1.5pt, note-edge)
        }
        let min-x = calc.min(x-item, x-note)
        let min-y = calc.min(y-item, y-note)
        let sx = x-item - min-x
        let sy = y-item - min-y
        let ex = x-note - min-x
        let ey = y-note - min-y
        let mx = (sx + ex) / 2
        place(std.top + left, dx: min-x, dy: min-y,
          curve(
            stroke: (paint: tone.leader, thickness: .45pt),
            curve.move((sx, sy)),
            curve.cubic((mx, sy), (mx, ey), (ex, ey)),
          )
        )
      }
      place(std.top + left, dx: x, dy: y)[
        #record("reading-margin-box", (key: info.key, page: p,
          x: x, y: y, width: width, height: size.height, origin-page: anchor-page))
        #render(true, tone)
      ]
    }
  }
}

#let myfootnote(body) = box(context {
  let origin = here()
  record("reading-footnote-origin", (:))
  footnote(context {
    audit-edge(here(), origin, "footnote-return", "footnote")
    link(origin, text(fill: palette.return-link)[返回])
    [ ] + body
  })
})

#let optional-heading(key, body, level: 3) = context {
  let pattern = heading.numbering
  [#heading(level: level, numbering: (..numbers) => [#box(width: 0pt, align(right)[\*#h(1pt)])#numbering(pattern, ..numbers.pos())], body)#label(key-of(key))]
}
#let text-target(key, title, body) = [#target(key, title)#strong(title) #body #backlinks(key)]
#let heading-links(body) = {
  show heading: it => context {
    let entries = query(outline.entry).filter(e => e.element.location() == it.location())
    if entries.len() > 0 {
      audit-edge(here(), entries.first().location(), "heading-toc", if it.has("label") { it.label } else { "heading" })
      link(entries.first().location(), it)
    } else { it }
  }
  body
}
#let contents(title: [目录], depth: 4, target: heading) = {
  show outline.entry: entry => context {
    let item = entry.element
    let loc = item.location()
    audit-edge(here(), loc, "toc-heading", if item.has("label") { item.label } else { "heading" })
    link(loc, block(width: 100%, inset: (left: (item.level - 1)*10pt))[
      #if item.numbering != none { numbering(item.numbering, ..counter(heading).at(loc)) }
      #item.body #h(1fr) #page-text(loc)
    ])
  }
  outline(title: title, depth: depth, target: target)
}
#let current-heading-link() = context {
  let hs = query(selector(heading).before(here())).filter(h => h.outlined)
  if hs.len() > 0 {
    let item = hs.last()
    let entries = query(outline.entry).filter(e => e.element.location() == item.location())
    if entries.len() > 0 {
      box(context {
        audit-edge(here(), entries.first().location(), "running-toc", "heading")
        link(entries.first().location(), item.body)
      })
    }
  }
}
