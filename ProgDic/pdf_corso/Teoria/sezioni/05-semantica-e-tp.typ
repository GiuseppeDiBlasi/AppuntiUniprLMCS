#import "../stile.typ": *

= Semantica e operatore #TP

#fonte[capitolo 6, pp. 63--72. La sezione 2 del capitolo, semantica modellistica, è segnata "skip".]

"Che cosa significa un programma?" Si può rispondere in due modi:
- guardando *che cosa Prolog riesce a dimostrare* (semantica osservazionale);
- calcolando *tutte le conseguenze* a partire dai fatti (semantica di punto fisso, con #TP).

Il risultato centrale è che, per i programmi definiti, *le risposte coincidono*.

== Semantica osservazionale

#definition(name: [Osservabile, o insieme di successo])[
  Sia $P$ un programma definito.
  $ italic("Oss")(P) = {A : A "atomo ground ed esiste una SLD-derivazione di successo per" <- A}. $
]

#example(name: [Una dimostrazione esiste, ma Prolog non la trova])[
  ```prolog
  p(a) :- p(a).     % C1
  p(a).             % C2
  ```
  $italic("Oss")(P) = {p(a)}$: usando C2 la derivazione di successo *esiste*. L'interprete però prova sempre C1 per prima ed entra in ciclo. Il difetto è nella strategia di Prolog (depth-first, dall'alto in basso), non nella SLD-risoluzione.
]

=== Osservabili più precisi

*Oss* considera solo atomi ground, e questo nasconde alcune differenze.

#example(name: [Tre programmi a confronto])[
  #table(
    columns: (auto, 1fr, 1fr, 1fr),
    [], [$P_1$], [$P_2$], [$P_3$],
    [Fatti], [`p(a). q(a).`], [`p(a). q(a). q(X).`], [`p(a). q(X).`],
    [$italic("Oss")$], [$p(a), q(a)$], [$p(a), q(a)$], [$p(a), q(a)$],
    [$O_2$], [$p(a), q(a)$], [$p(a), q(a), q(X)$], [$p(a), q(a), q(X)$],
    [$O_3$], [$p(a), q(a)$], [$p(a), q(a), q(X)$], [$p(a), q(X)$],
  )
  L'universo è ${a}$, quindi per *Oss* i tre programmi sono uguali. Al goal `?- q(X).` però Prolog risponde in modo diverso: $P_1$ dà `X=a`; $P_2$ dà `X=a` e poi "qualsiasi X"; $P_3$ solo "qualsiasi X".
]

- $O_2(P)$ raccoglie gli atomi, *anche non ground*, dimostrabili *senza istanziarli* (risposta calcolata vuota).
- $O_3(P)$, *semantica di risposta calcolata*, raccoglie gli atomi $p(X_1, ..., X_n) theta$, dove $theta$ è una risposta calcolata al goal più generale $<- p(X_1, ..., X_n)$.

$O_3$ distingue tutti e tre i programmi, quindi è la più precisa. Di solito si usa comunque *Oss*.

== L'operatore di conseguenza immediata #TP

Qui si ragiona al contrario rispetto a Prolog: dai fatti, *in avanti*, verso le conseguenze.

Serve prima un'operazione preliminare. $"ground"(P)$ è l'insieme delle clausole di $P$ in cui le variabili sono state sostituite *in tutti i modi possibili* con termini ground. Si assume che nel programma ci sia almeno una costante; se manca, se ne aggiunge una.

#definition(name: [Operatore #TP])[
  $ T_P : cal(P)(#BP) -> cal(P)(#BP) $
  $ T_P (I) = {A : (A <- B_1, ..., B_n) in "ground"(P) "e" B_1, ..., B_n in I}. $
]

#appunto[$cal(P)(#BP)$ è l'insieme delle *interpretazioni*: #TP prende un'interpretazione e ne restituisce un'altra.]

In parole: *se credo vero tutto ciò che sta in $I$, che cosa ottengo applicando ogni regola una volta sola?* I fatti hanno corpo vuoto, quindi compaiono sempre nel risultato.

#example(name: [Applicare #TP una volta])[
  ```prolog
  r(b).
  p(a).
  q(X) :- r(X), p(X).
  ```
  $"ground"(P)$ contiene i due fatti, `q(a) :- r(a), p(a)` e `q(b) :- r(b), p(b)`.
  - $T_P ({r(a), r(b), p(b)}) = {r(b), p(a), q(b)}$. #linebreak() $r(b)$ e $p(a)$ sono fatti; $q(b)$ deriva da $r(b), p(b)$. Invece $r(a)$ *sparisce*: nessuna regola lo giustifica.
  - $T_P ({r(b), p(a), q(b)}) = {r(b), p(a)}$. #linebreak() Ora manca $p(b)$, quindi $q(b)$ non è più derivabile.
]

#warning[$T_P (I)$ *non aggiunge* atomi a $I$: ricalcola tutto da capo. Un atomo di $I$ senza giustificazione non compare nel risultato.]

=== #TP e i modelli

#theorem(name: [Caratterizzazione dei modelli])[
  $I$ è un modello di Herbrand di $P$ se e solo se $T_P (I) subset.eq I$.
]

Il motivo: $T_P (I)$ contiene tutto ciò che le regole *obbligano* a essere vero. $I$ è un modello quando lo contiene già. In particolare, se $T_P (I) = I$ allora $I$ è un modello.

Nell'esempio sopra, $I = {r(b), p(a)}$ dà $T_P (I) = {r(b), p(a)}$: è un *punto fisso*, quindi un modello.

=== Iterare fino al punto fisso

