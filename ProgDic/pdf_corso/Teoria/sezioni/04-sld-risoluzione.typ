#import "../stile.typ": *

= SLD-risoluzione

#fonte[capitolo 5, pp. 49--62.]

È il procedimento con cui Prolog risponde a una domanda. Parte dal *goal* e lo trasforma passo dopo passo, fino a svuotarlo.

#appunto["Prolog è *goal driven*": parte da ciò che vuole dimostrare e torna indietro verso i fatti (_backward chaining_).]

== L'idea

Per rispondere a un goal, Prolog costruisce una successione di passi di inferenza, finché non può più trasformare il goal. Ogni passo:
+ *seleziona* uno dei letterali del goal;
+ *sceglie* una clausola la cui testa unifica con quel letterale;
+ *combina* i due: al posto del letterale mette il corpo della clausola e applica l'm.g.u.

Se il goal diventa vuoto ($<- #vuoto$), la dimostrazione è riuscita.

#note[
  SLD sta per: *S* #sym.arrow.r _Selection function_ (come scelgo l'atomo), *L* #sym.arrow.r _Linear resolution_ (ogni passo parte dal goal precedente), *D* #sym.arrow.r _Definite clauses_ (si usano clausole definite).
]

== Il passo di risoluzione

#definition(name: [Passo di SLD-risoluzione])[
  Dato il goal $<- A_1, ..., A_i, ..., A_n$ e la clausola $H <- B_1, ..., B_m$, con variabili rinominate e $theta = "mgu"(A_i, H)$, il nuovo goal (*risolvente*) è
  $ <- (A_1, ..., A_(i-1), thin B_1, ..., B_m, thin A_(i+1), ..., A_n) theta. $
]

Le variabili della clausola si rinominano a ogni uso ($X$ diventa $X_1$, poi $X_2$...), perché non si confondano con quelle del goal.

#example(name: [Un fatto e una regola])[
  Programma:
  ```prolog
  padre(antonio,bruno).              % (1)
  antenato(X,Y) :- padre(X,Y).       % (5)
  ```
  Goal: `?- antenato(antonio,Y).`

  #table(
    columns: (1.35fr, 1.4fr, 1fr),
    [Goal attuale], [Clausola usata], [m.g.u.],
    [`antenato(antonio,Y)`], [(5): `antenato(X1,Y1) :- padre(X1,Y1)`], [$[X_1\/"antonio", Y_1\/Y]$],
    [`padre(antonio,Y)`], [(1): `padre(antonio,bruno)`], [$[Y\/"bruno"]$],
    [$<- #vuoto$], [---], [fine: successo],
  )

  *Risposta calcolata*: si compongono gli m.g.u. e si tengono solo le variabili del goal iniziale. Risultato: $[Y\/"bruno"]$.
]

In ogni passo ci sono *quattro scelte arbitrarie*:
+ il letterale $A_i$ del goal;
+ la clausola $C$;
+ la rinomina di $C$;
+ l'm.g.u. $theta$.

Le ultime due cambiano solo i nomi delle variabili. Le prime due sono quelle che contano, e le vediamo tra poco.

== Derivazioni

#definition(name: [SLD-derivazione e lunghezza])[
  Una *SLD-derivazione* è una sequenza massimale di passi $G => G_1 => G_2 => ...$. La sua *lunghezza* è il numero di passi, e può essere finita o infinita.
]

Una derivazione finita termina in due soli modi:
- *successo*: l'ultimo goal è vuoto;
- *fallimento*: per l'atomo selezionato non c'è alcuna clausola applicabile.

Una derivazione *infinita* non è né di successo né di fallimento.

#example(name: [Una derivazione con due atomi])[
  ```prolog
  padre(antonio,bruno).
  padre(bruno,davide).
  nonno(X,Y) :- padre(X,Z), padre(Z,Y).
  ```
  Goal: `?- nonno(antonio,davide).`
  + Con la regola di `nonno`: #h(0.3em) `padre(antonio,Z1), padre(Z1,davide)`
  + Con `padre(antonio,bruno)` e $[Z_1\/"bruno"]$: #h(0.3em) `padre(bruno,davide)`
  + Con `padre(bruno,davide)`: #h(0.3em) $<- #vuoto$

  Successo in 3 passi. Il goal non aveva variabili, quindi la risposta è solo `yes`. L'm.g.u. del passo 2 si applica a *tutto* il goal rimasto: è così che l'informazione passa da un atomo all'altro.
]

== Scegliere l'atomo: la regola di selezione

#definition(name: [Regola di selezione])[
  Una funzione che, data la storia della derivazione, individua *esattamente un atomo* dell'ultimo goal. Prolog usa la regola *leftmost*: sempre l'atomo più a sinistra.
]

#example(name: [Ordine diverso, stessa risposta])[
  Goal `?- padre(X,Z), padre(Z,Y).`

  #table(
    columns: (1fr, 1fr),
    [Prima l'atomo di sinistra], [Prima l'atomo di destra],
    [uso `padre(antonio,bruno)` #linebreak() $[X\/"antonio", Z\/"bruno"]$], [uso `padre(bruno,davide)` #linebreak() $[Z\/"bruno", Y\/"davide"]$],
    [resta `padre(bruno,Y)` #linebreak() $[Y\/"davide"]$], [resta `padre(X,bruno)` #linebreak() $[X\/"antonio"]$],
  )
  In entrambi i casi $X = "antonio"$, $Y = "davide"$, $Z = "bruno"$.
]

