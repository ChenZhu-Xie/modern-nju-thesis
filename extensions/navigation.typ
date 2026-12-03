// Explicit occurrences, no global mutable lists and no TeX auxiliary files.
// Native @ references remain native; use xref/xcite to opt into this graph.
#import "semantics.typ": palette
#let occurrence(key, category: "internal") = metadata((
  schema: "xcz-ref-v1", key: str(key), category: category,
))
#let occurrences(key) = query(metadata).filter(it => {
  let v = it.value
  (type(v) == dictionary and v.at("schema", default: none) == "xcz-ref-v1"
    and v.key == str(key))
})
#let anchor(key, title, number: none, kind: "text") = [
  #metadata((schema: "xcz-target-v1", title: title, number: number, kind: kind))#label(str(key))
]
#let xref(key, body: auto) = context {
  let targets = query(label(str(key)))
  assert(targets.len() == 1, message: "Missing or duplicate target: " + str(key))
  let target = targets.first()
  let display = body
  if display == auto {
    if target.func() == metadata {
      let v = target.value
      display = if v.number == none { v.title } else { v.title + [ #v.number] }
    } else { display = ref(label(str(key))) }
  }
  // Keep the marker and visible reference together across a line/page break.
  box({
    occurrence(key)
    // Avoid nesting a native reference's link inside another link.
    if body == auto and target.func() != metadata {
      text(fill: palette.link, display)
    } else { link(target.location(), text(fill: palette.link, display)) }
  })
}
#let xcite(key, ..args) = box({
  occurrence(key, category: "citation")
  cite(label(str(key)), ..args)
})
#let backrefs(key, empty: none) = context {
  let refs = occurrences(key)
  if refs.len() == 0 { empty } else {
    set text(size: 8pt)
    set par(first-line-indent: 0pt, leading: 3pt)
    let pages = refs.map(it => it.location().page()).dedup()
    text(fill: gray, [#refs.len() 次 / #pages.len() 页])
    linebreak()
    for (i, item) in refs.enumerate() {
      let loc = item.location()
      let pattern = loc.page-numbering()
      let page-name = if pattern == none { str(loc.page()) }
        else { numbering(pattern, ..counter(page).at(loc)) }
      // Same-page occurrences stay separate and receive an occurrence ordinal.
      link(loc, text(fill: palette.return-link, [#(page-name)·#(i + 1)]))
      if i < refs.len() - 1 { [  ] }
    }
  }
}

// In-flow rail, not an absolute overlay: dense notes expand their row instead
// of colliding with the next formula. Width can be chosen by the document.
#let with-backrefs(key, body, rail: 23mm) = block(width: 100%, breakable: true)[
  #grid(columns: (1fr, rail), column-gutter: 3mm,
    body, block(stroke: (left: 0.4pt + luma(75%)), inset: (left: 4pt), backrefs(key)))
]

#let myfootnote(body) = box(context {
  let origin = here()
  metadata((schema: "xcz-footnote-v1"))
  footnote[#link(origin, text(fill: palette.return-link)[返回]) #body]
})

// Use the actual outline entries as destinations; no invented toc label names.
#let linked-headings(body) = {
  show heading: it => context {
    let entries = query(outline.entry).filter(e => e.element.location() == it.location())
    if entries.len() > 0 { link(entries.first().location(), it) } else { it }
  }
  body
}

// Render entry labels from heading fields, not the already linked heading.
// This prevents nested PDF links from swallowing outline -> heading links.
#let linked-outline(title: [目录], depth: 3) = {
  show outline.entry: entry => {
    let target = entry.element
    let loc = target.location()
    link(loc, block(width: 100%, inset: (left: (target.level - 1) * 12pt))[
      #context if target.numbering != none { numbering(target.numbering, ..counter(heading).at(loc)) }
      #target.body #h(1fr)
      #context if loc.page-numbering() != none {
        numbering(loc.page-numbering(), ..counter(page).at(loc))
      }
    ])
  }
  outline(title: title, depth: depth)
}

// Public-API-only companion index. CSL still owns the bibliography rendering.
// Deliberately does not patch undocumented bibliography grid cell internals.
#let citation-backlinks() = context {
  let keys = query(metadata).filter(it => {
    let v = it.value
    (type(v) == dictionary and v.at("schema", default: none) == "xcz-ref-v1"
      and v.category == "citation")
  }).map(it => it.value.key).dedup()
  for key in keys {
    block(above: 6pt, below: 6pt)[
      #grid(columns: (1fr, 34mm), gutter: 3mm,
        [#cite(label(key)) #text(size: 8pt, key)], backrefs(key))
    ]
  }
}
