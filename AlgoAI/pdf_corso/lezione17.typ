#import "../../Template typst/template.typ": (
  c-border, definition, exam, example, formula, note, separator, theorem, warning,
)
#import "@preview/fletcher:0.5.8" as fletcher: diagram, edge, node

= Lezione 17 del 16 novembre 2026

In questa lezione introduciamo gli algoritmi di ricerca.

Gli algoritmi di ricerca affrontano problemi che richiederebbero un enorme sforzo umano, come individuare la sequenza di mosse vincente a scacchi o navigare spazi combinatori, trasformandoli in un'esplorazione sistematica.

Possiamo definire l'attività intellettuale in 4 componenti:

+ Induzione (Apprendimento)
+ Sussunzione (Riconoscimento)
+ Ragionamento (Deduzione)
+ Problem Solving (implica tutte le precedenti)

== Problem solving

Il *problem solving* è un'attività tipicamente definita come 'razionale'. Il termine razionale indica ciò che si basa su
procedimenti esprimibili in formula chiusa, ovvero come algoritmi.

Più un task richiede razionalità, e più il computer ha risultati migliori di un essere umano.

Dobbiamo fare due distinzioni tra *hard* e *soft* computing:

- *Hard computing*: Si basa sulla logica binaria e su istruzioni predefinite come un'analisi numerica e un software veloce e utilizza la logica a due valori.

- *Soft computing*: Si basa sul modello della mente umana in cui ha un ragionamento probabilistico, logica fuzzy e utilizza una logica multivalore.

Per costruire un problem solver si hanno due approcci principali: *human oriented* e *machine oriented*.

- *Human oriented*: approccio cognitivista
  - Deve simulare l'attività intelligente
  - Risolvere problemi 'pensando come un essere umano'
  - Bias della razionalità

- *Machine oriented*: approccio comportamentale
  - Deve manifestare attività intelligente
  - Risolvere al meglio i problemi

Un problem solver serve per spiegare in maniera computazionale come l'uomo risolve i problemi.

#definition(name: "General problem solver")[
  - Risultato di un approccio cognitivo
  - Uso di resoconti di problem solver umano
  - Sfrutta l'*analisi mezzi fini*
]

#definition(name: "Analisi mezzi fini")[
  Il procedimento dell'analisi mezzi fini è il seguente:

  + Identificare la più grande differenza tra stato attuale e stato desiderato
  + Creare un sotto obiettivo che cancelli questa differenza
  + Selezionare un operatore che raggiunga questo sotto obiettivo
  + Se l'operatore può essere applicato allora lo si applica e, arrivato nello stato successivo, si riapplica l'A-M-F
  + Se l'operatore non può essere applicato ALLORA si usa l'A-M-F in modo ricorsivo per rimuovere la condizione di blocco
]

Un approccio *machine oriented* invece abbiamo un problem solver che *manifesta* intelligenza. Per esempio gli *algoritmi di ricerca* sono un tipo di approccio machine oriented.
In questo approccio il problem solving consiste nel cercare la soluzione nello spazio degli stati possibili.

Abbiamo il bias della potenza di calcolo: l'idea è che con computer abbastanza potenti si può affrontare qualunque tipo di problema. Questo non è sempre vero, nel caso in cui avessimo un problema combinatorio, l'esplosione combinatoria renderebbe inutile l'approccio brute force.

== Definizione di problema

Per poter risolvere problemi, dobbiamo prima definirli, ovviamente possiamo avere vari tipi di problemi come:

- Puzzle da tavola, generalmente con una complessità NP
- Problema del commesso viaggiatore
- Rompicapo come il cubo di Rubik
- SAT, dimostrazione di teoremi
- Giochi, come scacchi, dama etc...

Possiamo definire formalmente un problema nel seguente modo:

#definition(name: "Formalizzazione di un problema")[
  Possiamo definire un problema $P$ come una tupla di 5 elementi:

  $ P = {X, italic("SCS"), x_0, g, t} $

  - $X$, è lo spazio degli stati
  - $italic("SCS")$, è la strategia o spazio di ricerca
  - $x_0$, è lo stato iniziale
  - $g$, funzione di costo
  - $t$, stato terminale
]

I giochi, come scacchi o dama, vengono studiati perché permettono di ottenere un'enorme complessità con strutture minime iniziali.
È un interesse per varie discipline, per esempio:

- Matematica: Teoria dei grafi e complessità
- Informatica: database e calcolo parallelo
- Economia: Teoria dei giochi

#definition(name: "Teoria dei giochi -  Von Neumann & Morgenstern")[
  - Teoria della decisione:
    - Analizzare il comportamento individuale le cui azioni hanno un effetto diretto.

  - Teoria dei giochi:
    - Analizzare il comportamento individuale le cui azioni hanno un effetto che dipende dalle scelte di altri.
    - Mondo dei giochi a più giocatori
]

== Ricerca cieca, Grafi e strategie

Possiamo modellare lo spazio di ricerca come un albero, o un grafo, da questa modellazione vogliamo stabilire cosa significhi trovare una soluzione.
Vogliamo anche utilizzare una strategia di ricerca per esplorare lo spazio di ricerca.

Per valutare le strategie possiamo usare diversi criteri:

- Criteri fondamentali
  - Completezza
  - Ottimalità
  - Complessità spaziale
  - Complessità temporale

Vogliamo delle strategie che esplorino tutto lo spazio di ricerca e che evitino di controllare due volte la stessa soluzione.

=== Ricerca cieca

Modellando lo spazio di ricerca come un grafo o un albero, partiamo da un nodo start, che di solito rappresenta la configurazione iniziale del problema.
Dobbiamo decidere come espandere un nodo; potremmo usare una coda che tenga conto dei nodi aperti:

```C
if (goal_test(x0 ) == true ) return SUCCESS
else CODA.insert(x0)

do {
  if (CODA.isEmpty()) return FAILURE

  nodo = CODA.remove()
  figli[] = SCS(nodo)
  CODA.insert(figli)

} while ( goal_test(nodo) == false)

return SUCCESS

```

Come approccio possiamo usare una ricerca in *ampiezza, o BFS*.

#definition(name: "Ricerca BFS")[
  Usa una memoria *FIFO*, First In First Out.
  È un algoritmo di tipo difensivo, è anche completo e ottimale.

  Ha una complessità spaziale definita da: $O(b^d)$
  - $b$, branching factor, ovvero il grado medio dei nodi dell'albero
  - $d$, profondità della soluzione

  Ha una complessità temporale definita da: $O(b^d)$

]

#grid(
  columns: (1fr, 1.2fr),
  gutter: 1em,
  align: horizon,

  figure(image("img/lezione17/ricerca_BFS.svg", width: 100%), caption: [Esempio ricerca BFS.]),

  [
    #table(
      columns: 4,
      [*depth*], [*N° nodi*], [*Tempo*], [*Memoria*],

      [2], [111], [1 msec], [11 KB],
      [4], [11111], [0,1 sec], [1 MB],
      [6], [$>10^6$], [10 sec], [$>$100 MB],
      [8], [$>10^8$], [17 min], [$>$10 GB],
      [10], [$>10^10$], [28 ore], [$>$1 TB],
      [12], [$>10^12$], [116 giorni], [$>$100 TB],
      [14], [$>10^14$], [32 anni], [$>$10000 TB],
    )

    $b = 10$, velocità ricerca = 100 mila nodi/sec., 100 byte/nodo
  ],
)

#separator()

Un'altra tecnica di ricerca è la *ricerca DFS, o in profondità*.

#definition(name: "Ricerca DFS")[
  - A differenza di BFS utilizza una memoria LIFO, List In First Out.
  - È un algoritmo aggressivo.
  - Non è completo e nemmeno ottimale.
  - Ha una complessità temporale di: $O(b^d)$
    - $b$, branching factor, grado medio dei nodi dell'albero
    - $d$, profondità della soluzone, potrebbe essere infinita
  - Ha una complessità spaziale di $O(d b)$

  La DFS sfrutta il backtracking per tornare a un nodo valido dopo aver scartato rami che no porterebbero a una soluzione. Si scarta il ramo che non porta a una soluzione, e si torna al nodo valido precedente proseguendo con l'esplorazione di altri nodi.
]

#figure(image("img/lezione17/ricerca_DFS.svg"), caption: [Esempio di ricerca DFS.])

#separator()

Entrambi gli algoritmi *DFS* e *BFS* presentano dei limiti, non conosco lo stato goal che vogliamo ottenere.
Nel caso della ricerca DFS è possibile entrare in *cicli*, quindi dobbiamo evitare esplorazioni che possano portare a stati già visitati.
E non sono a conoscenza del costo degli operatori.

