#import "../../Template typst/template.typ": (
  c-border, definition, exam, example, formula, note, separator, theorem, warning,
)
#import "@preview/fletcher:0.5.8" as fletcher: diagram, edge, node

= Lezione 21 del 4 dicembre 2026

Nella scorsa lezione abbiamo accennato ad algoritmi genetici e metaeuristiche.
In questa lezione andiamo ad approfondire gli algoritmi genetici partendo da algoritmi ispirati a fenomeni naturali.

== Algoritmi ispirati a fenomeni naturali

La Natura offre una vasta gamma di capacità di ottimizzazione, per esempio i meccanismi evolutivi che portano alla creazione di esseri viventi che si adattano al loro habitat.
Abbiamo anche esseri viventi che sono estremamente semplici ma che in insieme riescono a svolgere compiti complessi, *intelligenza collettiva*

Molti di questi modelli sono *stocastici* e danno luogo ad algoritmi *randomizzati*.

#exam([Perché si applica la 'casualità' negli algoritmi di intelligenza artificiale?])

Questo tipo di algoritmi sono molto utilizzati e studiati sia dal punto di vista teorico che pratico, usando una rappresentazione *binaria* potremmo applicare questi algoritmi a qualsiasi problema di ottimizzazione.

Si basano sulla teoria darwiniana dell'evoluzione.

=== Selezione naturale e algoritmi genetici

#definition(name: "Selezione naturale")[
  Sopravvive chi si adatta meglio.

  - *Riproduzione*: formazione di nuovi individui che ereditano il patrimonio genetico dai genitori
  - *Mutazioni genetiche casuali*: indispensabili per l'evoluzione della specie
  - *Scopo*: ottenere popolazioni di individui adatti all'ambiente
]

Il funzionamento degli algoritmi genetici si basa su questi concetti:

- *Rappresentazione dei cromosomi*: metodo di codifica dell'informazione all'interno dell'algoritmo
- *Funzione di fitness*: assegnazione di un valore di bontà ad ogni cromosoma
- *Selezione*: selezione dei cromosomi in base alla funzione di fitness
- *Crossover*: creazione di una nuova discendenza a partire dai cromosomi selezionati
- *Mutazione*: eventuale modifica casuale dei valori nei cromosomi

Guardando più nel dettaglio:

#pagebreak()

#definition(name: "Rappresentazione")[
  - Gli individui sono rappresentati tramite il loro patrimonio genetico, *genotipo*.
  - Il cromosoma è una stringa di lunghezza fissa $L$.
  - Ogni simbolo, *gene*, è preso da un alfabeto finito di elementi, *alleli*.
  - Possibile presenza di vincoli: non tutte le stringhe rappresentano cromosomi validi.
]

#figure(image("img/lezione21/meiosi.svg", width: 70%), caption: [Esempio di rappresentazione genetica.])

#definition(name: "Fitness")[
  Si definisce una funzione di fitness $f$.

  Individui con un'alta fitness sono i più *adatti all'ambiente*: hanno maggiori probabilità di sopravvivere e di riprodursi.

  Lo scopo dell'algoritmo genetico è trovare individui, o l'individuo con la fitness maggiore.

  La fitness potrebbe essere diversa dalla funzione da massimizzare.
]

#definition(name: "Popolazione")[
  La popolazione viene *inizializzata* in un qualche modo, per esempio generando un numero $N$ di individui in maniera randomica.

  Successivamente la popolazione viene manipolata per un certo numero di generazione mediante: Selezione, riproduzione e mutazione.
]

== Operatori degli algoritmi genetici

#figure(image("img/lezione21/operatori_ga.svg", width: 70%), caption: [Operatori algoritmi gentici.])

=== Codifica

Per la codifica possiamo avere una codifica *binaria*, *ottale* e *esadecimale*.

#definition(name: "Codifica binaria")[
  #let bits = (1, 0, 0, 1, 0, 1, 0, 1, 1, 0)
  #align(center)[
    #grid(
      columns: bits.len() * (2.2em,),
      rows: 2.2em,
      stroke: 0.8pt + black,
      align: center + horizon,
      ..bits.map(b => [#b]),
    )
  ]

  - Facile implementazione e rapida esecuzione
  - L'accuratezza dipende dalla precisione della conversione
  - Per problemi che supportano la codifica binaria

  #note[
    È praticamente feature, selection con 1 scegliamo una feature, con 0 la scartiamo.
  ]
]

#definition(name: "Codifica ottale e esadecimale")[
  #let gruppo(valori) = grid(
    columns: valori.len() * (2em,),
    rows: 2em,
    stroke: 0.7pt,
    align: center + horizon,
    ..valori.map(v => [#v]),
  )

  #let a = ("3", "2", "5", "1", "5", "0", "0", "1", "7", "4")
  #let b = ("A", "2", "E", "B", "6", "9", "F", "3", "1", "C")

  #box(
    stroke: 0.7pt,
    inset: 0.4em,
    grid(
      columns: 2,
      column-gutter: 0.6em,
      gruppo(a), gruppo(b),
    ),
  )

  - Facile implementazione
  - Valore gene = numero ottale o esadecimale
  - Utilizzo limitato ad applicazioni ad hoc

]

