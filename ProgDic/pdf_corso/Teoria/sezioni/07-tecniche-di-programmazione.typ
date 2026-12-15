#import "../stile.typ": *

= Tecniche di programmazione dichiarativa

#fonte[capitolo 8, pp. 91--105.]

== I modes

#definition(name: [Mode])[
  Indica come il programmatore pensa che gli argomenti di un predicato vengano usati:
  - `+` l'argomento dovrebbe essere *ground* (un input);
  - `-` l'argomento dovrebbe essere *non ground*, tipicamente una variabile (un output);
  - `?` va bene in entrambi i casi.
]

Più un programma è dichiarativo, più si perde la distinzione tra input e output. `member(+,+)` verifica, `member(-,+)` elenca: il predicato è lo stesso.

== Eliminare i doppioni da una lista

#example(name: [Tecnica dell'accumulatore])[
  ```prolog
  elim_doppi(Xs,Ys) :- elim_doppi_aux(Xs,[],Ys).

  elim_doppi_aux([],Ys,Ys).
  elim_doppi_aux([X|Xs],Acc,Ys) :- member(X,Acc),
                                   elim_doppi_aux(Xs,Acc,Ys).
  elim_doppi_aux([X|Xs],Acc,Ys) :- nonmember(X,Acc),
                                   elim_doppi_aux(Xs,[X|Acc],Ys).

  nonmember(_,[]).
  nonmember(X,[Y|Ys]) :- X \== Y, nonmember(X,Ys).
  ```
  `Acc` (*accumulatore*) contiene gli elementi già visti. Se `X` c'è già lo si salta, altrimenti lo si aggiunge.

  Con `[a,b,a]` l'accumulatore vale `[]`, `[a]`, `[b,a]`, `[b,a]`: il risultato è `[b,a]`, in ordine inverso.
]

== Generate and test

Lo schema è in due fasi: si *genera* una possibile soluzione, poi si *verifica* se va bene. Se non va bene, il backtracking ne genera un'altra.

```prolog
find(X1,...,Xn) :- genera(X1,...,Xn), testa(X1,...,Xn).
```

`genera` è di solito non deterministico e può produrre un numero esponenziale di candidati; `testa` è di solito deterministico ed efficiente.

#example(name: [L'esempio più semplice])[
  Due liste hanno un elemento in comune?
  ```prolog
  interseca(X,Y) :- member(Z,X),    % genera un elemento Z di X
                    member(Z,Y).    % verifica che Z sia anche in Y
  ```
]

=== Il problema delle $N$ regine

Posizionare $N$ regine su una scacchiera $N times N$ senza che si attacchino, cioè mai sulla stessa riga, colonna o diagonale.

*Rappresentazione*: una lista di $N$ numeri. L'elemento in posizione $i$ è la riga della regina nella colonna $i$. Così due regine non possono mai stare sulla stessa colonna.

#example(name: [$N$ regine in Prolog])[
  ```prolog
  regine(N,Allocazione) :- genera(N,Allocazione), safe(Allocazione).

  genera(N,Allocazione) :- length(Allocazione,N),
                           valori_ammessi(N,Valori),
                           funzione(Allocazione,Valori).
  valori_ammessi(0,[]).
  valori_ammessi(N,[N|R]) :- N > 0, M is N-1, valori_ammessi(M,R).
  funzione([],_).
  funzione([A|R],Cod) :- member(A,Cod), funzione(R,Cod).

  safe([]).
  safe([Q|Qs]) :- safe(Qs), nonattacca(Q,Qs).
  nonattacca(X,Xs) :- natt(X,1,Xs).
  natt(_,_,[]).
  natt(X,Offset,[Y|R]) :- X =\= Y+Offset, X =\= Y, X =\= Y-Offset,
                          N1 is Offset+1, natt(X,N1,R).
  ```
  `natt` confronta la regina `X` con quelle alla sua destra. `Offset` è la distanza in colonne: due regine sono sulla stessa diagonale quando la distanza tra le righe è uguale a quella tra le colonne.

  Per $N = 4$, `[3,1,4,2]` è sicura; `[3,1,2,4]` no, perché 1 e 2 sono in colonne adiacenti e righe adiacenti.
]