#theorem(name: [Monotonia e continuità])[
  Se $P$ è un programma definito:
  - #TP è *monotono*: $X subset.eq Y$ implica $T_P (X) subset.eq T_P (Y)$;
  - #TP è *continuo*: per ogni catena $I_0 subset.eq I_1 subset.eq ...$ vale $T_P (union.big_(i >= 0) I_i) = union.big_(i >= 0) T_P (I_i)$.
]

Monotono vuol dire che *più cose so, più cose derivo*. La continuità garantisce l'esistenza del *minimo punto fisso* e che lo si raggiunga iterando dall'insieme vuoto:
$ T_P #su 0 = emptyset, quad T_P #su (n+1) = T_P (T_P #su n), quad T_P #su omega = union.big_(n >= 0) T_P #su n. $

#theorem(name: [Punto fisso, modello minimo, osservabile])[
  Se $P$ è un programma definito, il suo modello minimo $M_P$ è
  $ M_P = T_P #su omega = italic("Oss")(P). $
]

#appunto[$T_P #su omega$: "parto da $emptyset$".]

Perché $M_P subset.eq T_P #su omega$: $T_P #su omega$ è un punto fisso, quindi è un modello, e $M_P$ è contenuto in ogni modello.

#example(name: [Calcolo completo del modello minimo])[
  ```prolog
  a :- b, c.     b :- d, e.     b :- g, e.
  c :- e.        d.             e.             f :- a, g.
  ```
  #table(
    columns: (auto, auto, 1fr),
    [Passo], [Insieme], [Novità],
    [$T_P #su 0$], [$emptyset$], [si parte dal vuoto],
    [$T_P #su 1$], [${d, e}$], [solo i fatti],
    [$T_P #su 2$], [${d, e, b, c}$], [$b$ da $d, e$; #h(0.3em) $c$ da $e$],
    [$T_P #su 3$], [${d, e, b, c, a}$], [$a$ da $b, c$],
    [$T_P #su 4$], [${d, e, b, c, a}$], [nessuna: *punto fisso*],
  )
  $M_P = {a, b, c, d, e}$. Gli atomi $g$ e $f$ non sono conseguenze del programma.
]

#integrazione(titolo: [un programma con modello infinito])[
  Con `num(0).` e `num(s(X)) :- num(X).`:
  $ T_P #su 1 = {"num"(0)}, quad T_P #su 2 = {"num"(0), "num"(s(0))}, quad ... $
  Ogni passo aggiunge un numero. Nessun passo finito è il punto fisso: lo è solo il limite $T_P #su omega$. Ecco perché serve $omega$.
]

== DATALOG: bottom-up e top-down

#definition(name: [DATALOG])[
  Linguaggio per interrogare basi di dati dichiarative, con la stessa sintassi e semantica dei programmi definiti, ma *senza simboli di funzione* di arità positiva.
]

Senza funzioni #BP è *finita*, quindi il calcolo di $T_P #su omega$ *termina sempre*. Per rispondere a un goal basta vedere se l'atomo è nell'insieme costruito.

#appunto[Differenza con #TP: la SLD serve a "soddisfare il *goal*", quindi esplora solo ciò che lo riguarda.]

#table(
  columns: (auto, 1fr, 1fr),
  [], [Bottom-up (#TP)], [Top-down (SLD)],
  [Parte da], [fatti], [goal],
  [Calcola], [tutte le conseguenze], [solo ciò che serve al goal],
  [Efficienza], [in genere minore], [in genere maggiore],
  [Senza funzioni], [termina sempre], [può non terminare],
)

#example(name: [SLD non termina, #TP sì])[
  ```prolog
  padre(X,Y)  :- figlio(Y,X).
  figlio(X,Y) :- padre(Y,X).
  padre(pinco,pallino).
  ```
  Al goal `?- padre(pinco,pallino).` Prolog rimbalza per sempre tra le prime due regole. Con #TP bastano due passi: il primo dà il fatto, il secondo aggiunge `figlio(pallino,pinco)`, poi ci si ferma.
]

== Iterare all'ingiù

Si può anche partire dall'insieme *più grande*, #BP, e togliere a ogni passo ciò che non è giustificato: $T_P #giu 0 = #BP$ e $T_P #giu (n+1) = T_P (T_P #giu n)$.

#example(name: [All'ingiù può non bastare $omega$])[
  ```prolog
  p(0) :- q(X).
  q(s(X)) :- q(X).
  ```
  - $T_P #giu 0 = #BP$: tutti i $p(...)$ e tutti i $q(...)$
  - $T_P #giu 1 = {p(0), q(s(0)), q(s(s(0))), ...}$
  - $T_P #giu 2 = {p(0), q(s(s(0))), ...}$
  - $T_P #giu omega = {p(0)}$

  Ma ${p(0)}$ *non è un punto fisso*: senza alcun $q$, $p(0)$ non è giustificato, e $T_P ({p(0)}) = emptyset$. Il punto fisso è $emptyset$.
]

#appunto["$q(0)$ non può essere vero", perché nessuna testa unifica con $q(0)$. Per questo al primo passo "sparisce".]

L'asimmetria da ricordare:
- $T_P #su omega$ è *sempre* il minimo punto fisso;
- $T_P #giu omega$ *può non essere* un punto fisso. Esiste però un ordinale $alpha$, forse oltre $omega$, per cui $T_P #giu alpha$ è il *massimo* punto fisso.

Anche quando entrambi sono punti fissi, possono essere diversi: con `q(a).` e `q(s(X)) :- q(s(X)).` il minimo è ${q(a)}$ e il massimo è tutta #BP.

#theorem(name: [Turing calcolabilità])[
  Se $f : NN^n -> NN$ è calcolata da un programma definito con la SLD-risoluzione, allora $f$ è Turing calcolabile.
]

Insieme al risultato del capitolo 3 delle dispense: i programmi definiti calcolano *esattamente* le funzioni Turing calcolabili.
