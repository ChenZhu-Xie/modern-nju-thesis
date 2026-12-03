// Author-facing vocabulary. Colors encode meaning, never object identity.
#let palette = (
  variable: rgb("808080"), foundation: rgb("800000"),
  crystal: rgb("01796f"), mathematics: rgb("8e4585"), physics: rgb("000080"),
  link: rgb("245e91"), return-link: rgb("007f78"),
)
#let semantic(role, body) = text(fill: palette.at(role), body)
#let independent(body) = semantic("variable", body)
#let foundation(body) = semantic("foundation", body)
#let crystal(body) = semantic("crystal", body)
#let mathematical(body) = semantic("mathematics", body)
#let physical(body) = semantic("physics", body)

// Short accents distinguish tensor rank; long overlines mean grouped objects.
#let tensor(body, rank: 1) = {
  assert(type(rank) == int and rank >= 0 and rank <= 3)
  for _ in range(rank) { body = math.accent(body, math.macron) }
  body
}
#let grouped(body) = math.overline(body)
#let phantom(body) = hide(body)
#let crystal-frame(body) = math.underline(body)
#let other-frame(body) = math.attach(math.limits(body, inline: true), b: independent[$tilde.op$])
#let proper-frame(body) = math.attach(math.limits(body, inline: true), b: independent[$circle.small$])

// Fourier-domain mark: centered overlay, relative to the current math size.
// This intentionally replaces xint's per-letter kern constants. Validate glyphs.
#let spectral(body) = math.cancel(body, angle: 90deg,
  length: 65%, stroke: 0.045em + palette.variable)
#let field(symbol, rank: 0, domain: $t$, at: $z$, component: none,
           source: none, fourier: false) = {
  let base = tensor(symbol, rank: rank)
  if fourier { base = spectral(base) }
  let lower = ((if source != none { foundation(math.upright(source)) } else { [] }) +
    (if component != none { component } else { [] }) + independent(at))
  math.attach(base, tr: independent(domain), br: lower)
}
#let derivative(index) = independent(math.attach(math.nabla, tr: index))
#let gradient = independent(tensor(math.nabla))
#let order(n) = foundation[$(#n)$]
