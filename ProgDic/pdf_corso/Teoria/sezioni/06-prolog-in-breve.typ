#import "../stile.typ": *

= Prolog in breve

#fonte[capitolo 7, pp. 75--86.]

Prolog è la realizzazione pratica di quanto visto finora: clausole definite, unificazione e SLD-risoluzione, più alcuni predicati predefiniti.

== Liste

#appunto["No array: abbiamo l'unificazione." Non si accede agli elementi per posizione, ma scomponendo la struttura.]

Una lista è un *termine*. Servono un costruttore binario e una costante per la lista vuota: $[a, b, c]$ si potrebbe scrivere $f(a, f(b, f(c, "nil")))$. Prolog offre una notazione comoda:
- `[]` è la lista vuota;
- `[T|R]` è la lista con *testa* `T` (un elemento) e *resto* `R` (una lista).

In generale `[s1,...,sn|t]` è una lista che inizia con `s1,...,sn` e prosegue con `t`.

#appunto[In `[s1,...,sn|t]` la parte `t` è il "resto della lista".]

#warning[
  - `[X,Y]` è una lista di *esattamente due* elementi. Equivale a `[X|[Y|[]]]`.
  - `[X|Y]` è una lista con *almeno un* elemento: `X` in testa, `Y` è la lista che resta.

  Unificando con `[a,b,c]`: `[X|Y]` dà `X=a`, `Y=[b,c]`, mentre `[X,Y]` fallisce.
]

#example(name: [Predicati ricorsivi sulle liste])[
  ```prolog
  % X appartiene alla lista?
  member(X, [X|_]).                          % sì, se e' la testa
  member(X, [_|Resto]) :- member(X, Resto).  % altrimenti cerco nel resto

  % il termine e' una lista?
  list([]).
  list([_|B]) :- list(B).

  % la prima lista e' un prefisso della seconda?
  prefix([], _).
  prefix([A|R], [A|S]) :- prefix(R, S).
  ```
  Esecuzione di `?- member(b, [a,b]).`
  + la prima clausola non si applica: `b` non unifica con `a`;
  + la seconda riduce il goal a `member(b, [b])`;
  + la prima clausola ora si applica: `yes`.

  Con `?- member(X, [a,b]).` lo stesso predicato *elenca* gli elementi: `X=a ; X=b`.
]

#appunto[In `member` la chiamata nel corpo "crea la ricorsione".]

Il simbolo `_` è la *variabile anonima*: si usa quando il valore non interessa.

== Alberi

Per gli alberi non c'è una notazione predefinita. Si sceglie un termine, per esempio `tree(Etichetta, Sinistro, Destro)`, con `nil` per l'albero vuoto.

#example(name: [Alberi binari])[
  Radice `a`, figli `b` e `c`, e `d` figlio sinistro di `c`:
  ```prolog
  tree(a, tree(b,nil,nil), tree(c, tree(d,nil,nil), nil))
  ```
  `istree` è vero se l'argomento è un albero; `membertree` cerca un'etichetta:
  ```prolog
  istree(nil).
  istree(tree(_, L, R)) :- istree(L), istree(R).

  membertree(X, tree(X,_,_)).
  membertree(X, tree(_,L,_)) :- membertree(X, L).
  membertree(X, tree(_,_,R)) :- membertree(X, R).
  ```
]

== Grafi

#example(name: [Due modi di rappresentare un grafo])[
  *Come fatti*: il grafo fa parte del programma.
  ```prolog
  edge(a,b).  edge(b,d).  edge(a,c).
  edge(c,e).  edge(d,f).  edge(e,f).

  connected(N,N).
  connected(N1,N2) :- edge(N1,Int), connected(Int,N2).
  ```
  *Come lista di archi*: il grafo è un dato passato come argomento.
  ```prolog
  % G = [edge(a,b), edge(b,d), edge(a,c), edge(c,e), edge(d,f), edge(e,f)]
  connected(_,N,N).
  connected(G,N1,N2) :- member(edge(N1,Int),G), connected(G,Int,N2).
  ```
]

