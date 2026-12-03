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
#let collect(body) = {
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

#let backlinks(key, category: "text", empty: [未被引用], details: false, audit: true) = context {
  let found = uses(key)
  set text(size: 7pt)
  set par(first-line-indent: 0pt, leading: 2.5pt, justify: false)
  if found.len() == 0 { text(fill: gray, empty) } else {
    let pages = found.map(m => m.location().page()).dedup()
    let alt = (equation: rgb("73449b"), figure: rgb("a66b00"),
      bibliography: rgb("a12b78"), heading: rgb("785240"), text: rgb("b96122")).at(category, default: rgb("785240"))
    text(fill: luma(40%), [#found.len() 次 · #pages.len() 页])
    linebreak()
    for (i, use) in found.enumerate() {
      let loc = use.location()
      let shade = if calc.even(pages.position(p => p == loc.page())) { palette.return-link } else { alt }
      box(context {
        if audit { audit-edge(here(), loc, "backward", key) }
        link(loc, text(fill: shade, [#page-text(loc)·#(i+1)]))
      })
      if details {
        let headings = query(selector(heading).before(loc)).filter(h => h.outlined)
        if headings.len() > 0 { text(fill: gray, [（#headings.last().body）]) }
      }
      if i < found.len()-1 { [，] }
    }
  }
}

// Declarative margin request. Measurement and painting never create uses.
#let margin-note(key, side: right, category: "text", empty: false) = context {
  if uses(key).len() > 0 or empty {
    record("reading-margin", (key: key-of(key), side: side, category: category))
  }
}
#let margin-layer(width: 25mm, gap: 5pt, top: 24mm, bottom: 23mm,
                  left-x: 6mm, right-x: 179mm, page-height: 297mm) = context {
  let bottom-by-lane = (:)
  let requested = records("reading-margin")
  let endings = records("reading-end")
  let final-page = if endings.len() > 0 { endings.last().location().page() } else { 1 }
  let current = here().page()
  for request in requested {
    let info = request.value
    let origin = request.location().position()
    let side = if info.side == "outside" { if calc.odd(origin.page) { right } else { left } } else { info.side }
    let render(audit) = block(width: width, inset: (left: 3pt), stroke: (left: .4pt + luma(70%)))[
      #set text(size: 7pt)
      #set par(justify: false, first-line-indent: 0pt, leading: 2.5pt)
      #let targets = query(label(info.key))
      #if targets.len() == 1 and targets.first().func() == metadata {
        let value = targets.first().value
        if type(value) == dictionary and value.at("kind", default: "") in ("equation", "equation-group") {
          text(fill: luma(40%), [式 #value.number]); linebreak()
        }
      }
      #backlinks(info.key, category: info.category, audit: audit)
    ]
    let size = measure(render(false), width: width)
    assert(size.height <= page-height - top - bottom, message: "Margin note exceeds a page: " + info.key)
    let p = origin.page
    let lane = str(p) + repr(side)
    let y = calc.max(top, origin.y, bottom-by-lane.at(lane, default: top))
    while y + size.height > page-height - bottom {
      p += 1
      assert(p <= final-page, message: "Margin overflow requires an additional page: " + info.key)
      lane = str(p) + repr(side)
      y = calc.max(top, bottom-by-lane.at(lane, default: top))
    }
    bottom-by-lane.insert(lane, y + size.height + gap)
    if p == current {
      let x = if side == left { left-x } else { right-x }
      place(std.top + left, dx: x, dy: y)[
        #record("reading-margin-box", (key: info.key, page: p,
          x: x, y: y, width: width, height: size.height, origin-page: origin.page))
        #render(true)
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
