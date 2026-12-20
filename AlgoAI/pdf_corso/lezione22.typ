#import "../../Template typst/template.typ": (
  c-border, definition, exam, example, formula, note, separator, theorem, warning,
)
#import "@preview/fletcher:0.5.8" as fletcher: diagram, edge, node, shapes

= Lezione 22 del 11 dicembre 2026

Questa è l'ultima lezione del corso; in questa lezione vediamo la *teoria dei giochi*,
argomento che si collega sempre ad algoritmi di ricerca e problem solving.

== Teoria dei giochi

Partendo dal concetto di problem solving, introduciamo il concetto di *game playing*, ovvero andiamo a presentare il dominio del problema a più agenti in competizione.

#definition(name: "Teoria della decisione")[
  Consiste nell'analizzare il comportamento individuale le cui azioni hanno effetto diretto, per esempio come le scommesse e il mondo dei puzzle.
]

#definition(name: "Teoria dei giochi")[
  Consiste nell'analizzare il comportamento individuale le cui azioni hanno effetto che *dipende* dalle scelte degli altri; mondo dei giochi a più giocatori.
]

Nella teoria dei giochi possiamo classificare i giochi in base alle *condizioni di scelta*:

- Giochi con informazione *perfetta*:
  - Gli stati del gioco sono completamente espliciti agli agenti

- Giochi con informazione *imperfetta*:
  - Gli stati del gioco sono solo parzialmente esplicitati

- Classificazione secondo effetti della scelta:
  - Giochi *deterministici*:
    - Gli stati sono determinati unicamente dalle azioni degli agenti
  - Giochi *stocastici*:
    Gli stati sono determinati anche da fattori esterni, come il lancio dei dadi


#align(center)[
  #table(
    columns: (1fr, 1.35fr, 1.45fr),
    align: left + top,

    table.header([], [Informazione Perfetta], [Informazione Imperfetta]),

    [Giochi deterministici], [Scacchi, Go, Dama, \ Otello, Forza4], [MasterMind (è un gioco o un puzzle?)],

    [Giochi stocastici], [Backgammon, Monopoli], [Scarabeo, Bridge, Poker… (giochi di carte), Risiko],
  )
]


Esitono anche altri tipi di classificazioni:

- Per numero di giocatori
- Politica del turno di gioco
  - Diacronia, turni definiti o indefiniti
  - Sincronia

- Ambienti discreti o continui
- Ambienti statici o dinamici
- Ambienti episodici o sequenziali
- Giochi a somma zero

#note[
  L'uomo agisce in un ambiente continuo, dinamico, sequenziale a scelte sincrone e con informazione imperfetta.
]

== Giochi e problem solving

Nelle lezioni precedenti abbiamo visto gli algortimi di ricerca per affrontare problemi di ricerca.
Possiamo analizzare un gioco come un problema di ricerca anche se è multiagente?

Per esempio negli scacchi possiamo definire tutte le componenti di un problema e trovare una soluzione che ci porti allo scacco matto esplorando lo spazio di ricerca:

- $X$, tutti gli stati della scacchiera
- $X_0$, stato iniziale del gioco
- $"SCS"(x)$, le mosse legali ad uno stato $x$
- $T(x)$, scacco matto
- $g$, numero di mosse

Andando a modellare gli scacchi come un problema di ricerca abbiamo dei limiti, per esempio $g$ non è determinante. Le mosse legali ad uno stato $x$, $"SCS"(x)$, è sotto controllo solo per metà delle mosse, e spesso non è reversibile.

Lo stato di terminazione, $T(x)$, non è sufficiente a definire lo stato di terminazione, serve una *funzione di utilità* sulla terminazione, per esempio la vittoria ci darà 1 punto, la patta 0 e al sconfitta -1.

L'obiettivo dell'agente è definire una strategia che raggiunga $T(x) = 1$.

#separator()

In un gioco a informazione perfetta come in  uno schema classico di ricerca dobbiamo considerare che esiste un avversario da simulare e che il suo obiettivo sia quello di minimizzare le nostre possibilità di vincita.