#appunto["Occhio ai costi dei predicati": nella seconda versione `member` scandisce la lista a ogni arco cercato. Con i fatti, invece, la ricerca è affidata all'interprete, che la ottimizza.]

Se il grafo contiene *cicli*, entrambe le versioni possono non terminare.

== Automi finiti

Un automa è un grafo con archi etichettati. Bastano i fatti per transizioni, stato iniziale e stati finali.

#example(name: [Un automa in Prolog])[
  ```prolog
  delta(q0,0,q1).   delta(q0,1,q0).
  delta(q1,0,q2).   delta(q1,1,q0).
  delta(q2,0,q0).   delta(q2,1,q2).
  initial(q0).      final(q1).      final(q2).

  delta_star(Q, [], Q).
  delta_star(Q, [A|R], Qout) :- delta(Q,A,Qint), delta_star(Qint,R,Qout).

  accetta(S) :- initial(Q0), delta_star(Q0,S,Qout), final(Qout).
  ```
  `?- accetta([1,0]).` segue $q_0 -> q_0 -> q_1$ e risponde `yes`. Lo stesso programma funziona anche per automi *non deterministici*, grazie al backtracking.
]

== Predicati built-in

=== Aritmetica: `is`

`T is E` è vero se il *valore* dell'espressione `E`, a destra, è unificabile con `T`. Le variabili di `E` devono avere già un valore.

#example(name: [Usare `is`])[
  ```prolog
  ?- X is 1+2.       X=3
  ?- 3 is 1+2.       yes
  ?- 2+1 is 1+2.     no       % 2+1 e' un termine, non il numero 3
  ?- 8 is X*2.       instantiation error % X non ha valore
  ```
]

=== Tre tipi di uguaglianza

#table(
  columns: (1.2fr, auto, auto, 1.5fr),
  [Nozione], [Uguale], [Diverso], [Che cosa fa],
  [Unificazione], [`=`], [`\=`], [*forza* l'unificazione, e può legare variabili],
  [Uguaglianza sintattica], [`==`], [`\==`], [confronta senza legare nulla],
  [Uguaglianza tra espressioni], [`=:=`], [`=\=`], [valuta i due lati e confronta i numeri],
)

#example(name: [Stessa domanda, risposte diverse])[
  ```prolog
  ?- X = 2.          X=2          ?- 1+2 = 3.        no
  ?- X == 2.         no           ?- 1+2 == 3.       no
  ?- X = 2, X == 2.  X=2          ?- 1+2 =:= 3.      yes
  ```
  L'ordine conta: `?- X == 2, X = 2.` fallisce, perché al momento del confronto $X$ non ha ancora un valore.
]

=== Ispezionare un termine: `functor`

`functor(Term,F,Arity)` collega un termine al suo simbolo di funzione e alla sua arità.

```prolog
?- functor(f(a,b,c), F, N).     F=f, N=3
?- functor(T, f, 2).            T=f(_,_)
```

== Input e output

- `read(T)` legge un termine terminato da un punto;
- `write(T)` scrive un termine;
- `nl` va a capo.

Di norma hanno successo una volta sola: il backtracking non li riesegue.

== Il predicato `fail`

`fail` non ha argomenti e *fallisce sempre*. Serve a provocare il backtracking di proposito.

#example(name: [Stampare tutte le soluzioni])[
  ```prolog
  padri :- padre(X,Y), write(X), write(' padre di '), write(Y), nl, fail.
  ```
  + `padre(X,Y)` trova la prima coppia, che viene stampata;
  + `fail` fallisce, quindi Prolog torna a `padre(X,Y)` e trova la coppia successiva;
  + si continua finché le coppie finiscono.

  È un *failure-driven loop*: un'iterazione ottenuta con il backtracking. La risposta finale è `no`. Per ottenere `yes` si aggiunge in fondo il fatto `padri.`
]

#appunto[
  - `padri` è la testa; tutto ciò che segue `:-` è il body.
  - `fail` è "utile per gestire scelte".
  - "Se uso `fail` avrò sempre false come risposta finale", se non aggiungo un'altra clausola.
]
