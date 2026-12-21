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

=== Operatori di selezione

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

=== Operatori di crossover

#definition(name: "Punto singolo")[
  Avviene uno scambio di informazione genetica dai genitori a partire da un punto di sovrapposizione scelto casualmente.
  Una generalizzazione è utilizzare un crossover a $k$ punti.
]

#figure(image("img/lezione21/crossover_binario.svg", width: 70%), caption: [Esempio di crossover a punto singolo.])

È facile da implementare, ma è possibile ottenere una prole poco differenziata rispetto ai genitori.

#separator()

#definition(name: "Crossover uniforme")[
  Ogni gene di un genitore viene scambiato con una certa probabilità con l'elemento corrispondente dell'altro genitore.
]

#figure(image("img/lezione21/crossover_uniforme.svg", width: 70%), caption: [Esempio di crossover uniforme.])

Non abbiamo biasa nell'esplorazione e abbiamo anche un buon potenziale ricombinatorio.
È possibile ottenere una prole poco differenziata rispetto ai genitori.

#separator()

#definition(name: "Match parziale (PMX)")[
  + Scegli un segmento di P1 da copiare nel figlio
  + A partire dal primo punto di sovrapposizione, guarda quale elemento di P2 non è stato copiato
  + Per ciascuno di questi geni $i$ , guarda quale elemento $j$ è stato copiato da P1 al suo posto
  + Metti i nella posizione occupata da j in P2
  + Se la posizione occupata da j è già occupata da un altro valore k, metti i nella posizione occupata da k in P2
  + Ripeti finch ́e non trovi una posizione valida per i
  + Riempi le restanti posizioni del figlio con i valori corrispondenti da P2
]

Velocità di convergenza bilanciata.

#figure(image("img/lezione21/pmx_crossover.svg", width: 70%), caption: [Esempio di match parziale.])

#separator()

#definition(name: "Ordinato (OX)")[
  Si copia una o più parti di un genitore, andando a riempire le restanti posizioni con valori non già presenti presi dal secondo genitore, seguendo un criterio d'ordine, ad esempio l'ordine di comparsa.
]

#figure(
  image("img/lezione21/order_crossover.svg", width: 70%),
  caption: [Esempio di order-crossover, nel figlio le informazioni devono rispettare l'ordine in cui compaiono nei due genitori.],
)

Buona esplorazione nello spazio di ricerca a discapito di una perdita di informazione sugli individui delle generazioni precedenti.

#separator()

#definition(name: "Precedence preserving (PPX)")[
  Utilizza una maschera che specifica quale dei genitori dovrà contribuire all'$i$-esimo gene.
  Per ciascun gene della prole, va a prendere il primo gene del genitore in ordine di comparsa che non è ancora stato utilizzato all'interno del figlio.

]

Abbiamo una buona generazione della prole ma possiamo avere possibili ridondande.

#figure(image("img/lezione21/cruce_maschera.svg", width: 70%), caption: [Esempio di Precedence preserving.])

// no separator perché l'immagine copre un'intera pagina

#definition(name: "Shuffle")[
  + Mescola i geni di ciascun genitore secondo uno schema
  + Effettua crossover a punto singolo
  + Riordina i geni di ciascun genitore secondo lo schema usato nel passo 1
]

#figure(image("img/lezione21/shuffle_crossover.svg", width: 70%), caption: [Esempio di crossover shuffle.])

Lo shuffle aiuta con la diversificazione nella popolazione, il suo utilizzo è limitato.

#separator()

#definition(name: "Reduced Surrogate")[
  + Ispeziona i genitori e crea una lista di tutte le posizioni in cui i genitori hanno geni diversi
  + Seleziona un punto casuale tra quelli individuati
  + Effettua un crossover a punto singolo

]

#figure(image("img/lezione21/reduced_surrogate.svg", width: 70%), caption: [Esempio di reduced surrogate.])

