#import "../../Template typst/template.typ": (
  c-border, definition, exam, example, formula, note, separator, theorem, warning,
)
#import "@preview/fletcher:0.5.8" as fletcher: diagram, edge, node

= Lezione 18 del 20 novembre 2026

Riprendiamo con gli algoritmi di ricerca, in questa lezione guardiamo le ricerche con *euristica*, ovvero
un'informazione che ci permette di ottenere un risultato, quasi ottimale per grandi spazi di ricerca.

== Ricerca con euristica

Partiamo definendo cos'è un *euristica*:

#definition(name: "Euristica")[
  Informazione, o conoscenza, che può essere imperfetta sul problema che dobbiamo affrontare.

  Può permetterci di ottenere soluzioni anche su spazi di ricerca molto ampi.

  - Esempio: Carta di Mercatore
]

Come usiamo un'euristica? Dobbiamo definire 3 componenti:

#grid(
  columns: (1fr, auto),
  column-gutter: 1.5em,
  align: horizon,
  [
    - $g(n)$, costo effettivo dello stato corrente
    - $h(n)$, costo previsto per arrivare allo stato finale
    - $f(n)$, costo per arrivare allo stato finale. Detta anche funzione di valutazione
  ],
  figure(image("img/lezione18/diagramma_fn.svg", width: 70%), caption: [Esempio funzioni $g, h, f$.]),
)

La ricerca informata si basa su 3 principi:

- La strategia di ricerca.
- L'euristica.
- E la funzione di costo $f(n) = g(n)$ e $h(n)$.

#separator()

Un'euristica deve rispettare tutte le seguenti *proprietà*:

- *Ammissiblità*: non sovrastima mai il costo effettivamente necessario per raggiungere l'obiettivo.
  - $h(n)$ è ammissibile se $h(n) <= h^* (n) forall n$

- *Dominanza*:
  - $h_2$ domina $h_1$ se:
    - $h_2$ e $h_1$ sono ammissibili
    - $h_1(n) <= h_2(n) forall n$

#pagebreak()

- *Consistenza*:
  - $h(n)$ è consistente se $h(n) <= c(n, n') + h(n') forall (n, n')$

- *Monotonicità*:
  - $h(n)$ è *monotona* se $h(n) <= c(n, n') + h(n') forall n, n' in italic("SCS")(n)$

#figure(image("img/lezione18/diagramma_euristica.svg"), caption: [Diagramma euristica.])

#definition(name: "Ricerca ottimale")[
  Abbiamo una *ricerca ottimale* se:

  - Se $h(n)$ è ammissibile
  - Se l'algoritmo utilizzato è BEST-FIRST
  - Se $h(n)$ non viene mai pesato più di $g(n)$
  - Allora abbiamo una ricerca *ottimale*

  Formalmente vale: $f(n) <= f^* forall n$

  con $f^*$ il costo effettivo minimo, a partire da qualsiasi $x_0$ per arrivare al nodo finale.

]

- Se un'euristica è monotona, allora è ammissibile
- Se un'euristica è monotona, allora $f(.)$ non decresce, per cui vale: $f(n) <= f^* forall n$
- Se $h$ è non ammissibile la si puo rendere tale garantendone il vincolo di monotonicità
- Se $h_1$ domina $h_2$ tutti i nodi espansi usando BEST-FIRST e $h_1$ sono espansi usando $h_2$
- Ogni nodo $n'$ espanso da un algoritmo BEST-FIRST con $h$ ammissibile costruisce un percorso ottimo tra $n_0$ e $n'$

Nel caso in cui un'euristica non fosse ammissibile possiamo renderla tale *rilassando i vincoli* sugli operatori.

#pagebreak()