Dunque abbiamo un albero di ricerca che si sviluppa su due giocatori, noi avremo l'obiettivo di massimizzare la nostra probabilità di vittoria, mentre l'avversario ha l'obiettivo di minimizzare la nostra.

L'obiettivo è raggiungere uno stato terminale di quest'albero con la massimizzazione dell'utilità (o probabilità di vittoria in questo caso).
Se l'avversario *inizia per primo* lui avrà l'obiettivo di *massimizzare*, mentre noi quello di *minimizzare*.

#let ib_min = $bold(italic(min))$
#let ib_max = $bold(italic(max))$

== Algoritmo minimimax

Nei giochi ad informazione perfetta possiamo ottenere la strategia perfetta con una ricerca esaustiva.

#definition(name: "Algoritmo minimax")[
  Andiamo a costruire l'albero dell emosse fino ai nodi terminali.

  Applichiamo una funzione di utilità $bold(U(x))$ ai nodi terminali.

  Si usano i valori per calcolare l'utilità dei nodi superiori:
  - $U("nodo"_"sup") = #ib_max U("nodo"_"inf")$ se la mossa spetta a $#ib_max$
  - $U("nodo"_"sup") = #ib_min U("nodo"_"inf")$ se la mossa spetta a $#ib_min$

  - È un algoritmo *completo* su grafi finiti.
  - È ottimale se $min$ è ottimale
  - Se $min$ non è ottimale non si può garantire l'ottimalità
  - Ha complessità spaziale $O(b m)$, perché la ricerca è in profondità

]

#let max-node(pos, val, fill: luma(220)) = node(
  pos,
  val,
  shape: shapes.triangle,
  fill: fill,
  stroke: 1pt + black,
  radius: 11pt,
  name: str(pos.at(0)) + "-" + str(pos.at(1)),
)

#let min-node(pos, val, fill: luma(220)) = node(
  pos,
  val,
  shape: shapes.triangle.with(dir: bottom),
  fill: fill,
  stroke: 1pt + black,
  radius: 11pt,
  name: str(pos.at(0)) + "-" + str(pos.at(1)),
)

#let leaf(pos, val) = node(
  pos,
  val,
  shape: shapes.circle,
  fill: luma(195),
  stroke: 1pt + black,
  radius: 9pt,
  name: str(pos.at(0)) + "-" + str(pos.at(1)),
)