Permette di mantenere la diversità nella popolazione e ha buone performance su problemi di ottimizzazione piccoli, questo a discapito di una convergenza prematura.

#separator()

#definition(name: "Crossover cycle")[
  + Individua i cicli nei genitori $P 1$ e $P 2$
  + Prendi il primo elemento $i$ di $P 1$ non ancora appartenente ad un ciclo
  + Guarda l'elemento $j$ di $P 2$ nella stessa posizione di $i$
  + Vai all'elemento di $P 1$ contenente lo stesso valore di $j$
  + Ripeti i passi 2 e 3 finché non torni ad $i$
  + Metti gli elementi del ciclo 1 appartenenti a $P 1$ nel primo figlio e quelli appartenenti a $P 2$ al secondo figlio
  + Metti gli elementi del ciclo 2 appartenenti a $P 2$ nel primo figlio e quelli appartenenti a $P 1$ al secondo figlio
  + Ripeti l'alternanza per ogni ciclo rimasto
]

#figure(image("img/lezione21/cycle_crossover.svg", width: 70%), caption: [Esempio di cross-over cycle.])

Il crossover cycle ci garantisce un'esplorazione senza bias ma a discapito di una convergenza prematura.

#separator()

Ovviamente tutte queste tecniche di crossover possono essere combinate per ottenere diversi risultati, sfruttando le potenzialità di un metodo in determinate circostanze.

#figure(image("img/lezione21/crossover_tecniche.svg"), caption: [Tecniche di crossover e combinazioni.])

#pagebreak()

=== Operatori di mutazione

#let blu = rgb("#b4c7e7")
#let rosso = rgb("#ff5050")

// Una riga di celle numerate
#let riga(valori, blu-idx: (), rosso-idx: (), scala: 1) = {
  let w = 22pt * scala
  let h = 20pt * scala
  stack(dir: ltr, ..valori
    .enumerate()
    .map(((i, v)) => {
      let c = if rosso-idx.contains(i) { rosso } else if blu-idx.contains(i) { blu } else { white }
      box(
        width: w,
        height: h,
        fill: c,
        stroke: 0.7pt * scala + black,
        align(center + horizon, text(size: 12pt * scala, str(v))),
      )
    }))
}

// Freccia a blocco tra i due array
#let freccia(scala: 1) = {
  let u = scala * 1pt
  polygon(
    fill: white,
    stroke: 1pt * scala + black,
    (0 * u, 6 * u),
    (28 * u, 6 * u),
    (28 * u, 0 * u),
    (44 * u, 12 * u),
    (28 * u, 24 * u),
    (28 * u, 18 * u),
    (0 * u, 18 * u),
  )
}

// Freccia curva del dislocamento (dalla cella `da` alla cella `a`)
#let salto(da, a, scala: 1) = {
  let w = 22pt * scala
  let hh = 20pt * scala
  let x1 = (da + 0.5) * w
  let x2 = (a + 0.5) * w
  place(top + left, dy: -hh, curve(
    stroke: 0.8pt * scala + black,
    curve.move((x1, hh)),
    curve.cubic((x1, 0pt), (x2, 0pt), (x2, hh)),
  ))
  place(top + left, dx: x2 - 3pt * scala, dy: -7pt * scala, polygon(
    fill: black,
    (0pt, 0pt),
    (6pt * scala, 0pt),
    (3pt * scala, 7pt * scala),
  ))
}

// Un esempio completo: array prima -> freccia -> array dopo
#let esempio(
  sx,
  dx,
  blu-sx: (),
  blu-dx: (),
  rosso-sx: (),
  rosso-dx: (),
  salto-da-a: none,
  scala: 1,
) = pad(
  top: if salto-da-a != none { 20pt * scala } else { 0pt },
  grid(
    columns: 3,
    column-gutter: 14pt * scala,
    align: horizon,
    box({
      riga(sx, blu-idx: blu-sx, rosso-idx: rosso-sx, scala: scala)
      if salto-da-a != none { salto(..salto-da-a, scala: scala) }
    }),
    freccia(scala: scala),
    riga(dx, blu-idx: blu-dx, rosso-idx: rosso-dx, scala: scala),
  ),
)