#example(name: "Rilassemento dei vincoli")[

  #let col = rgb("#3c3c8c")

  // Matrice del puzzle: usa `none` per la casella vuota
  #let puzzle = (
    (3, 7, 4),
    (6, 1, none),
    (5, 8, 2),
  )

  #let matrice = grid(
    columns: 3 * (1.2cm,),
    rows: 3 * (1.2cm,),
    stroke: 1.5pt + col,
    align: center + horizon,
    fill: (x, y) => if puzzle.at(y).at(x) == none { white } else { luma(190) },
    ..puzzle
      .flatten()
      .map(n => if n == none { [] } else {
        text(fill: col, weight: "bold", size: 16pt)[#n]
      }),
  )

  // Pallino numerato
  #let badge(n) = box(
    baseline: 20%,
    circle(
      width: 1.1em,
      inset: 0pt,
      fill: col,
      align(center + horizon, text(fill: white, size: 0.65em, weight: "bold")[#n]),
    ),
  )

  #let regole = (
    [A e B devono invertire le proprie posizioni],
    [B deve essere una casella vuota],
    [A e B devono essere confinanti],
    [Un solo movimento per volta],
  )

  #let elenco = grid(
    columns: (auto, 1fr),
    column-gutter: 0.6em,
    row-gutter: 0.9em,
    align: horizon,
    ..regole.enumerate().map(((i, r)) => (badge(i + 1), r)).flatten(),
  )

  Per spostare una tessera da A a B:

  #grid(
    columns: (auto, 1fr),
    column-gutter: 1.5cm,
    align: horizon,
    matrice, elenco,
  )

  - Possiamo rilassare tutti e 4 i vincoli: $h(n) = 1$, non abbiamo informazione
  - Rilassando 1, 2, 3: $h_1(n) = 7 arrow h_"fp"(n)$
  - Rilassando 1, 2: $h_2(n) = 17 arrow h_m(n)$
  - Non rilassare i vincoli vuol dire risolvere lo stesso problema
]

#exam(
  [Ricordarsi cosa vuol dire essere *monotona* e *ammissibile* per un'euristica. Attenzione che all'esame le lettere potrebbero essere cambiate.],
)

I vantaggi che ci portano le euristiche sono:

- Miglioramento dei tempi di ricerca
- Nella teoria, solo un'euristica come oracolo ci permette di eliminare la complessità esponenziale
  - *Constant Absolute Error*: $h^*(n) - h(n) = "costante" arrow "costo di ricerca linare" b dot d$
  - *Constant Relative Error*: $h^*(n) - h(n) = "dipende da" h^* arrow "costo di ricerca" b^d$
- La ricerca è asintoticamente cieca

Adesso iniziamo a vedere algoritmi di ricerca informata.

#pagebreak()

== Hill climbing

Nell'algoritmo di ricerca *Hill climbing* uisamo unicamente la funzione euristica.
Non abbiamo *backtracking*, non è ottimale, non è completo perché potremmo bloccarci in minimi locali.

== Ricerca greedy

È un tipo di ricerca BEST-FIRST che minimizza $f(n) = h(n)$.
Memorizza tutti i nodi della frontiera.

```C

if ( goal_test(x0 )== true ) return SUCCESS
else CODA.insert(x0 , h(x0))

do {

/* if (CODA.isEmpty()) return FAILURE */
nodo = CODA.remove(0)
figli[] = SCS(nodo)
CODA.insert(figli, h(figli))

} while ( goal_test(nodo) == false )

return SUCCESS

```

#figure(image("img/lezione18/albero_greedy.svg", width: 70%), caption: [Esempio di albero di ricerca greedy.])

La ricerca greedy non è una ricerca ottimale, non è completa e ha una complessità spaziale e temporale di $O(b^d)$

Si possono utilizzare dei miglioramenti per non ripetere gli stati:
- Check sulla coda dei nodi da espandere
- aggiunta di una tabella hash per nodi già espansi
- lista dei nodi espansi $arrow$ CLOSED
- lista dei nodi ancora da espandere $arrow$ OPEN

== BEST-FIRST ottimale: $A^*$

Un approccio BEST-FIRST è l'algoritmo $A^*$.


#definition(name: [Algoritmo $A^*$])[
  L'algoritmo $A^*$ prende come funzione di valutazione:
  $ f(n) = g(n) + h(n) $

  È un algoritmo ottimale e completo, ha una complessità spaziale e temporale di $O(b^d)$. È anche ottimamente efficiente.
]

```C

if ( goal_test(x0) == true ) return SUCCESS
else OPEN.insert(x0, g(x0)+h(x0))

do {

  if (OPEN.isEmpty()) return FAILURE

  nodo = OPEN.remove()
  CLOSED.insert(nodo)
  figli[] = SCS(nodo)

  for all figli{
   if ( (!OPEN.contains(figlio))
    /* se figlio `e in OPEN e ha f() minore, la si aggiorna*/
    AND if (!CLOSED.contains(figlio)) )
    OPEN.insert(figlio, g(figlio)+h(figlio) )
  }

} while ( goal_test(nodo)== false )

return SUCCESS