Così si generano $N^N$ candidati. Generando solo *permutazioni* di $[1, ..., N]$ si scende a $N!$. Ancora meglio è collocare le regine una alla volta e *verificare subito*.

=== Map coloring

Colorare una mappa in modo che regioni confinanti abbiano colori diversi. Ogni regione è un nodo, ogni confine un arco.

#example(name: [Map coloring in Prolog])[
  ```prolog
  coloring(Nodi,Archi,Colori) :- funzione(Nodi,Colori), verifica(Archi).

  verifica([]).
  verifica([[X,Y]|R]) :- X \= Y, verifica(R).

  ?- coloring([X1,X2,X3,X4],
              [[X1,X2],[X1,X3],[X1,X4],[X2,X3],[X3,X4]],
              [giallo,verde,nero]).
  X1=giallo, X2=verde, X3=nero, X4=verde
  ```
  I nodi sono *variabili*: assegnare un colore a `X1` lo assegna in tutti gli archi in cui compare. Con due soli colori la risposta è `no`, perché `X1`, `X2` e `X3` confinano tutti tra loro.
]

#integrazione(titolo: [soluzione dell'esercizio 8.5])[
  Dalla lista degli archi `[edge(n1,n2), ...]` bisogna ottenere le liste di variabili. L'idea è una tabella che associa a ogni nodo una variabile:
  ```prolog
  prepara(Grafo, Nodi, Coppie) :-
      archi(Grafo, [], Tab, Coppie), variabili(Tab, Nodi).

  archi([], T, T, []).
  archi([edge(A,B)|R], T, Tf, [[X,Y]|C]) :-
      cerca(A,T,T1,X), cerca(B,T1,T2,Y), archi(R,T2,Tf,C).

  cerca(N, [], [N-X], X).
  cerca(N, [N-X|R], [N-X|R], X).
  cerca(N, [M-Y|R], [M-Y|R1], X) :- N \== M, cerca(N,R,R1,X).

  variabili([], []).
  variabili([_-X|R], [X|Vs]) :- variabili(R, Vs).
  ```
  Se il grafo è dato con i fatti `edge/2`, si costruisce prima la lista con `findall(edge(A,B), edge(A,B), Grafo)`.
]

=== Il commesso viaggiatore (TSP)

Visitare tutte le città esattamente una volta e tornare al punto di partenza, con costo inferiore a una soglia $K$. Ogni arco è un fatto `arco(N1,Costo,N2)`.

#example(name: [TSP con generate and test])[
  ```prolog
  tsp(I,Nodi,[I|Path],K) :- permutazione(Nodi,[I|Path]),
                            verifica_lunghezza(I,[I|Path],K).

  verifica_lunghezza(I,Path,K) :- lunghezza(I,Path,C), C < K.
  lunghezza(I,[N],C)     :- arco(N,C,I).     % ritorno alla partenza
  lunghezza(I,[A,B|R],C) :- lunghezza(I,[B|R],C1), arco(A,C2,B),
                            C is C1+C2.
  ```
]

#appunto[Il TSP ha una "impostazione *generate and test*": `permutazione` genera, `verifica_lunghezza` verifica.]

L'ottimizzazione evidenziata nelle dispense (`unoaduno`) costruisce il percorso *un arco alla volta* con una chiamata ricorsiva sulle città rimaste. L'idea è scartare un candidato quando supera $K$, senza completare tutte le permutazioni.

== Predicati di secondo ordine: raccogliere le soluzioni

Tre predicati raccolgono *in una lista* tutte le risposte a un goal.