// ---- I tre esempi (cambia `scala` per ognuno) ----

#definition(name: "Dislocamento")[
  // Dislocamento
  #esempio(
    (7, 4, 2, 6, 1, 8, 3, 9, 10, 5),
    (7, 4, 2, 8, 3, 9, 6, 1, 10, 5),
    blu-sx: (5, 6, 7),
    rosso-sx: (2,),
    blu-dx: (3, 4, 5),
    rosso-dx: (2,),
    salto-da-a: (6, 2),
    scala: 0.8,
  )
]

#definition(name: "Inversione")[
  // Inversione
  #esempio(
    (7, 4, 2, 6, 1, 8, 3, 9, 10, 5),
    (7, 4, 2, 3, 8, 1, 6, 9, 10, 5),
    blu-sx: (3, 4, 5, 6),
    blu-dx: (3, 4, 5, 6),
    scala: 0.8,
  )
]

#definition(name: "Scramble")[


  // Scramble
  #esempio(
    (7, 4, 2, 6, 1, 8, 3, 9, 10, 5),
    (7, 4, 8, 1, 6, 3, 2, 9, 10, 5),
    blu-sx: (2, 3, 4, 5, 6),
    blu-dx: (2, 3, 4, 5, 6),
    scala: 0.8,
  )
]

//#figure(image("img/lezione21/operatori_mutazione.svg", width: 70%), caption: [Operatori di mutazione.])

Un problema da affrontare quando si usano gli operatori di mutazione è quanto deve mutare il cromosoma affinché sia un buon risultato?

== Algoritmi genetici - varianti

#definition(name: "Binary coded genetic algorithm")[
  È  la variante più nota, si basa sulla rappresentazione binaria dei cromosomi.
  Ha un'implementazione veloce ma richiede di convertire il problema in formato binario.

  Ha una bassa precisione
]

#separator()

#definition(name: "Real coded genetic algorithm")[
  Ha una rappresentazione basata su valore, ovvero sui numeri reali. È un algoritmo semplice, robusto, efficiente ed accurato.

  Presenta una convergenza prematura ed è necessario definire gli operatore di crossover e di mutazione.
]

#separator()

#definition(name: "Multi-Objective gentic algorithm")[
  È stato ideato per problemi di ottimizzazione multiobiettivo.
  Come obiettivo ha quello di convergenza, diversità e copertura.

  Esistono due varianti:
  - Basati su Pareto: si basano sul concetto di efficienza paretiana ma hanno performance scarse su problemi reali.
  - Basati su decomposizione: decompongono il problema in sottoproblemi più semplici, i sottoproblemi sono risolvibili in parallelo. È possibile la cooperazione tra sottoproblemi simili mediante scambio di soluzioni.
]

#separator()

#definition(name: "Hybrid genetic algorithm")[
  È  una combinazione dell'algoritmo genetico (GA) e altre tecniche.

  Come obiettivo ha quello di creare un algoritmo efficiente ed efficace mantenendo i punti forti dei singoli componenti.

  Esempi:
  - GA + logica fuzzy, item GA + ricerca locale (TS, SA, ...)
  - GA + *intelligenza di sciame* (ACO, PSO, ...)

]

== Intelligenza di sciame (Swarm intelligence)

Gli algoritmi che sfruttano il concetto di *intelligenza di sciame* sono algoritmi che si basano sul comportamento di *insetti o animali*, ad esempio le formiche, api o piccioni.