#figure(
  scale(
    75%,
    diagram(
      spacing: (0.45cm, 1.3cm),
      edge-stroke: 1pt + black,
      mark-scale: 80%,

      // Livello 0 (MAX - radice)
      max-node((8.75, 0), [3], fill: orange),

      // Livello 1 (MIN)
      min-node((3, 1), [-4]),
      min-node((8.75, 1), [3]),
      min-node((13.6, 1), [1]),

      // Livello 2 (MAX)
      max-node((1.5, 2), [1]),
      max-node((4.5, 2), [-4]),
      max-node((7.25, 2), [3]),
      max-node((10.25, 2), [5]),
      max-node((12.5, 2), [4]),
      max-node((14.75, 2), [1]),

      // Livello 3 (MIN)
      min-node((0.5, 3), [-4]),
      min-node((2.5, 3), [1]),
      min-node((4, 3), [-4]),
      min-node((5, 3), [-5]),
      min-node((6.5, 3), [3]),
      min-node((8, 3), [-2]),
      min-node((9.5, 3), [-1]),
      min-node((11, 3), [5]),
      min-node((12.5, 3), [4]),
      min-node((14, 3), [1]),
      min-node((15.5, 3), [-4]),

      // Livello 4 (Foglie)
      leaf((0, 4), [-4]),
      leaf((1, 4), [1]),
      leaf((2, 4), [6]),
      leaf((3, 4), [1]),
      leaf((4, 4), [-4]),
      leaf((5, 4), [-5]),
      leaf((6, 4), [4]),
      leaf((7, 4), [3]),
      leaf((8, 4), [-2]),
      leaf((9, 4), [-1]),
      leaf((10, 4), [3]),
      leaf((11, 4), [5]),
      leaf((12, 4), [4]),
      leaf((13, 4), [6]),
      leaf((14, 4), [1]),
      leaf((15, 4), [-2]),
      leaf((16, 4), [-4]),

      // Archi L0 -> L1
      edge((8.75, 0), (3, 1), "->"),
      edge((8.75, 0), (8.75, 1), "->", stroke: 1.2pt + red),
      edge((8.75, 0), (13.6, 1), "->"),

      // Archi L1 -> L2
      edge((3, 1), (1.5, 2), "->"),
      edge((3, 1), (4.5, 2), "->"),
      edge((8.75, 1), (7.25, 2), "->"),
      edge((8.75, 1), (10.25, 2), "->"),
      edge((13.6, 1), (12.5, 2), "->"),
      edge((13.6, 1), (14.75, 2), "->"),

      // Archi L2 -> L3
      edge((1.5, 2), (0.5, 3), "->"),
      edge((1.5, 2), (2.5, 3), "->"),
      edge((4.5, 2), (4, 3), "->"),
      edge((4.5, 2), (5, 3), "->"),
      edge((7.25, 2), (6.5, 3), "->"),
      edge((7.25, 2), (8, 3), "->"),
      edge((10.25, 2), (9.5, 3), "->"),
      edge((10.25, 2), (11, 3), "->"),
      edge((12.5, 2), (12.5, 3), "->"),
      edge((14.75, 2), (14, 3), "->"),
      edge((14.75, 2), (15.5, 3), "->"),

      // Archi L3 -> L4
      edge((0.5, 3), (0, 4), "->"),
      edge((0.5, 3), (1, 4), "->"),
      edge((2.5, 3), (2, 4), "->"),
      edge((2.5, 3), (3, 4), "->"),
      edge((4, 3), (4, 4), "->"),
      edge((5, 3), (5, 4), "->"),
      edge((6.5, 3), (6, 4), "->"),
      edge((6.5, 3), (7, 4), "->"),
      edge((8, 3), (8, 4), "->"),
      edge((9.5, 3), (9, 4), "->"),
      edge((9.5, 3), (10, 4), "->"),
      edge((11, 3), (11, 4), "->"),
      edge((12.5, 3), (12, 4), "->"),
      edge((12.5, 3), (13, 4), "->"),
      edge((14, 3), (14, 4), "->"),
      edge((15.5, 3), (15, 4), "->"),
      edge((15.5, 3), (16, 4), "->"),
    ),
    reflow: true,
  ),
  caption: [Esempio di algoritmo minimax.],
)

Questo algoritmo funziona se l'avversario gioca ogni mossa per vincere, non tiene conto del fatto che magari l'avversario possa commettere errori.
Di conseguenza, nel caso in cui l'avversario non giochi più per vincere l'algoritmo non è più utile.

Negli scacchi, purtroppo non possiamo utilizzare l'algoritmo minimax, questo perché la complessità temporale negli scacchi è di circa $35^100$, il che renderebbe esplorare l'intero spazio di ricerca impossibile.
In problemi reali non è utilizzabile minimax, quindi è utile solo come base teorica.

=== Minimax con taglio di profondità

Possiamo sfruttare un taglio di profondità definendo una soglia massima per l'esplorazione che dipende dalla memoria e dal tempo disponibile.
Per valutare l'utilità dei nodi foglia serve una *funzione di valutazione*, cioè un'*euristica*.
Facciamo risalire fino alla radice le stime usando minimax per poi effettuare la scelta.

Come euristiche abbiamo:

- *Funzioni lineari pesate*: funzioni del tipo: $w_1 f_1 + w_2 f_2 + dots + w_n f_n$
  - Per gli scacchi possiamo avere: 1 $times$ pedone; 3 $times$ alfiere; 3 $times$ cavallo; 5 $times$ torre; 9 $times$ regina

