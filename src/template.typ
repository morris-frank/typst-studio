// Bundled default template for Markdown -> PDF export. Used when no template
// path is configured. Any replacement template must define the same four
// names: the show-rule function, `admonition`, `task-list` and
// `styled-enum-numbering`, because the export pipeline emits calls to them.
//
// Visual language follows the Soilytix results report (Bayer P0041, variant m):
// DESIGN.md tokens, Inter with Plex Mono numbers, badge chapter numbers, tinted
// callouts with a shape per kind, hairline tables, compact title block.

#let c = (
  white: rgb("#FFFFFF"),
  surface: rgb("#F5F6F6"),
  ink: rgb("#29332E"),
  muted: rgb("#6D7471"),
  faint: rgb("#A5A9A7"),
  border: rgb("#CED0CF"),
  rule: rgb("#E5E5E0"),
  deep: rgb("#779E29"),
  dark-green: rgb("#384C10"),
  pos-bg: rgb("#E3E9D8"),
  warn: rgb("#E59D2A"),
  warn-bg: rgb("#F0EEE1"),
  warn-fg: rgb("#785E09"),
  info: rgb("#44A6BD"),
  info-bg: rgb("#D1EDF3"),
  info-fg: rgb("#07262D"),
  neg: rgb("#D23628"),
)
#let _sans = ("Inter", "Helvetica Neue", "Arial")
#let _mono = ("IBM Plex Mono", "Menlo")
#let _num(x) = text(font: _mono, size: 0.92em, features: ("tnum",))[#x]

// Shapes, so a callout never relies on colour alone.
#let _icon(shape, fill, size: 0.9em) = box(baseline: 0.15em, width: size, height: size, {
  if shape == "circle" {
    circle(radius: size / 2, stroke: 1pt + fill,
      align(center + horizon, text(size: size * 0.7, weight: 700, fill: fill)[i]))
  } else if shape == "triangle" {
    place(polygon(stroke: (paint: fill, thickness: 1pt, join: "round"), (size / 2, 0pt), (size, size), (0pt, size)))
    place(dy: size * 0.22, align(center, text(size: size * 0.62, weight: 700, fill: fill)[!]))
  } else {
    rect(width: size, height: size, radius: 1pt, stroke: (paint: fill, thickness: 1pt, dash: (1.6pt, 1.2pt)))
  }
})

#let _note = (bg: c.pos-bg, fg: c.dark-green, shape: "circle")
#let _info = (bg: c.info-bg, fg: c.info-fg, shape: "circle")
#let _caution = (bg: c.warn-bg, fg: c.warn-fg, shape: "triangle")
#let _danger = (bg: c.warn-bg, fg: c.neg, shape: "triangle")
#let _limits = (bg: c.surface, fg: c.ink, shape: "square")
#let _callout-kinds = (
  note: _note, tip: _note, success: _note, abstract: _note, summary: _note, todo: _note,
  info: _info, example: _info,
  warning: _caution, caution: _caution, attention: _caution, question: _caution,
  danger: _danger, error: _danger, bug: _danger, failure: _danger,
)

