#import "../stile.typ": *

= Soluzione di problemi con ASP

#fonte[capitolo 11, pp. 145--155. Nel PDF i programmi sono scritti per lparse/smodels; qui sono adattati alla sintassi di *clingo*.]

Lo schema è sempre lo stesso, in due fasi:
+ *generare*: regole che descrivono tutte le soluzioni candidate;
+ *verificare*: vincoli che eliminano quelle non accettabili.

Ogni answer set rimasto *è* una soluzione.

#note[
  Le regole di scelta usano la forma `1 { atomo : condizione } 1`: tra gli atomi che rispettano la condizione, *esattamente uno* deve essere vero. I numeri sono il minimo e il massimo.

  Rispetto al PDF: in clingo si scrive `#show p/n.` e `#hide` non esiste più. Inoltre `numero(I;J)` nel corpo si scrive come `numero(I), numero(J)`.
]

== Il problema delle $N$ regine

#example(name: [$N$ regine in ASP])[
  ```asp
  #const n = 4.
  numero(1..n).
  % una regina per colonna
  1 { queen(I,J) : numero(I) } 1 :- numero(J).
  % mai due sulla stessa riga
  :- queen(I,J), queen(I,J1), J < J1.
  % mai due sulla stessa diagonale
  :- queen(I,J), queen(I1,J1), J < J1, |I1-I| == J1-J.
  #show queen/2.
  ```
  Con `clingo regine.lp 0` si ottengono le due soluzioni per $n = 4$:
  ```
  queen(3,1) queen(1,2) queen(4,3) queen(2,4)
  queen(2,1) queen(4,2) queen(1,3) queen(3,4)
  ```
]

Confronto con Prolog: là serviva decidere *come* scorrere la lista e confrontare le regine. Qui si dice solo che cosa è vietato.

== Il problema della zebra evasa

Cinque case in fila, di colori diversi. Ogni inquilino ha una nazionalità, un animale, una bevanda e un'auto diversi. Dati 14 indizi, bisogna scoprire *di chi è la zebra*.

#example(name: [Modellazione])[
  ```asp
  casa(1..5).
  colore(rosso;verde;avorio;blu;giallo).
  nazione(giappone;inghilterra;norvegia;ucraina;spagna).
  animale(cavallo;chiocciola;zebra;volpe;cane).
  bevanda(acqua;caffe;tea;latte;aranciata).
  auto(fiat;lancia;bmw;skoda;audi).

  % Genera: ogni casa ha un valore, e ogni valore sta in una sola casa
  1 { ha_colore(H,C)  : colore(C)  } 1 :- casa(H).
  1 { ha_colore(H,C)  : casa(H)    } 1 :- colore(C).
  1 { ha_nazione(H,N) : nazione(N) } 1 :- casa(H).
  1 { ha_nazione(H,N) : casa(H)    } 1 :- nazione(N).
  1 { ha_animale(H,A) : animale(A) } 1 :- casa(H).
  1 { ha_animale(H,A) : casa(H)    } 1 :- animale(A).
  1 { ha_bevanda(H,B) : bevanda(B) } 1 :- casa(H).
  1 { ha_bevanda(H,B) : casa(H)    } 1 :- bevanda(B).
  1 { ha_auto(H,M)    : auto(M)    } 1 :- casa(H).
  1 { ha_auto(H,M)    : casa(H)    } 1 :- auto(M).

  vicina(H,H+1) :- casa(H), casa(H+1).
  vicina(H+1,H) :- casa(H), casa(H+1).
  ```
  Ogni indizio diventa un *vincolo*:
  ```asp
  :- ha_nazione(H,inghilterra), not ha_colore(H,rosso).   % 1
  :- ha_nazione(H,spagna), not ha_animale(H,cane).        % 2
  :- not ha_nazione(1,norvegia).                          % 3
  :- ha_colore(H,giallo), not ha_auto(H,skoda).           % 4
  :- ha_auto(H,bmw), ha_animale(K,volpe), not vicina(H,K).       % 5
  :- ha_nazione(H,norvegia), ha_colore(K,blu), not vicina(H,K).  % 6
  :- ha_auto(H,lancia), not ha_animale(H,chiocciola).     % 7
  :- ha_auto(H,fiat), not ha_bevanda(H,aranciata).        % 8
  :- ha_nazione(H,ucraina), not ha_bevanda(H,tea).        % 9
  :- ha_nazione(H,giappone), not ha_auto(H,audi).         % 10
  :- ha_auto(H,skoda), ha_animale(K,cavallo), not vicina(H,K).   % 11
  :- ha_colore(H,verde), not ha_bevanda(H,caffe).         % 12
  :- ha_colore(H,avorio), not ha_colore(H+1,verde).       % 13
  :- not ha_bevanda(3,latte).                             % 14

  padrone(N) :- ha_animale(H,zebra), ha_nazione(H,N).
  #show padrone/1.
  ```
  Unica soluzione: `padrone(giappone)`.
]