I vantaggi di questo approccio con le funzioni lineari pesate è che ci permettono avere calcoli rapidi a discapito di una povera espressività, per esempio il cavallo è forte nelle aperture e al centro, mentre l'alfiere è molto più forte nelle chiusure.

- *Funzioni non lineari*: ottenute da learning, ma come si definiscono i target?

=== Minimax con taglio agli stati quiescenti

Definiamo la quiescenza come:

#definition(name: "Quiescenza")[
  Una proprietà di uno stato la cui euristica di utilità non varia molto con l'applicazione degli operatori.
]

Una volta arrivati alla profondità di *taglio*:

- Per i nodi foglia *quiescenti* si applica il taglio
- Per i nodi *non quiescenti* si approfondisce l'albero con una ricerca di quiescenza
- Al termine della ricerca si applica il taglio

Questo approccio ha i suoi limiti:

Vogliamo arrivare a profondità 6 in una partita di scacchi con 3 mosse $#ib_max$ e 3 $#ib_min$:
- $b = 35$, numero di nodi = $35^6 arrow 1.85 dot 10^9$
- Con un calcolatore veloce in grado di eseguire $10^6$ mosse al secondo ci vogliono 30 minuti, ottenendo un giocatore mediocre

=== Alfa-beta pruning

È possibile ottenere la mossa $#ib_max$ senza osservare esaustivamente l'albero, perché:
- Dato $U(n_0) = alpha arrow$ l'utilità minimax del nodo $n_0$ su cui sceglie $#ib_max$
- Affinché la scelta conclusiva di $#ib_max$ sia $!= alpha$ almeno 1 nodo $n$ (fratello di $n_0$) deve avere $U(n) > alpha$
- Quindi: appena un successore di $n$ possiede $U(n') <= alpha$ il sottoalbero restante può essere potato

Lo stesso discorso vale nel caso in cui cerchiamo una mossa $min$.

Nella ricerca nell'albero si usano 2 variabili:

- $alpha$, valore maggiore di $#ib_max$ al tempo attuale
- $beta$, valore minore di min al tempo attuale

Calcolando $#ib_max$ si pota il sottoramo di un nodo se un suo figlio ha valore inferiore ad $alpha$; se invece tutti i figli hanno valore maggiore il minimo diventa $alpha$.

Calcolando $#ib_min$ si pota il sottoramo di un nodo se un suo figlio ha valore maggiore di $beta$; se invece tutti i figli hanno valore minore il massimo diventa $beta$.

L'efficacia della potatura dipende dall'ordinamento dei nodi.



```C

MAX-VALUE(nodo, α, β)
    if CUTOFF-TEST(nodo) then return EVAL(nodo)
    v ← -∞
    for all figli in SCS(nodo) {
        v ← max(v, MIN-VALUE(figlio, α, β))
        if v ≥ β then return v
        α ← max(v, α)
    }
    return v                                    V = utilità del nodo
─────────────────────────────────────────────────────────────────────────
MIN-VALUE(nodo, α, β)
    if CUTOFF-TEST(nodo) then return EVAL(nodo)
    v ← +∞
    for all figli in SCS(nodo) {
        v ← min(v, MAX-VALUE(s, α, β))
        if v ≤ α then return v
        β ← min(v, β)
    }
    return v

```
#separator()

Ci sarebbero anche altri problemi da affrontare come:

- Problema dell'orizzonte
- Eccessiva fiducia nell'euristica
- Eventi stocastici
- Giochi multiplayer
- Branching factor e potenza di calcolo

#pagebreak()

== Problema dell'orizzonte

Un lungo periodo di quiescenza può precedere un rapido ed inevitabile peggioramento dell'utilità. Se il taglio in profondità è avvenuto in questa 'zona', valuta positivamente uno stato che è invece disastroso.

#figure(image("img/lezione22/problema_orizzonte.svg"), caption: [Problema dell'orizzonte.])

== Eccessiva fiducia nell'euristica

Una valutazione molto irregolare fra i nodi 'fratelli' è rischiosa, soprautto se usiamo Alpha-Beta. Ci servirebbe un'ulteriore ricerca nel sottoramo per accetarsi della bontà della valutazione.

#figure(
  image("img/lezione22/diagramma_fiducia_euristica.svg", width: 70%),
  caption: [Esempio di eccessiva fiducia nell'euristica.],
)

== Alberi di ricerca ExpectiMAX

In alcuni casi non siamo a conoscenza di quale possa essere il risultato di un'azione, per esempio nel solitario non siamo a conoscenza della carta successiva, o in Pacman i fantasmi agiscono in modo casuale.

In questo caso possiamo applicare una ricerca di tipo expectiMAX:

- Cambia i nodi, come i nodi $#ib_min$, eccetto che l'outcome è casuale
- Calcola le utilità attese
- Scegli i nodi $#ib_max$ come in minimax
- I nodi cambiati prendono la media di valore dei figli

#figure(image("img/lezione22/expectiMAX.svg", width: 40%), caption: [Esempio di albero expectiMAX.])

== Utilità massima attesa

#definition(name: "Principio di utilità massima attesa")[
  Un agente dovrebbe scegliere l'azione che massimizza la sua utilità attesa, data la sua conoscenza.

  - Processo generale per il processo decisionale
  - Spesso preso come definizione di razionalità
]

