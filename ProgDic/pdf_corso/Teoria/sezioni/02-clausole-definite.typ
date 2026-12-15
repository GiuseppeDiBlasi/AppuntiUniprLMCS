#import "../stile.typ": *

= Programmazione con clausole definite

#fonte[capitolo 3, pp. 25--32.]

Nella *programmazione dichiarativa basata su programmi logici* si descrive *che cosa* è vero, non *come* calcolarlo. Quando le formule di una teoria sono disgiunzioni di letterali si parla di *programma*.

#appunto[Una serie di enunciati possiamo vederla come un "programma".]

== Regole, fatti, goal

#definition(name: [Regola, fatto, goal, programma])[
  Siano $H, A_1, ..., A_n$ atomi, con $n >= 0$.
  - $H <- A_1, ..., A_n$ è una *regola*: $H$ è la *testa*, $A_1, ..., A_n$ il *corpo*.
  - Se $n = 0$, $H <-$ è un *fatto*.
  - $<- A_1, ..., A_n$ è un *goal* (o *query*). Con $n = 0$ è il *goal vuoto*, $<- #vuoto$.
  - Un *programma* è un insieme finito di regole.
]

La virgola è un "e": se $A_1, ..., A_n$ sono tutti veri, allora deve essere vero $H$.

#appunto[$H <- A_1, ..., A_n$ si legge "$A_1$ and $A_2$ and ... and $A_n$ implica $H$". Esempio: *se piove, porto l'ombrello*.]

== Clausole di Horn e clausole definite

Poiché $P -> Q$ equivale a $not P or Q$, la regola $H <- A_1, ..., A_n$ equivale a
$ H or not A_1 or dots.c or not A_n. $

#definition(name: [Tipi di clausola])[
  - *Clausola*: una disgiunzione di letterali.
  - *Clausola di Horn*: clausola con *al più un* letterale positivo.
  - *Clausola definita*: clausola con *esattamente un* letterale positivo.
  - *Programma definito*: programma di sole clausole definite.
]

#table(
  columns: (1.3fr, 1.5fr, auto, 1fr),
  [Scrittura], [Come disgiunzione], [Positivi], [Tipo],
  [$p <- q, r$], [$p or not q or not r$], [1], [definita (regola)],
  [$p <-$], [$p$], [1], [definita (fatto)],
  [$<- q, r$], [$not q or not r$], [0], [Horn (goal)],
  [---], [$p or q$], [2], [non di Horn],
)

#appunto[Le clausole di Horn sono quelle "utili in Prolog".]

#example(name: [Leggere una clausola])[
  ```prolog
  nonno(X,Y) :- padre(X,Z), padre(Z,Y).
  ```
  Le variabili di una clausola sono quantificate universalmente. Due letture equivalenti:
  + *per ogni* $X, Y, Z$: se $X$ è padre di $Z$ e $Z$ è padre di $Y$, allora $X$ è nonno di $Y$
    $ forall X forall Y forall Z (italic("nonno")(X, Y) <- italic("padre")(X, Z) and italic("padre")(Z, Y)); $
  + per ogni $X, Y$: se *esiste* uno $Z$ intermedio, allora $X$ è nonno di $Y$
    $ forall X forall Y (italic("nonno")(X, Y) <- exists Z (italic("padre")(X, Z) and italic("padre")(Z, Y))). $

  Una variabile che compare solo nel corpo si può quindi leggere come "esiste".
]

#appunto[
  - Le regole "catturano verità *vere per noi*".
  - "Possiamo modellare preferenze e verità assolute."
]

== Programmi proposizionali

Sono i programmi più semplici: tutti i predicati hanno *arità zero*, quindi non ci sono argomenti.

#example(name: [Predicati senza argomenti])[
  ```prolog
  estate.
  caldo  :- estate.
  caldo  :- sole.
  sudato :- estate, caldo.
  ```
  Qui $cal(F)_P = emptyset$ e $Pi_P = {"estate", "caldo", "sole", "sudato"}$.

  Da `estate` segue `caldo`, e da entrambi segue `sudato`. `sole` non è derivabile, ma `caldo` ha comunque un'altra regola che lo giustifica.
]

#appunto["Occhio ai predicati con arità zero": `estate` è un *predicato* (ed è un *fatto*), non una costante.]

== Programmi con dominio finito (database programming)

Se $cal(F)_P$ contiene *solo costanti*, il programma somiglia a una base di dati. Si distinguono due parti:
- *estensionale*: i fatti, elencati uno per uno;
- *intensionale*: le clausole con corpo non vuoto, che ricavano nuove informazioni.