Un indizio "chi ha $A$ ha anche $B$" si traduce sempre così: *è vietato avere $A$ e non avere $B$*.

== Map coloring

#example(name: [Map coloring in ASP])[
  ```asp
  #const n = 3.
  colore(1..n).
  % un colore per regione
  1 { colorato(R,C) : colore(C) } 1 :- nodo(R).
  % regioni confinanti: colori diversi
  :- arco(R1,R2), colorato(R1,C), colorato(R2,C).
  #show colorato/2.

  % i dati
  nodo(1..4).
  arco(1,2). arco(1,3). arco(1,4). arco(2,3). arco(3,4).
  ```
  Con 3 colori ci sono 6 soluzioni; con 2 nessuna.
]

== Circuito hamiltoniano

Trovare un circuito che passi per tutti i nodi *esattamente una volta*.

#example(name: [Circuito hamiltoniano in ASP])[
  ```asp
  1 { hamilton(X,Y) : arco(X,Y) } 1 :- nodo(X).     % si esce una volta
  1 { hamilton(Y,X) : arco(Y,X) } 1 :- nodo(X).     % si entra una volta

  raggiungibile(X) :- hamilton(1,X).
  raggiungibile(Y) :- raggiungibile(X), hamilton(X,Y).
  :- nodo(X), not raggiungibile(X).
  #show hamilton/2.

  nodo(1..9).
  arco(1,2). arco(1,5). arco(1,9).   arco(3,1). arco(3,4). arco(3,8).
  arco(5,4). arco(6,3). arco(6,7).   arco(2,5). arco(4,7). arco(7,1).
  arco(8,2). arco(9,5). arco(9,6).
  ```
  Le prime due regole non bastano: accetterebbero anche *più cicli separati*. Il vincolo di raggiungibilità li elimina.

  Soluzione per questa istanza: $1 -> 9 -> 6 -> 3 -> 8 -> 2 -> 5 -> 4 -> 7 -> 1$.
]

== Vertex covering

Dati un grafo e un intero $k$, esiste un insieme di $k$ nodi tale che *ogni arco tocchi almeno uno* di essi?

#example(name: [Vertex covering in ASP])[
  ```asp
  #const k = 2.
  % scelgo k nodi
  k { vertex_cover(N) : nodo(N) } k.
  % nessun arco resta scoperto
  :- arco(X,Y), not vertex_cover(X), not vertex_cover(Y).
  #show vertex_cover/1.

  nodo(1..4).
  arco(1,2). arco(1,3). arco(1,4). arco(2,3). arco(3,4).
  ```
  Con $k = 2$ l'unica soluzione è ${1, 3}$; con $k = 1$ non ce ne sono.
]

#note[Nel PDF la scelta dei $k$ nodi è fatta assegnando etichette ai nodi. Qui si usa direttamente una regola di scelta, più breve e con lo stesso risultato.]

== Knapsack (problema dello zaino)

Massimizzare il *valore* degli oggetti messi nello zaino, senza che il *peso* totale superi la capacità.

#example(name: [Knapsack in ASP])[
  ```asp
  { nello_zaino(X) : oggetto(X) }.      % dentro o fuori
  :- #sum { P,X : nello_zaino(X), peso(X,P) } > C, capacita(C).
  #maximize { V,X : nello_zaino(X), valore(X,V) }.
  #show nello_zaino/1.

  oggetto(1..6).   capacita(12).
  peso(1,4). peso(2,5). peso(3,6). peso(4,5). peso(5,3). peso(6,4).
  valore(1,2). valore(2,6). valore(3,3).
  valore(4,8). valore(5,5). valore(6,6).
  ```
  Soluzione ottima: oggetti 4, 5 e 6, con peso $5 + 3 + 4 = 12$ e valore $8 + 5 + 6 = 19$.
]

Qui i vincoli non bastano: tutte le soluzioni ammissibili andrebbero bene. È `#maximize` a chiedere la *migliore*.