Un richiamo del concetto di Probabilità:
- *oggettivista / frequentista*:
  - Medie su esperimenti ripetuti
  - Per esempio. stima empiricamente P(pioggia) dall'osservazione storica
  - Affermazione su come andranno gli esperimenti futuri (nel limite)
  - Nuove evidenze cambiano la classe di riferimento
  - Fa pensare a eventi intrinsecamente casuali, come tirare i dadi
- *soggettivista/bayesiana*:
  - Gradi di convinzione sulle variabili non osservate
  - Per esempio, la convinzione di pacman che il fantasma girerà a sinistra, dato lo stato
  - Impara spesso le probabilità dalle esperienze passate (più avanti)
  - Nuove prove aggiornano le convinzioni (più avanti)

=== Valore atteso e utilità

#definition(name: "Valore atteso")[
  Il valore atteso di una funzione è il suo output medio, ponderato da una data distribuzione sugli input
]

#definition(name: "Utilità")[
  Le utilità sono funzioni dai risultati a numeri reali che descrivono le preferenze di un agente.

  - Teorema: qualsiasi insieme di preferenze tra i risultati può essere riassunto come funzione di utilità, a condizione che le preferenze soddisfino determinate condizioni.

  In generale, scriviamo algoritmi in cui le utilità sono implicite e invece emergono le azioni.
]

== Ricerca ExpectiMAX

Nella ricerca ExpectiMAX abbiamo un modello probabilsitico di come la volontà dell'aversario, o dell'ambiente, può comportarsi in qualsiasi stato.

- Il modello potrebbe essere una semplice distribuzione uniforme, tiro di un dado.
- Il modello potrebbe essere sofisticato e richiedere una grande quantità di calcolo.
- Abbiamo un nodo per ogni risultato fuori dal nostro controllo: avversario o ambiente.
- Il modello può portare anche a probabili azioni contraddittorie.

Avere una convinzione probabilistica sull'azione di un agente non significa che quell'agente sta lanciando delle monete.

#grid(
  columns: (1fr, 1fr),
  column-gutter: 1em,
  align: (auto, horizon),
  [
    ```C
    def value(s)
      if s is a max node return maxValue(s)
      if s is an exp node return expValue(s)
      if s is a terminal node return evaluation(s)

    def maxValue(s)
      values = [value(s') for s' in successors(s)]
      return max(values)

    def expValue(s)
      values = [value(s') for s' in successors(s)]
      weights = [probability(s, s') for s' in successors(s)]
      return expectation(values, weights)
    ```
  ],
  [
    #figure(image("img/lezione22/expctiMAX_pacman.svg", width: 70%))
  ],
)
#pagebreak()
== Algoritmo $"MAX"^N$
