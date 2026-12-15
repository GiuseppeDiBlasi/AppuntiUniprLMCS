// ============================================================
//  STILE COMUNE: template.typ (non modificato) + piccole aggiunte
//  Ogni file importa questo: #import "stile.typ": *
// ============================================================
#import "template.typ": *
#import "template.typ" as base

// ---------- Impaginazione ----------
// Da usare nel main subito dopo il template: #show: impaginazione
#let impaginazione(body) = {
  show heading: set block(sticky: true)
  show table: set block(breakable: false)
  body
}

// Riquadri che stanno in mezza pagina: mai spezzati.
// Riquadri piu' lunghi: si spezzano, ma il titolo non resta mai da solo.
#let intero(corpo) = layout(area => {
  if measure(block(width: area.width, corpo)).height < 12.5cm {
    block(width: 100%, breakable: false, corpo)
  } else {
    block(height: 5cm, breakable: false, above: 0pt, below: 0pt)
    v(-5cm)
    corpo
  }
})

#let definition(name: none, body) = intero(base.definition(name: name, body))
#let theorem(name: none, body) = intero(base.theorem(name: name, body))
#let example(name: none, body) = intero(base.example(name: name, body))
#let note(body) = intero(base.note(body))
#let warning(body) = intero(base.warning(body))

// Riga con la provenienza nel PDF
#let fonte(body) = text(size: 9pt, fill: c-muted, style: "italic")[Nel PDF: #body]

// Appunto scritto a mano sul PDF
#let appunto(body) = intero(styled-box([Appunto a mano], c-recall-bg, c-recall-bd, body))

// Spiegazione, esempio o soluzione che NON si trova nel PDF
#let integrazione(titolo: none, body) = intero(styled-box(
  [Integrazione (non presente nel PDF)] + if titolo != none [ --- #titolo],
  rgb("#f4f4f6"), rgb("#7a7f87"), body,
))

// ---------- Simboli ricorrenti ----------
#let TP = $T_P$
#let BP = $cal(B)_P$
#let HP = $cal(H)_P$
#let su = $arrow.t$
#let giu = $arrow.b$
#let vuoto = $square.stroked$
#let naf = $op("not")$

// ---------- Grafi e alberi ----------
// nodi:  (nome: (x, y, contenuto, semilarghezza, semialtezza))   in cm, y verso il basso
// archi: ((a: "n1", b: "n2", l: [etichetta], curva: 0, lato: 0, punte: true, tratto: none), ...)
#let grafo(larghezza, altezza, nodi, archi, size: 9pt) = box(width: larghezza * 1cm, height: altezza * 1cm, {
  set text(size: size)
  set par(justify: false, leading: 0.5em)
  let scritta(x, y, corpo) = place(top + left, dx: (x - 4) * 1cm, dy: (y - 1) * 1cm,
    box(width: 8cm, height: 2cm, align(center + horizon, corpo)))
  for e in archi {
    let (ax, ay, _, aw, ah) = nodi.at(e.a)
    let (bx, by, _, bw, bh) = nodi.at(e.b)
    let (dx, dy) = (bx - ax, by - ay)
    let n = calc.sqrt(dx * dx + dy * dy)
    let (px, py) = (-dy / n, dx / n)
    let k = e.at("curva", default: 0)
    let (cx, cy) = ((ax + bx) / 2 + px * k, (ay + by) / 2 + py * k)
    let bordo(x, y, w, h) = {
      let (ux, uy) = (cx - x, cy - y)
      let t = 1 / calc.max(calc.abs(ux) / w, calc.abs(uy) / h, 0.001)
      (x + ux * t, y + uy * t)
    }
    let (sx, sy) = bordo(ax, ay, aw, ah)
    let (ex, ey) = bordo(bx, by, bw, bh)
    let tratto = (paint: e.at("colore", default: c-secondary), thickness: 0.8pt, dash: e.at("tratto", default: none))
    place(top + left, curve(stroke: tratto,
      curve.move((sx * 1cm, sy * 1cm)),
      curve.quad((cx * 1cm, cy * 1cm), (ex * 1cm, ey * 1cm))))
    if e.at("punte", default: true) {
      let (vx, vy) = (ex - cx, ey - cy)
      let m = calc.max(calc.sqrt(vx * vx + vy * vy), 0.001)
      let (vx, vy) = (vx / m, vy / m)
      let p(l, w) = ((ex - vx * l - vy * w) * 1cm, (ey - vy * l + vx * w) * 1cm)
      place(top + left, polygon(fill: e.at("colore", default: c-secondary), (ex * 1cm, ey * 1cm), p(0.2, 0.08), p(0.2, -0.08)))
    }
    if e.at("l", default: none) != none {
      let o = e.at("lato", default: 0)
      scritta(0.25 * sx + 0.5 * cx + 0.25 * ex + px * o, 0.25 * sy + 0.5 * cy + 0.25 * ey + py * o,
        box(fill: white, inset: 1.5pt, text(size: 0.9em, fill: c-text-grey, e.l)))
    }
  }
  for (_, v) in nodi { scritta(v.at(0), v.at(1), v.at(2)) }
})

// Riquadro colorato da usare come nodo di un grafo
#let cella(sfondo, bordo, larghezza: 2.9, corpo) = box(width: larghezza * 1cm, height: 1.1cm, fill: sfondo,
  stroke: 0.8pt + bordo, radius: 4pt, align(center + horizon, corpo))

#let figura(corpo, didascalia) = figure(corpo, kind: image, supplement: [Figura], caption: didascalia)