#example(name: [`findall`, `bagof`, `setof`])[
  Con i fatti `p(a). p(a). p(b). p(a).`
  ```prolog
  ?- findall(X, p(X), L).     L=[a,a,b,a]
  ?- bagof(X, p(X), L).       L=[a,a,b,a]
  ?- setof(X, p(X), L).       L=[a,b]     % ordinata e senza ripetizioni
  ```
  La differenza tra i primi due si vede quando nel goal c'è un'altra variabile. \
  Con `q(a,b). q(a,c). q(a,c). q(b,d). q(b,e).`
  ```prolog
  ?- findall(Y, q(X,Y), L).   L=[b,c,c,d,e]               % ignora X
  ?- bagof(Y, q(X,Y), L).     X=a, L=[b,c,c] ; X=b, L=[d,e]
  ?- setof(Y, q(X,Y), L).     X=a, L=[b,c]   ; X=b, L=[d,e]
  ```
]

#appunto[`setof` "toglie le ridondanze".]

== Modificare il programma: `assert` e `retract`

`assert` aggiunge clausole durante l'esecuzione (`asserta` all'inizio, `assertz` in fondo), `retract` le rimuove.

#example(name: [Un contatore])[
  ```prolog
  :- dynamic(timer/1).

  inizializza_contatore  :- assert(timer(0)).
  incrementa_contatore   :- retract(timer(T)), T1 is T+1,
                            assert(timer(T1)).
  get_val_contatore(T)   :- timer(T).
  ```
]

#appunto[`:- dynamic(nomepredicato/arità)` "dichiara il predicato come dinamico", cioè modificabile durante l'esecuzione.]

Vanno usati con cautela: il programma diventa meno leggibile e meno prevedibile.

== Il CUT

Il *cut*, scritto `!`, ha sempre successo. Il suo scopo è *limitare il backtracking*: taglia una parte dell'SLD-albero, che l'interprete non visiterà.

Quando si supera `!` in una clausola per `p`, diventano definitive:
- la scelta di *quella clausola* per `p`: le successive non si provano più;
- le scelte fatte per gli atomi *a sinistra* del cut.

Gli atomi a destra del cut fanno backtracking normalmente.

#example(name: [La posizione del cut cambia tutto])[
  Fatti comuni: `p(c).` #h(.4em) `q(a).` #h(.4em) `q(b).` #h(.4em) `r(b).` #h(.6em) Goal: `?- p(X).`

  #table(
    columns: (1.4fr, auto, 2fr),
    [Prima clausola di `p`], [Risposte], [Perché],
    [`p(X) :- q(X), r(X).`], [$b$, $c$], [nessun taglio],
    [`p(X) :- !, q(X), r(X).`], [$b$], [il cut esclude il fatto `p(c)`; `q` può ancora fare backtracking],
    [`p(X) :- q(X), !, r(X).`], [nessuna], [`q` si ferma ad $a$, `r(a)` fallisce, e le alternative sono tagliate],
  )
]

#definition(name: [Cut verde e cut rosso])[
  - *Verde*: "corretto", non rende irraggiungibile alcuna soluzione. Taglia solo rami che non ne contengono.
  - *Rosso*: modifica l'insieme delle soluzioni calcolabili.
]

#example(name: [Un cut verde])[
  ```prolog
  merge([X|Xs],[Y|Ys],[X|Zs])   :- X<Y,  !, merge(Xs,[Y|Ys],Zs).
  merge([X|Xs],[Y|Ys],[X,Y|Zs]) :- X==Y, !, merge(Xs,Ys,Zs).
  merge([X|Xs],[Y|Ys],[Y|Zs])   :- Y<X,  !, merge([X|Xs],Ys,Zs).
  ```
  Le tre condizioni si escludono a vicenda: se `X<Y` è vero, le altre clausole fallirebbero comunque. Il cut risparmia solo lavoro inutile.

  Nella tabella precedente, invece, entrambi i cut sono *rossi*: fanno perdere soluzioni.
]