/// An Obsidian callout (`> [!kind] Title`).
#let admonition(kind, title: none, body) = {
  let k = _callout-kinds.at(kind, default: _limits)
  let heading = if title == none { kind } else { title }
  block(width: 100%, fill: k.bg, radius: 8pt, inset: (x: 16pt, y: 13pt),
    above: 1.2em, below: 1.2em, breakable: true, {
      set text(fill: k.fg, size: 9.5pt)
      set par(leading: 0.6em)
      block(below: 0.7em, stack(dir: ltr, spacing: 6pt, _icon(k.shape, k.fg),
        text(size: 7.5pt, weight: 700, tracking: 0.1em)[#upper(heading)]))
      body
    })
}

/// A Markdown task list: drops the bullet and draws the checkbox.
#let task-list(body) = {
  let box-mark(done) = box(width: 0.8em, height: 0.8em, baseline: 0.1em, radius: 1pt,
    fill: if done { c.dark-green }, stroke: if done { none } else { 1pt + c.faint },
    if done { align(center + horizon, text(size: 0.7em, weight: 700, fill: c.white)[✓]) })
  set list(marker: none, body-indent: 0pt)
  show "☐": box-mark(false) + h(0.4em)
  show "☒": box-mark(true) + h(0.4em)
  body
}

/// Lettered/roman lists keep the mono dark-green marker plain lists get.
#let styled-enum-numbering(pattern) = (..n) => text(font: _mono, fill: c.dark-green, weight: 600)[#numbering(pattern, ..n.pos())]

/// The document show-rule, applied as `#show: template.with(...)`.
#let template(
  title: none,
  subtitle: none,
  eyebrow: none,
  meta: (),
  body,
) = {
  let label = if eyebrow != none { eyebrow } else { "Document" }
  set document(title: if title != none { title })
  set page(
    paper: "a4",
    margin: (x: 25mm, top: 24mm, bottom: 22mm),
    fill: c.white,
    header: context if counter(page).get().first() > 1 {
      set text(font: _sans, size: 7.5pt, fill: c.muted)
      grid(columns: (1fr, auto), align: (left + horizon, right + horizon),
        if title != none { title }, label)
    },
    footer: context {
      set text(font: _sans, size: 7.5pt, fill: c.muted)
      line(length: 100%, stroke: 0.5pt + c.rule)
      v(-2pt)
      grid(columns: (1fr, auto), align: (left + horizon, right + horizon),
        meta.map(((k, v)) => v).join[ #h(3pt)·#h(3pt) ],
        [#_num(str(counter(page).get().first())) / #_num(str(counter(page).final().first()))])
    },
  )
  set text(font: _sans, size: 10pt, fill: c.ink, lang: "en", tracking: 0.01em, hyphenate: false)
  set par(leading: 0.68em, spacing: 1.15em, justify: false)
  set list(marker: text(fill: c.dark-green)[–], indent: 0pt, body-indent: 0.6em, spacing: 0.75em)
  set enum(numbering: styled-enum-numbering("1."), indent: 0pt, body-indent: 0.6em)
  show strong: set text(fill: c.dark-green, weight: 700)
  show link: set text(fill: c.dark-green)
  show raw: set text(font: _mono, size: 0.92em)
  show raw.where(block: true): it => block(width: 100%, fill: c.surface, radius: 8pt, inset: 12pt, it)
  show quote.where(block: true): it => block(stroke: (left: 2pt + c.border), inset: (left: 12pt, y: 2pt),
    text(fill: c.muted, it.body))

  // Hairline table: heavy rule under the header, light rules between rows.
  set table(inset: (x: 6pt, y: 6pt), stroke: (x, y) => (
    top: if y == 1 { 1.5pt + c.ink } else if y > 1 { 0.75pt + c.rule } else { none },
  ))
  show table: set text(size: 8.5pt)
  show table.cell.where(y: 0): it => text(size: 7pt, weight: 600, tracking: 0.06em, fill: c.muted, upper(it))

  show figure: set block(above: 1.4em, below: 1.6em)
  show figure.where(kind: table): set align(left)
  show figure.caption: it => align(left, block(width: 100%, above: 0.8em, {
    set text(size: 8.5pt)
    set par(leading: 0.55em)
    text(weight: 700)[#it.supplement #context it.counter.display(it.numbering).]
    h(3pt)
    it.body
  }))

  // Chapters: dark disc with a mono numeral, then the name.
  set heading(numbering: (..n) => if n.pos().len() == 1 { str(n.pos().first()) })
  show heading: set text(font: _sans)
  show heading.where(level: 1): it => block(above: 2.6em, below: 1.1em, sticky: true, breakable: false,
    stack(dir: ltr, spacing: 9pt,
      box(baseline: 20%, circle(radius: 8.5pt, fill: c.ink,
        align(center + horizon, text(font: _mono, size: 9.5pt, weight: 600, fill: c.white)[#counter(heading).display("1")]))),
      text(size: 17pt, weight: 700, tracking: -0.01em, it.body)))
  show heading.where(level: 2): it => block(above: 1.8em, below: 0.9em, sticky: true,
    text(size: 13pt, weight: 700, tracking: -0.005em, par(leading: 0.5em, it.body)))
  show heading.where(level: 3): it => block(above: 1.6em, below: 0.7em, sticky: true,
    text(size: 8pt, weight: 700, tracking: 0.1em, fill: c.muted, upper(it.body)))

  // Compact title block: label, title, subtitle, details row between hairlines.
  if title != none or meta.len() > 0 {
    block(width: 100%, below: 1.4em, {
      text(size: 8pt, weight: 700, tracking: 0.14em, fill: c.dark-green, upper(label))
      v(0.5em)
      if title != none { text(size: 22pt, weight: 700, tracking: -0.015em, par(leading: 0.45em, title)) }
      if subtitle != none { v(0.7em); text(size: 11pt, fill: c.muted, subtitle) }
      if meta.len() > 0 {
        v(1.1em)
        block(width: 100%, stroke: (top: 0.5pt + c.border, bottom: 0.5pt + c.border), inset: (y: 9pt), {
          set text(size: 8.5pt)
          meta.map(((k, v)) => [#text(size: 7pt, weight: 600, tracking: 0.06em, fill: c.muted, upper(k)) #h(3pt) #v]).join(h(14pt))
        })
      }
    })
  }

  body
}