```

Per assurdo se $A^*$ espande da OPEN $gamma^*$ e $gamma_2$ non è la soluzione ottima:

#figure(image("img/lezione18/diagramma_astar.svg", width: 45%), caption: [Diagramma $A^*$.])

+ Per definizione $g(gamma_2) > f^*$, il costo per arrivare a $gamma_2$ è maggiore del costo ottimo.
+ Sia $n in Pi^*$, nodo foglia in OPEN
+ Se $h$ è ammissibile, allora $f(n) <= f^*$
+ $gamma_2$ viene preferito a $n$ quindi $f(n) >= f(gamma_2)$
+ Da 3 e 4 abbiamo che $f^* >= f(gamma_2)$
+ Dato che $gamma_2$ è finale, allora $h(gamma_2) = 0$ e $f(gamma_2) = g(gamma_2)$
+ Da 5 e 6 abbiamo che $f^* >= g(gamma_2)$ che contraddice il punto 1

- $Pi$, cammino generico
- $Pi^*$, cammino ottimo

Con questo dimostriamo che $A^*$ non può non espandere un goal ottimo.

#separator()

Per assurdo se $A^*$ restituisce una FAILURE o non dovesse terminare:

+ $A^*$ ritorna un insuccesso se OPEN è vuota
+ OPEN si svuota se nessuna foglia ha figli
+ Se esiste un $Pi$ tra $n_0$ e $gamma$ allora $forall n in Pi$ esiste un figlio
+ Da 2 e 3 si deriva che se esiste $Pi$ allora OPEN non si svuota e $A^*$ non ritorna un insuccesso
+ Se $Pi$ è di lunghezza finita allora $A^*$ termina anche con grafi infiniti grazie all'uso di $g(n)$, perché $g(n) <= "inf" quad forall n$
+ Per la completezza abbiamo due condizioni:
  - Costo di un $Pi$ infinito = inf
  - $Pi^*$ non infinito


#figure(image("img/lezione18/robot_navigation.svg", width: 80%), caption: [Confronto tra algoritmo greedy e $A^*$.])

#let wa_star = $italic("WA")^*$


== BEST-FIRST generale: #wa_star

Questa è una versione pesata dell'algoritmo $A^*$.

#definition(name: [Algoritmo #wa_star])[
  Abbiamo la funzione di valutazione definita come:

  $ f(n) = (1 - w) g(n) + w h(n) $

  Per diversi valori del peso $w$ otteniamo diversi tipi di ricerche:

  - $w = 0$, ricerca in ampiezza
  - $w = 0.5$, ricerca $A^*$
  - $w = 1$, ricerca greedy

  Per valori di $w < 0.5$ non ha senso l'approccio #wa_star, quindi:

  La funzione di valutazione diventa: $f(n) = g(n) + w h(n)$
  - Crescendo $w$ la ricerca diventa sempre più 'greedy'
  - Il costo delle soluzioni è limitato superiormente da $w C^*$
]

#figure(image("img/lezione18/wastar_pesi.svg", width: 70%), caption: [Esempio #wa_star con diversi valori per $w$.])

#pagebreak()

== Iterative Deepening $A^*$

L'algoritmo *Iterative Deepening* $bold(italic(A^*))$ è un'evoluzione dell'algoritmo $A^*$.

#definition(name: [Iterative Deepening $A^*$])[
  Ha uno spazio di ricerca lineare: $O(b d)$, ed eredita l'ottimalità di $A^*$ ed è completo.

  - Ha una soglia di costo $H$
  - La funzione di valutazione è definita come: $f(n) = g(n) + h(n)$
  - Ha la lista di nodi LIFO
  - Se $f(n) <= H$ si espande il nodo
  - Se la lista è vuota si ricomincia da capo la ricerca aggiornando la soglia $H$

]


Questo algoritmo presenta dei limiti come:

- Non è ottimamente efficiente:
  - Ripete i nodi delle iterazioni precedenti
  - Ripete nodi nella stessa iterazione

- Funziona solo se:
  - Il costo degli operatori del problema hanno un valore discreto e quasi costante
  - Le valutazioni euristiche hanno valore discreto
  - Altrimenti $O(b^(2d))$

#separator()

=== Miglioramenti ad $A^*$ e $"IDA"^*$

- $A^*$
  - A parità di $f(n)$, si deve preferire $italic("min")(h(n))$
  - Implementare OPEN con un array di hashtable

- $"IDA"^*$
  - Sfruttare l'informazione delle iterazioni precedenti
    - Espansione nodi: ordinamento dei figli

  - Tenere in memoria una transposition table dei nodi già visitati per evitare ripetizioni
    - $-40%$, di visite sul 15-puzzle


== Simplified Memory-Bounded $A^*$

La versione $"SMA"^*$ è un $A^*$ che adatta la ricerca alla quantità di memoria disponibile.

Se la memoria è esaurita si 'dimenticano' dei nodi n della frontiera e più in alto nell'albero si fa backup del minimo $f(n)$ dei nodi dimenticati.
Una volta completata l'espansione di $n$ si aggiorna $f(n)$ al minimo $f(.)$ osservato tra i nodi successori di n.
È ottimale se c'è memori sufficiente per il cammino risolutivo ottimale.

#figure(image("img/lezione18/sma_star.svg"), caption: [Esempio di uso $"SMA"^*$.])

== Bi-directional Heuristic Path Algorithm

Questo algoritmo compie due ricerche $A^*$ simultanee in direzioni opposte sfruttano due euristiche, una *forward* $h_f$ e una backward $h_b$

Questo metodo è simile a quello visto nella scorsa lezione dove si avviavano due ricerche uno dallo stato di partenza e una dal goal.

#figure(image("img/lezione18/front_to_end.svg", width: 70%), caption: [Ricerca con euristica front-to-end.])

Questo tipo di ricerca presenta un problema, utilizzare una sola ricerca $A^*$ risulta essere più efficiente dell'approccio bi-direzionale.
Questo perché le due ricerche vanno una attraverso l'altra, però senza garantire l'ottimalità della soluzione.

== Front-to-front perimeter search, $"BIDA"^*$

L'algoritmo $"BIDA"^*$ si basa su due step distinti:

- Una ricerca in ampiezza visita tutti i nodi atorno al target e poi vengono memorizzati i nodi della frontiera, *perimeter*, con i loro valori di $h^*$
- Ricerca $"IDA"^*$ forward usando front-to-front evaluation calcolate come:
  - $max(h_1(A)), min_(i in "frontier")(h(A, B_i) + k(B_i))$
  - Per maggior velocità i nodi 'non necessari' possono essere rimossi

#figure(image("img/lezione18/bidirezionale_h.svg"), caption: [Esempio di ricerca $"BIDA"^*$])

La perimeter search è efficiente solo in 2 casi:
- Quando $"IDA"^*$ è 'feasible', operatori a costo unitario
- Quando la soluzione ottima non è molto profonda

Si ottengono ottimi risultati con puzzle, ma pessimi risultati nel path finding.

== Ricerca online

La ricerca online differisce dalla ricerca offline poiché l'agente nella ricerca online siamo a conoscenza di $"SCS"(n)$, e dei suoi costi, solo quando si trova in $n$.
Nell'esempio qui sotto l'agente, senza lookahead, scopre ceh l'operatore UP porta da (1, 1) a (2, 1) solo dopo averlo applicato.

L'agente si muove con due scopi:
- Esplorare lo spazio
- Arrivare allo stato finale

Il costo è dato dalla somma degli operatori applicati in tutta l'esplorazione.

#figure(image("img/lezione18/griglia_3x3.svg", width: 40%), caption: [Esplorazione online.])

Un vantaggio della ricerca online è la possibilità di affrontare problemi in un ambiente dinamico, per esempio evitare ostacoli che si muovono all'interno dell'ambiente.

Come algoritmi online abbiamo Hill climbing, è una ricerca locale ma può essere utilizzata anche come algoritmo online, ha il difetto di bloccarsi in minimi locali.

Oppure Online Depth First Search, Online DSF; sfrutta la ricerca DSF con backtracking. Dobbiamo tenere traccia degli stati già visitati e di quelli da visitare.

=== Algoritmi online 'informati'

Abbiamo come algoritmo online informato l'algoritmo $"LRTA"^*$ (Learning Real-Time $A^*$):

#definition(name: [Algoritmo $"LRTA"^*$])[

  Sfrutta l'algoritmo Hill climbing, memoria e l'aggiornamento della funzione euristica.
  Sfrutta una tabella $H[S]$ dei costi aggiornati per ogni stato.
  Il criterio di aggiornamento è dato da $f(n) = g(n) + h(n)$

]

#figure(
  image("img/lezione18/lrta_esempio.svg", width: 80%),
  caption: [Esempio di $"LRTA"^*$, i valori all'interno dei cerchi corrispondono a $H[S]$.],
)

#separator()

L'algoritmo $"LRTA"^*$ ha le seguenti proprietà:

- In spazi 'sicuri' trova una soluzione in un tempo finito
- complessità $O(n^2)$
- Non è completo in spazi infiniti, a differenza di $A^*$
- È possibile dimostrare che il valore di $H[S]$ converge ad $h^* (s)$ durante il cammino
- Aumentando il lookahead migliora il cammino, ma aumento il costo computazionale per ogni passo, è necessario scegliere il buono trade-off