Presentano due fasi:
- *Esplorativa*: esplorano individualmente lo spazio di ricerca aumentando la loro conoscenza.
- *Meccanismo di condivisione*: condividono la conoscenza acquisita con gli altri membri. Permette di far dirigere lo sciame verso posizioni migliori, nel nostro caso verso una soluzione con caratteristiche migliori.

Un esempio di algoritmi di swarm intelligence abbiamo:

- Ant Colony Optimization (ACO)
- Particle Swarm Optimization (PSO)
- Artificial Bee Colony (ABC)
- Pigeon Insiperd Optimization (PIO)

#pagebreak()

== Ant Colony Optimization

Algoritmi che usano le popolazioni di formiche per risolvere problemi di ottimizzazione in uno spazio di ricerca a grafo completo.

Partendo da un grafo:
- Ogni formica può muoversi lungo gli archi che connettono due nodi
- Ad ogni arco è associato un livello di *feromone*
- Il percorso fatto da una formica rappresenta una *soluzione*, valutata con una funzione di *fitness*
- La bontà della soluzione fa aggiornare il feromone
- Le successive formiche saranno attratte dagli archi con più feromone

#figure(image("img/lezione21/grafo_formica.svg", width: 70%), caption: [Esempio ant colony Optimization.])

=== ACO per feature selection

Ogni feature viene rappresentata da un nodo del grafo. Ad ogni iterazione un insieme di formiche costruisce simultaneamente il proprio sottoinsieme di feature:
- Una formica inizia con un nodo casuale
- Per una formica al nodo $i$, il prossimo nodo è deciso dalla probabilità:

$
  p_(i,j) = cases(
    (tau_(i,j)^alpha dot nu_(i,j)^beta) / (sum_(k in J_i) tau_(i,k)^alpha dot nu_(i,k)^beta) & "per" j in J_i,
    0 & "altrimenti"
  )
$

- $J_i$, insieme dei vicini di $i$ non ancora visitati
- $tau_(i,j)&^alpha$ e $nu_(i, j)^beta$, sono rispettivamente il feromone e una informazione euristica associati all'arco $i dash j$ controllati dai parametri $alpha$ e $beta$

- Questo procedimento si ripete finchè un criterio di terminazione non è soddisfatto.

Un problema di ACO come feature selection è una convergenza prematura, si possono modificare le regole di aggiornamento del feromone e del valore euristico. Oppure un bilanciamento tra fase di exploration/exploitation

Per ridurre la complessità si sfruttano le seguenti tecniche:

- Livello di feromone e valore euristico assegnati a ciascun nodo
- Si forza un ordine tra le feature
- Raggruppando per similarità le feature

Alte tecniche di aggioranmento dei parametri possono essere:

- Valore feromone e valore euristico calcolati sulla percentuale di guadagno
- Valore euristico come misura di similarità
- Valore euristico calcolato attraverso la correlazione di Pearson

=== ACO per feature selection con rappresentazione binaria

Possiamo formulare la feature selection con ACO tramite un insieme di decisioni binarie. Ogni feature come sue sottonodi:
- Sottonodo 0, feature non selezionata
- Sottonodo 1, feature selezionata

Quindi tra due feature abbiamo quattro archi.

#figure(
  image("img/lezione21/aco_fs_binario.svg", width: 70%),
  caption: [ACO con rappresentazione binaria per feature selection.],
)

Riassumendo l'algoritmo ACO:

Per la rappresentazione standard:

- il feromone e i valori euristici sono definiti tra due feature
- Nel mondo reale interazioni tra tre o più feature sono comuni
- Multi-objective: sono poco studiati

- Richiede un criterio di terminazione
- Spazi di ricerca limitati

Per rappresentazione binaria:

- Non necessita di un criterio di terminazione
- Grande spazio di ricerca avendo quattro archi che connettono coppie di feature


== Particle Swarm Optimization (PSO)

Originariamente è stato implementato per l'ottimizzazione numerica, utilizza uno sciame di particelle che si muovono simulando uno stormo di uccelli.
Ogni particella rappresenta una possibile soluzone.