#example(name: [Albero genealogico])[
  ```prolog
  % parte estensionale
  padre(antonio,bruno).
  padre(antonio,carlo).
  padre(bruno,davide).
  padre(bruno,ettore).

  % parte intensionale
  figlio(X,Y)   :- padre(Y,X).
  antenato(X,Y) :- padre(X,Y).
  antenato(X,Y) :- padre(X,Z), antenato(Z,Y).
  ```
  Dopo aver caricato il programma si interroga l'interprete:
  ```prolog
  ?- padre(antonio,bruno).     yes
  ?- padre(antonio,ettore).    no
  ?- figlio(Y,bruno).          Y=davide ; Y=ettore
  ?- antenato(antonio,Y).      Y=bruno ; Y=carlo ; Y=davide ; Y=ettore
  ```
]

`antenato` è *ricorsivo*. Il caso base è "il padre è un antenato"; il passo ricorsivo è "il padre di un mio antenato è un mio antenato".

== Programmi con dominio infinito

Con un simbolo di funzione di arità almeno 1, poche clausole descrivono *infiniti* oggetti.

#example(name: [Numeri naturali])[
  `0` rappresenta lo zero, `s(X)` il successore di `X`: il numero 2 è `s(s(0))`.
  ```prolog
  num(0).
  num(s(X)) :- num(X).
  ```
  `?- num(s(s(0))).` risponde `yes`. Con `?- num(Z).` si ottengono, una alla volta, infinite risposte: `Z=0`, `Z=s(0)`, `Z=s(s(0))`, ...
]

#appunto[
  - "Il modello è infinito": la regola "genera infiniti termini".
  - "L'input del programma è quello che è vero."
]

#example(name: [Confronto tra numeri])[
  ```prolog
  leq(0, Y).
  leq(s(X), s(Y)) :- leq(X, Y).

  lt(0, s(Y)).
  lt(s(X), s(Y)) :- lt(X, Y).
  ```
  Per verificare $1 <= 2$: `leq(s(0), s(s(0)))` diventa `leq(0, s(0))`, che è un'istanza del primo fatto.

  C'è un difetto: `leq(0, Y)` è vero per *qualunque* `Y`, anche se non è un numero. Versione corretta:
  ```prolog
  leq(0, Y) :- num(Y).
  ```
]

#appunto[Con `num(Y)` "specifico che $Y$ sia un numero, altrimenti $Y$ sarebbe una variabile libera", cioè senza alcuna restrizione.]

== Definizione di funzioni

In logica ci sono solo predicati. Una funzione con $n$ argomenti si rappresenta con un predicato di $n + 1$ argomenti: l'ultimo è il risultato.

#example(name: [Dalla somma al fattoriale])[
  ```prolog
  plus(X, 0, X).                                   % X + 0 = X
  plus(X, s(Y), s(Z)) :- plus(X, Y, Z).            % X + (Y+1) = (X+Y) + 1

  times(X, 0, 0).                                  % X * 0 = 0
  times(X, s(Y), Z) :- times(X, Y, V), plus(V, X, Z).

  fatt(0, s(0)).                                   % 0! = 1
  fatt(s(X), Y) :- fatt(X, V), times(s(X), V, Y).
  ```
  Un predicato descrive una *relazione*, quindi si può usare in più direzioni:
  ```prolog
  ?- plus(s(0), s(0), Z).         Z = s(s(0))    % 1 + 1
  ?- plus(s(0), X, s(s(s(0)))).   X = s(s(0))    % 3 - 1
  ```
]

== Turing completezza

#appunto[Digressione.]

I programmi definiti possono esprimere *tutto ciò che è calcolabile*: ogni funzione ricorsiva (parziale) è definibile con un programma definito. Il formalismo è quindi potente almeno quanto la Macchina di Turing.

#integrazione(titolo: [traccia per l'esercizio 3.2, interprete di Macchine di Turing])[
  Il nastro si rappresenta con due liste: i simboli a sinistra della testina (al contrario) e quelli da essa in poi. `delta(Q,S,Q1,S1,M)` è la transizione, `$` la cella vuota.
  ```prolog
  esegui(Q, Sin, Des, Sin, Des) :- finale(Q).
  esegui(Q, Sin, [S|D], SinF, DesF) :-
      delta(Q, S, Q1, S1, M),
      muovi(M, Sin, [S1|D], Sin1, Des1),
      esegui(Q1, Sin1, Des1, SinF, DesF).

  muovi(r, Sin, [S],      [S|Sin], ['$']).
  muovi(r, Sin, [S,T|D],  [S|Sin], [T|D]).
  muovi(l, [T|Sin], Des,  Sin,     [T|Des]).
  muovi(l, [],      Des,  [],      ['$'|Des]).
  ```
]