#pagebreak()

== Ricerca bidirezionale

Nel caso in cui fossimo a conoscenza dello stato *goal* possiamo sfruttare una ricerca *bidirezionale*, ovvero esploriamo lo spazio di ricerca sia partendo dallo stato iniziale $x_0$ che dallo stato *goal*.

#definition(name: "Ricerca bidirezionale")[
  - È una ricerca in ampiezza.
    - Una dallo stato iniziale $x_0$ verso lo stato goal
    - L'altra dallo stato goal verso $x_0$

  - Termina quando le due ricerche si incontrano
  - È completa e ottimale

  - Complessità spaziale: $O(b^(d / 2))$
  - Complessità temporale: $O(b^(d / 2))$
]

#figure(image("img/lezione17/ricerca_bidirezionale.svg"), caption: [Esempio di ricerca bidirezionale.])

#separator()

Un problema degli algoritmi di ricerca è l'utilizzo della memoria, se abbiamo uno spazio di ricerca molto grande, per esempio con $10^20$ nodi, caricarli tutti nella memoria non è detto che sia possibile.

== Ricerca a profondità limitata

La ricerca a profondità limitata ci permette di stabilire una profondità massima $l$ e nel caso in cui raggiungessimo la soglia $l$ con la coda dei nodi aperti vuota allora l'algoritmo di ricerca restituisce un fallimento.

#definition(name: "Ricerca in profondità limitata")[
  - Stabilire profondità massima $l$
  - Se la coda è vuota al raggiungimento di $l$, restituire un fallimento
  - Non è un algoritmo completo, né ottimale

  - Complessità spaziale: $O(b l)$
  - Complessità temporale: $O(b^l$
]

Ci permette di evitare loop infiniti senza usare memoria, ma ci chiede una conoscenza a priori del problema.

=== Iterative deepening search

È una variante della ricerca in profondità dove al raggiungimento della soglia $l$, si aumenta la soglia di un determianto passo.

#definition(name: "Iterative deepening search")[
  + Inizializzare soglia $l = 0$
  + Seconda fase:
    - Applicare la ricerca in profondità limitata partendo dallo stato iniziale $x_0$
    - Se la coda è vuota al raggiungimento di $l$, si reitera la fase 2 aumentando la soglia $l$

  #separator()

  - È ottimale e completa
  - Complessità spaziale: $O(b d)$
  - Complessità temporale: $O(b^d)$
]

Un limite della iterative deepening search è che richiede più tempo di una doppia BFS.

#pagebreak()

== Ricerca a costo uniforme

La *BFS* permette di minimizzare il costo del cammino della soluzione se ogni arco ha peso unitario.

Se conosciamo il costo di ogni arco nel nostro grafo o albero di ricerca possiamo sfruttare la *Uniform-cost search*.

#definition(name: "Uniform-cost search")[
  La *uniform-cost search* minimizza il costo di cammino anche con operatori a costo variabile.

  - Serve la definizione di una funzione di costo $g(n)$
  - Requisito: $g(n) <= g(italic("SCS")(n))$, ovvero non possiamo avere un costo negativo

  - È completa e ottimale.
]

#figure(image("img/lezione17/costo_uniforme.svg"), caption: [Esempio di ricerca uniform-cost.])

#pagebreak()

== Dijkstra

```C
function Dijkstra(Graph, source):
  for each vertex v in Graph.Vertices:
    dist[v] = INFINITY
    prev[v] = UNDEFINED
    add v to Q
  dist[source] = 0

  while Q is not empty:
    u = vertex in Q with min dist[u]
    remove u from Q

    for each neighbor v of u still in Q:
      alt = dist[u] + Graph.Edges(u, v)
      if alt < dist[v]:
        dist[v] = alt
        prev[v] = u

return dist[], prev[]

```

La ricerca uniforme è una variante dell'*algoritmo di Dijkstra* per grafi molto grandi.

Invece di inserire tutti i vertici in una coda di priorità, inseriamo solo la sorgente, quindi inseriamo uno per uno quando necessario.
In ogni passaggio dobbiamo controllare se l'elemento è già nella coda di priorità sfruttando l'array visited. In caso positivo eseguiamo decrease-key, altrimenti lo inseriamo.

- È il progenitore degli algoritmi Best-First
- Complessità temporale di Dijkstra: $O(X^2)$
- Complessità temporale ricerca uniforme: $O(b^d)$