#figure(
  image("img/lezione21/superficie_particelle.svg", width: 70%),
  caption: [Esempio di particle swarm optimization.],
)

Ogni particella si muove liberamente all'interno dello spazio di ricerca.
Ad ogni iterazione, la posizione viene aggiornata utilizzando il concetto di *velocità* che considera:

- $g_"best"$: la migliore soluzione globale
- $p_"best"$: la migliore soluzione personale

La topologia descrive il sottoinsieme di particelle prese in considerazione durante l'aggiornamento della posizione, per esempio totalmente connessa, kNN...

Ad ogni iterazione la posizione viene aggiornata utilizzando al velocità:

$ V = w V + phi_p r_p (p_(italic("best")) - x) + phi_g r_g (g_(italic("best")) - x) $

Dove:

- $w$, valore di inerzia
- $V$, velocità attuale
- $x$, posizione attuale
- $phi_p$, coefficiente cognitivo
- $phi_g$, coefficiente sociale
- $r_p, r_g in U(0, 1)$

PSO può essere utilizzato sia per feature selection che per ottimizzazioni multi-obiettivo.

#pagebreak()

== Artificial Bee Colony

#exam([Artificial Bee Colony non è mai nelle domande d'esame.])

Ha tre componenti principali:

- *Risorse*: la cui qualità viene espressa da un valore (fitness)
- *Api employed*: associate ad una risorsa
- *Api unemployed*: in ricerca di risorse, possono essere:
  - onlooker: usano informazioni dell'alveare
  - scout: si muove randomicamente

Abbiamo due comportamenti principali:

- *Assunzione o recruitment* di una risorsa
- *Abbandono* di una risorsa

Come meccanismo di condivisione usano la *danza*.

#figure(image("img/lezione21/abc_diagramma.svg", width: 90%), caption: [Schema Artificial Bee Colony.])

ABC può essere utilizzato anche per feature selection.

#pagebreak()

=== Processo di selezione

La selezione avviene con 4 processi di selezione:

- Selezione (probabilistica) globale delle regioni più promettenti da parte delle onlooker :
  $ p_i = (italic("fit")_i) / (sum_(n=1)^(italic("SN")) italic("fit")_i) $
- Selezione (probabilistica) locale delle nuove risorse candidate nel vicinato di una risorsa:
  $ V_(i j) = x_(i j) + phi_(i j) (x_(i j) - x_(k j)) $
- Scelta greedy nella valutazione di quale risorsa usare (vecchia soluzione o nuova candidata);
- Selezione randomica di una nuova risorsa fatta dalle scout:
  $ x_i^j = x_(italic("min"))^j + U(0, 1) (x_(italic("max"))^j - x_(italic("min"))^j) $

#separator()

#exam(
  answer: [
    La casualità permette di modellare comportamenti quasi umani, per esempio se l'algoritmo giocando a carte o a tris facesse sempre le stesse mosse sarebbe piuttosto prevedibile, mentre un essere umano a ogni partita può cambiare strategia.

    Permette di uscire da ottimi locali nel caso degli algoritmi di ricerca, allontanandosi con una quantità scelta randomicamente dall'ottimo locale.

    Si usa anche nell'addestramento delle reti, pesi iniziali casuali alla rete permettono ai neuroni di evitare di imparare la stessa cosa.

    Negli algoritmi MCTS (Montecarlo Tree Search) permettono di stimare quanto sia buono un possibile stato senza doverlo per forza esplorare.

    Questo comporta che i risultati possano variare da un esecuzione all'altra, quindi conviene fissare il seed del generatore casuale.

    Infine, ci sono algoritmi che si basano su fenomeni naturali dove la 'casualità' ricopre un ruolo fondamentale: algoritmi  genetici, simulated annealing.
  ],
  [Perché si utilizza la randomicità negli algoritmi di intelligenza artificiale?],
)