#definition(name: "Codifica permutativa")[
  #let valori = (7, 4, 2, 6, 1, 8, 3, 9, 10, 5)

  #grid(
    columns: valori.len() * (2.2em,),
    rows: 2.2em,
    stroke: 0.8pt,
    align: center + horizon,
    ..valori.map(v => [#v]),
  )

  - Valore gene = posizione all'interno della sequenza
  - Utilizzata in problemi di ordinamento, come il travelling salesman problem

]

#definition(name: "Codifica ottale e esadecimale")[
  #let valori = ("0.5", "1.2", "2.0", "0.3", "1.6", "0.7", "0.5", "1.1", "2.9", "0.9")

  #grid(
    columns: valori.len() * (2.6em,),
    rows: 2.2em,
    stroke: 0.8pt,
    align: center + horizon,
    ..valori.map(v => [#v]),
  )

  - Valore gene = intero, reale, carattere...
  - Utilizzato in diverse applicazioni reali con valori complessi, per esempio la ricerca dei pesi per le reti neurali.

]

#note[
  L'addestramento di una rete neurale dove vogliamo minimizzare la funzione di loss $cal(L)$, è un problema di *ottimizzazione*.
]

#definition(name: "Codifica ad albero")[

  #figure(image("img/lezione21/codifica_ad_albero.svg", width: 70%), caption: [Codifica ad albero.])

  - Valore gene = nodo di un albero di funzioni o comandi
  - Utilizzato per programmazione evolutiva
]

#exam(
  answer: [No posso rappresentarlo anche come un albero.],
  [La rappresentazione del problema per algoritmi genetici può essere solo un array?],
)

#pagebreak()

=== Selezione

Diamo un'occhiata ai vari operatori di selezione.

#definition(name: "Roulette wheel")[
  Mappa i cromosomi su una ruota, assegnandogli una porzione proporzionale al loro valore di fitness, poi si effettua una selezione casuale 'girando la ruota'.

]

#figure(image("img/lezione21/chromosomes_pie.svg", width: 30%), caption: [Esempio di roulette wheel.])

È un metodo semplice e facile da implementare però c'è il rischio di una convergenza prematura influenzato dalla varianza nella funzione di fitness.

#separator()

#definition(name: "Rank")[
  È una variante della roulette wheel, in questo caso sfruttiamo il concetto di *rank*. I cromosomi vengono ordinati in base al valore di fitness e viene assegnata una porzione di ruota proporzionale alla posizione in classifica.

  Dati $n$ individui, il peggiore ha rank 1, il migliore ha rank $n$.
]

#figure(image("img/lezione21/chromosomes_pie2.svg", width: 30%), caption: [Esmepio di metodo rank.])

È un metodo che preserva la diversità della popolazione ma a discapito di una convergenza lenta ed è computazionalmente costoso.

#separator()

#definition(name: "Torneo")[
  + Selezionare $k$ = numero di cromosomi desiderati
  + Selezionare $j$ = numero di partecipanti al torneo
  + Selezionare $p$ = pressione selettiva (probabilità)
  + Effettuare un torneo con classifica basata su fitness
  + Selezionare un cromosoma in base a $p$: l'$i$-esimo classificato è selezionato con probabilità $p (1 - p)^(i - 1)$
  + Ripetere dal passo 4 finché non si hanno $k$ cromosomi
]

Il metodo di torneo permette di preservare la diversità nella popolazione ed è anche possibile eseguirlo in parallelo. Al crescere di $j$ perdiamo diversità nella popolazione.

#separator()

#definition(name: "Campionamento stocastico universale")[
  È  un'estensione del metodo della roulette con $k$ individui da scegliere, si posiziona un punto casuale sulla ruota ed altri $k - 1$ punti equidistanti tra loro.

]

#figure(image("img/lezione21/sus_fitness.svg", width: 70%), caption: [Esempio di campionamento stocastico univresale.])

È un metodo semplice e facile da implementare, però può portare a una convergenza prematura, non ha buone prestazioni su alcuni problemi, per esempio il TSP su grandi dimensioni.

#separator()

#definition(name: "Selezione di Boltzmann")[
  Si basa sull'entropia e metodi di campionamento, abbiamo una pressione di selezione controllata da un parametro $T$ che rappresenta la temperatura che varia continuamenente in base a un piano pre impostato.

  All'inizio avremo valori alti per $T arrow$ pressione selettiva bassa.
  Verso la fine avremo valori bassi per $T arrow$ pressione selettiva alta
]

Ci permette di mantenere la diversità nella popolazione con un alta precisione.
È computazionalmente oneroso ed è soggetto a perdita di informazione; si può sfruttare la selezione elitaria per compensare la perdita d'informazione.

#separator()

#definition(name: "Selezione ereditaria")[
  È un meccanismo ausiliario per migliorare le performance degli operatori di selezione: assicura che l'individuo migliore venga *sempre* selezionato per la creazione della generazione successiva, aggiungendo manualmente qualora il processo normale non lo selezioni.
]

#pagebreak()

=== Crossover