La regola di selezione *non cambia le derivazioni di successo*, ma può cambiare quanto tempo serve per fallire e se la ricerca termina. Per questo in Prolog conviene scrivere a sinistra gli atomi che falliscono più facilmente.

== Scegliere la clausola: l'SLD-albero

Se più clausole sono applicabili, la derivazione si ramifica. L'albero raccoglie *tutte* le possibilità.

#definition(name: [SLD-albero])[
  Fissata la regola di selezione:
  - la radice è il goal iniziale;
  - ogni nodo ha *un figlio per ogni clausola applicabile* all'atomo selezionato;
  - ogni cammino dalla radice a una foglia è una SLD-derivazione.

  È *di successo* se contiene almeno una derivazione di successo. È *di fallimento finito* se è finito e non ne contiene.
]

#warning[
  Esiste un terzo caso: un albero infinito senza successi. Con `p(a) :- p(b).` e `p(b) :- p(a).` il goal `?- p(X).` gira per sempre. Non è un successo e non è un fallimento *finito*: la distinzione tornerà con la negazione.
]

#example(name: [Un albero finito completo])[
  ```prolog
  r(b).                    % C1
  p(a).                    % C2
  p(b).                    % C3
  q(X) :- p(X), r(X).      % C4
  ```
  #figura(grafo(13, 5.6, (
    r: (6.5, 0.3, `?- q(X).`, 1.1, .3), n: (6.5, 1.8, `?- p(X1), r(X1).`, 1.7, .3),
    a: (3.5, 3.4, `?- r(a).`, 1.1, .3), b: (9.5, 3.4, `?- r(b).`, 1.1, .3),
    f: (3.5, 5.0, text(fill: c-warn-bd, weight: "bold")[fallimento], 1.1, .3),
    s: (9.5, 5.0, text(fill: c-ex-bd, weight: "bold")[$<- #vuoto$ #h(.4em) successo: $X = b$], 2, .3),
  ), (
    (a: "r", b: "n", l: [C4], lato: -.45), (a: "n", b: "a", l: [C2, $[X_1\/a]$]), (a: "n", b: "b", l: [C3, $[X_1\/b]$]),
    (a: "a", b: "f", l: [nessuna clausola], lato: 1.35, tratto: "dashed", colore: c-warn-bd), (a: "b", b: "s", l: [C1], lato: -.45, colore: c-ex-bd),
  )), [SLD-albero per `q(X)` con regola leftmost.])
]

== Visitare l'albero: depth-first e backtracking

Prolog non costruisce tutto l'albero: lo visita *in profondità*, un ramo alla volta, provando le clausole *dall'alto verso il basso*.

#definition(name: [Choice point e backtracking])[
  Un *choice point* è un nodo in cui restano clausole applicabili non ancora provate. Il *backtracking* torna al choice point *più vicino* e prova la clausola successiva. Avviene dopo un fallimento, oppure quando l'utente digita `;` per avere altre soluzioni.
]

Nell'esempio precedente:
+ Prolog prova C2 e arriva a `r(a)`, che fallisce;
+ torna al choice point `p(X1), r(X1)`, *annulla* $[X_1\/a]$ e prova C3;
+ arriva a `r(b)`, che riesce: risposta $X = b$.

#example(name: [Quando l'albero è infinito])[
  ```prolog
  antenato(X,Y) :- padre(X,Y).                  % C1
  antenato(X,Y) :- antenato(X,Z), padre(Z,Y).   % C2
  padre(antonio,bruno).                         % C3
  ```
  #figura(grafo(13.5, 5.7, (
    r: (5.5, 0.3, `antenato(X,Y)`, 1.4, .3),
    p: (2.2, 2.0, `padre(X1,Y1)`, 1.3, .3), s: (2.2, 3.7, text(fill: c-ex-bd, weight: "bold")[$<- #vuoto$ #h(.3em) 1ª soluzione], 1.4, .3),
    n: (9, 2.0, `antenato(X1,Z1), padre(Z1,Y1)`, 2.9, .3),
    q: (6.3, 3.7, `padre(...), padre(...)`, 2.1, .3), m: (11, 3.7, `antenato(...), ...`, 1.8, .3),
    f: (6.3, 5.3, text(fill: c-warn-bd, weight: "bold")[fallimento], 1, .3), i: (11, 5.3, text(fill: c-warn-bd, weight: "bold")[all'infinito], 1, .3),
  ), (
    (a: "r", b: "p", l: [C1], lato: .4), (a: "r", b: "n", l: [C2], lato: -.4), (a: "p", b: "s", l: [C3], lato: -.4, colore: c-ex-bd),
    (a: "n", b: "q", l: [C1], lato: .4), (a: "n", b: "m", l: [C2], lato: -.4),
    (a: "q", b: "f", tratto: "dashed", colore: c-warn-bd), (a: "m", b: "i", tratto: "dashed", colore: c-warn-bd, l: [C2, C2, ...], lato: -.8),
  )), [La prima soluzione arriva subito; chiedendone un'altra la ricerca non termina.])

  La causa è C2: il primo atomo del corpo è lo stesso predicato della testa, quindi Prolog richiama `antenato` senza aver fatto progressi.
]

#note[
  *Regola pratica*: in una clausola ricorsiva non mettere la chiamata ricorsiva come *primo* atomo del corpo. Scrivendo `antenato(X,Y) :- padre(X,Z), antenato(Z,Y).` il problema sparisce su questo programma. Dal punto di vista logico le due versioni dicono la stessa cosa.
]
