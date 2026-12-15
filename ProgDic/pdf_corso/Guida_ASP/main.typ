// Compila questo file: typst compile main.typ
#import "stile.typ": *

#show: academic-paper.with(
  title: "Guida a clingo",
  subtitle: "Riassunto della Potassco User Guide",
  authors: ((name: "Giuseppe Di Blasi & Chiara Grassi", affiliation: "Scienze Informatiche, Università di Parma"),),
  date: "Dicembre 2026",
  abstract: [Riassunto delle parti evidenziate e delle note a mano del file guide (Potassco User Guide, versione 2.2.0), nell'ordine in cui compaiono. I riquadri "Appunto a mano" riportano le note; quelli "Integrazione" contengono spiegazioni aggiunte.],
  toc: true,
  toc-depth: 2,
)
#show: impaginazione

= Un primo problema: le torri di Hanoi

#fonte[sezione 2, pp. 12--15.]

== Istanza ed encoding

In ASP un problema si descrive con due file separati:
- l'*istanza*: i *dati* del caso specifico, scritti come fatti;
- l'*encoding*: le *regole*, valide per qualunque istanza.

Per cambiare i dati non serve toccare le regole.

#example(name: [Istanza: 4 dischi, 3 perni])[
  ```asp
  peg(a;b;c).          % tre perni
  disk(1..4).          % quattro dischi: 1 e' il piu' GRANDE
  init_on(1..4,a).     % all'inizio sono tutti su a
  goal_on(1..4,c).     % alla fine devono stare tutti su c
  moves(15).           % numero di mosse
  ```
  `peg(a;b;c)` abbrevia tre fatti; `1..4` è l'intervallo 1, 2, 3, 4.
]

#warning[Nella guida il disco con il numero più *piccolo* è il più *grande*. Nelle dispense di Dovier è il contrario.]

== Le quattro parti di un encoding

#example(name: [Encoding])[
  ```asp
  % Generate: le soluzioni candidate
  { move(D,P,T) : disk(D), peg(P) } = 1 :- moves(M), T = 1..M.
  % Define: concetti ausiliari
  move(D,T)        :- move(D,_,T).
  on(D,P,0)        :- init_on(D,P).
  on(D,P,T)        :- move(D,P,T).
  on(D,P,T+1)      :- on(D,P,T), not move(D,T+1), not moves(T).
  blocked(D-1,P,T+1) :- on(D,P,T), not moves(T).
  blocked(D-1,P,T)   :- blocked(D,P,T), disk(D).
  % Test: elimina i candidati sbagliati
  :- move(D,P,T), blocked(D-1,P,T).
  :- move(D,T), on(D,P,T-1), blocked(D,P,T).
  :- goal_on(D,P), not on(D,P,M), moves(M).
  :- { on(D,P,T) } != 1, disk(D), moves(M), T = 1..M.
  % Display: che cosa mostrare
  #show move/3.
  ```
  - *Generate*: a ogni istante si sposta un disco su un perno.
  - *Define*: dove sono i dischi (`on`) e quali posizioni sono bloccate (`blocked`).
  - *Test*: non si sposta un disco coperto o su uno più piccolo; alla fine il goal è raggiunto.
]

#appunto[
  - `blocked(D-1,P,T) :- blocked(D,P,T), disk(D).` è una *dipendenza positiva*: `blocked` dipende da se stesso senza passare per un `not`.
  - "I problemi di planning sono lineari."
]

#integrazione(titolo: [come leggere la seconda nota])[
  In questo encoding a ogni istante avviene *esattamente una* mossa: la soluzione è una sequenza, una dopo l'altra, senza azioni contemporanee. "Lineari" va inteso in questo senso, non in quello di complessità lineare.
]

= Il linguaggio di gringo e clingo

#fonte[sezione 3.1, pp. 17--41.]

== Chi fa che cosa

#definition(name: [gringo, clasp, clingo])[
  - *gringo* è il _grounder_: trasforma un programma con variabili in uno equivalente senza variabili.
  - *clasp* è il _solver_: riceve l'output di gringo e calcola gli answer set.
  - *clingo* unisce i due.
]

#appunto[gringo #sym.arrow.r grounder, #h(0.6em) clasp #sym.arrow.r solver.]

```
clingo istanza.lp encoding.lp
gringo istanza.lp encoding.lp | clasp
```

I due comandi sono equivalenti.

== Programmi normali e vincoli di integrità

#table(
  columns: (auto, 1fr, 1.4fr),
  [Tipo], [Forma], [Significato],
  [Fatto], [`A0.`], [`A0` è vero, senza condizioni],
  [Regola], [`A0 :- L1,...,Ln.`], [se il corpo è soddisfatto, `A0` deve essere vero],
  [Vincolo], [`:- L1,...,Ln.`], [il corpo non deve essere soddisfatto],
)

#definition(name: [Letterale positivo e negativo])[
  Un letterale è *positivo* se è un atomo `A`, *negativo* se ha la forma `not A`.
]

Una *regola* può rendere vero un atomo. Un *vincolo* non deriva nulla: filtra soltanto.

#example(name: [Niente giustificazioni circolari])[
  Con `a :- b.` e `b :- a.` l'unico answer set è $emptyset$. L'insieme ${a, b}$ soddisfa le regole, ma ogni atomo si regge solo sull'altro.
]

== Negazione classica

#definition(name: [Negazione classica])[
  Il simbolo `-` si può mettere davanti a un atomo: `-A` è un atomo che rappresenta il *complemento* di `A`. I due non possono valere insieme.
]

- `not A` vale se `A` *non si riesce a derivare*;
- `-A` vale solo se *è derivato*.

È come se ci fosse sempre il vincolo implicito `:- A, -A.` Può anche accadere che non valga né `A` né `-A`: il valore è *sconosciuto*.

#example(name: [Chi vola?])[
  ```asp
  bird(tweety). bird(tux). penguin(tux).
  fly(X)  :- bird(X), not -fly(X).
  -fly(X) :- bird(X), not  fly(X).
  -fly(X) :- penguin(X).
  ```
  Due answer set: `-fly(tux)` compare sempre; per `tweety` c'è `fly` in uno e `-fly` nell'altro. Aggiungendo `fly(tux).` non c'è più alcun answer set, perché si contraddice con `-fly(tux)`.
]

#note[
  *Safety*: ogni variabile di una regola deve comparire in un letterale *positivo* del corpo. `fly(X) :- not penguin(X).` è rifiutata: gringo non sa quali valori dare a `X`.
]

== Disgiunzione

Nella testa si possono mettere più atomi, separati da `;`. La testa è vera se *almeno uno* degli atomi lo è.

#example(name: [Disgiunzione e minimalità])[
  `a ; b.` ha due answer set, ${a}$ e ${b}$. ${a, b}$ no: contiene più del necessario.

  Aggiungendo `a :- b.` e `b :- a.` l'unico answer set diventa ${a, b}$: ora è il minimo possibile.
]

La disgiunzione può aumentare la complessità del problema: di solito è preferibile una regola di scelta, `{ ... }`.

== Doppia negazione e letterali nella testa

`not not A` è vero quando `A` è vero, ma *non richiede una derivazione* di `A`.

#example(name: [Differenza con la versione positiva])[
  #table(
    columns: (1fr, 1fr),
    [`a :- b.` #h(1em) `b :- a.`], [`a :- not not b.` #h(1em) `b :- not not a.`],
    [answer set: $emptyset$], [answer set: $emptyset$ e ${a, b}$],
  )
  A destra la circolarità è ammessa, perché non è una dipendenza positiva.
]

Un letterale negativo *nella testa* è un altro modo di scrivere un vincolo:
- `not A :- B.` equivale a `:- B, not not A.` #h(0.5em) (se `B`, allora `A` è vietato)
- `not not A :- B.` equivale a `:- B, not A.` #h(0.5em) (se `B`, allora `A` deve valere)

== Costanti booleane

`#true` è sempre vero, `#false` sempre falso. Per esempio `:- #false.` non elimina nulla, mentre `:- #true.` elimina ogni answer set.

== Funzioni aritmetiche

Sono calcolate *durante il grounding*: `+`, `-`, `*`, `/` (divisione *intera*), `\` (resto), `**` (potenza), `|X|` (valore assoluto), e gli operatori bit a bit `&`, `?`, `^`, `~`.

#appunto["No floating point": esistono solo i numeri interi.]

#example(name: [Divisione intera])[
  ```asp
  left(7). right(2).
  divide(L/R) :- left(L), right(R).     % divide(3), non 3.5
  modulo(L\R) :- left(L), right(R).     % modulo(1)
  ```
]

== Confronti

I predicati sono `=`, `!=`, `<`, `<=`, `>`, `>=`, e si valutano *durante il grounding*. Funzionano su tutti i termini: gli interi vengono prima delle costanti, e le costanti prima delle funzioni.

Con `=` si può anche *definire una variabile*: in `YY = Y*Y, num(Y)` la variabile `YY` riceve un valore.

== Intervalli

`i..j` rappresenta tutti gli interi da $i$ a $j$. L'espansione dipende dalla posizione:
- nella *testa*: *congiunzione*, cioè valgono tutti;
- nel *corpo*: *disgiunzione*, cioè si prova ciascuno.

#example(name: [Una griglia])[
  ```asp
  size(3).
  grid(1..S,1..S) :- size(S).
  ```
  Produce i 9 fatti `grid(1,1)`, `grid(1,2)`, ..., `grid(3,3)`. Equivale a `grid(X,Y) :- X = 1..S, Y = 1..S, size(S).`
]

== Pooling

Il simbolo `;` elenca *termini alternativi* come argomenti. `1..3` equivale a `(1;2;3)`, ma un pool può contenere termini qualsiasi.

`p(X;Y)` si espande in `p(X)` e `p(Y)`: entrambi nella testa, uno *oppure* l'altro nel corpo.

#example(name: [Pool e tuple])[
  - `colore(rosso;verde;blu).` sono tre fatti.
  - `grid((1;2;3),(1;2;3)).` sono i 9 fatti dell'esempio precedente.
  - `p(1,2;3,4).` dà `p(1,2).` e `p(3,4).`: il `;` separa *intere liste* di argomenti.
]

== Condizioni e letterali condizionali

#definition(name: [Letterale condizionale])[
  Ha la forma `L0 : L1,...,Ln`. Si legge come nella notazione insiemistica: "tutti gli `L0` *tali che* valgono `L1,...,Ln`".
]

#example(name: [Il caso più semplice])[
  Nella regola `a :- b : c.` il corpo chiede: "se `c` è vero, allora `b` deve essere vero".
]

#appunto[
  - Se $c$ è falso, $a$ è vero.
  - Se $c$ è vero, $b$ deve essere vero perché $a$ lo sia.
]

Con le variabili il letterale si espande in modo diverso:
- nel *corpo* in una *congiunzione*: "per tutti";
- nella *testa* in una *disgiunzione*: "almeno uno".

#example(name: [Fissare una riunione])[
  ```asp
  person(jane). person(john).
  day(mon;tue;wed;thu;fri).
  available(jane) :- not on(fri).
  available(john) :- not on(mon), not on(wed).
  meet :- available(X) : person(X).
  on(X) : day(X) :- meet.
  ```
  Le ultime due regole, dopo il grounding:
  ```asp
  meet :- available(jane), available(john).
  on(mon); on(tue); on(wed); on(thu); on(fri) :- meet.
  ```
  Ci si incontra se *tutti* sono disponibili, e in quel caso in *un* giorno. I soli answer set hanno `on(tue)` oppure `on(thu)`.
]

#warning[Se dopo una condizione ci sono altri letterali, va chiusa con `;` e non con `,`, altrimenti ciò che segue ne fa parte: `h :- p(X) : q(X) ; r.`]

== Aggregati

#definition(name: [Aggregato])[
  Un *aggregato* è una funzione su un *insieme di tuple*, di solito soggette a condizioni. Calcola un *valore* da un gruppo di elementi. Confrontando quel valore con altri si ottiene un *atomo aggregato*, che è vero o falso.
]

=== Aggregati nel corpo

La forma generale è
$
  s_1 scripts(prec)_1 alpha thick { thin bold(t)_1 : bold(L)_1 ; thin ... ; thin bold(t)_n : bold(L)_n thin } scripts(prec)_2 s_2
$

- $alpha$ è la funzione applicata alle tuple che restano dopo aver valutato le condizioni;
- $bold(t)_i : bold(L)_i$ sono gli *elementi*: una tupla di termini e la sua condizione. Se la condizione è vuota, i due punti si possono omettere;
- $s_1$ e $s_2$ sono i *limiti*. Se il confronto è omesso si intende `<=`: in `2 #count{...} 4` il valore è tra 2 e 4.

#table(
  columns: (auto, 1fr),
  [Funzione], [Calcola],
  [`#count`], [il numero di elementi],
  [`#sum`], [la somma dei pesi; il peso è il *primo* termine della tupla],
  [`#min`, `#max`], [il peso minimo, il peso massimo],
)

#example(name: [Crediti e spesa])[
  ```asp
  20 <= #sum { 4 : course(db) ; 6 : course(ai) ;
               8 : course(project) ; 3 : course(xml) }

  #sum { 3 : bananas ; 25 : cigars ; 10 : broom } <= 30
  ```
  Se valgono `course(db)`, `course(ai)`, `bananas` e `broom`, le somme sono $4 + 6 = 10$ e $3 + 10 = 13$. Il primo aggregato è falso ($20 <= 10$), il secondo vero ($13 <= 30$).
]

Un aggregato si usa nel corpo come qualunque altro atomo, anche preceduto da `not`.

#warning[
  Gli elementi formano un *insieme*: i duplicati contano una volta sola.

  Con `cost(1,2,3)` e `cost(2,3,3)`, cioè due archi di costo 3:
  - `#sum { 3 : cost(1,2,3) ; 3 : cost(2,3,3) }` vale *3*;
  - `#sum { 3,1,2 : cost(1,2,3) ; 3,2,3 : cost(2,3,3) }` vale *6*.

  Nella seconda le tuple sono diverse. *Aggiungi sempre alla tupla ciò che distingue gli elementi*: `#sum { C,X,Y : cost(X,Y,C) }`.
]

=== Aggregati nella testa

Nella testa bisogna indicare anche *quali atomi si possono derivare*, con un `:` in più: $bold(t)_i : L_i : bold(L)_i$, dove $L_i$ è l'atomo derivabile.

#appunto[
  - "Gli aggregati in testa *generano* termini."
  - "Gli aggregati nel body *selezionano* termini all'interno dell'answer set."
]

=== Abbreviazioni

Scrivendo solo `{ ... }` si intende `#count`.

#example(name: [Regole di scelta])[
  - `{ a ; b }.` si espande in `#count { 0,a : a ; 0,b : b }.` Non ci sono limiti, quindi si ottengono 4 answer set: $emptyset$, ${a}$, ${b}$, ${a, b}$.
  - `{ a ; a }.` si espande in `#count { 0,a : a ; 0,a : a }.` La tupla è la stessa, quindi c'è un solo elemento e 2 answer set.
  - `{ a ; b } = 1.` #h(0.3em) sceglie esattamente uno dei due.
]

=== Evitare di assegnare il valore a una variabile

#example(name: [Due vincoli con lo stesso significato])[
  ```asp
  { a ; b ; c }.
  :- #sum { 1 : a ; 2 : b ; 3 : c } = N, N > 3.     % da evitare
  :- #sum { 1 : a ; 2 : b ; 3 : c } > 3.            % preferibile
  ```
  Nel primo caso gringo non conosce il valore della somma e scrive *un vincolo per ogni possibile* `N`: 4, 5 e 6. Con somme grandi il programma ground esplode.
]

== Ottimizzazione

Le istruzioni di ottimizzazione spostano la domanda da "è un answer set?" a "è un answer set *ottimo*?".

=== Vincoli deboli

#definition(name: [Vincolo debole (_weak constraint_)])[
  `:~ L1,...,Ln. [w@p,t1,...,tm]` #h(0.4em) Se il corpo è vero non si scarta la soluzione, ma si paga un *costo* `w` con *priorità* `p`. È ottimo l'answer set di costo minimo.
]

La priorità `@p` è facoltativa e vale 0 se omessa. I livelli si confrontano dal *più alto* al più basso: il livello inferiore conta solo a parità di quelli superiori.

#appunto[Livello di priorità: 0 bassa, 1, 2, ..., $N$ alta.]

=== `#minimize` e `#maximize`

#table(
  columns: (1fr, 1fr),
  [Istruzione], [Equivale a],
  [`#minimize { w1@p1,t1 : L1 ; ... }.`], [`:~ L1. [w1@p1,t1]` #h(0.3em) ...],
  [`#maximize { w1@p1,t1 : L1 ; ... }.`], [`:~ L1. [-w1@p1,t1]` #h(0.3em) ...],
)

Massimizzare è minimizzare con i *pesi cambiati di segno*.

#example(name: [Scegliere un albergo])[
  ```asp
  { hotel(1..5) } = 1.
  star(1,5). star(2,4). star(3,3). star(4,3). star(5,2).
  cost(1,170). cost(2,140). cost(3,90). cost(4,75). cost(5,60).
  main_street(4).
  noisy :- hotel(X), main_street(X).

  #maximize { Y@1,X   : hotel(X), star(X,Y) }.
  #minimize { Y/Z@2,X : hotel(X), cost(X,Y), star(X,Z) }.
  :~ noisy. [1@3]
  ```
  Si ragiona dalla priorità più alta:
  + *\@3, niente rumore*: si esclude l'albergo 4;
  + *\@2, costo per stella minimo*: 34, 35, 30, 30 per gli alberghi 1, 2, 3, 5. Restano il 3 e il 5;
  + *\@1, più stelle*: il 3 ne ha tre, il 5 due.

  Ottimo: *albergo 3*.
]

#appunto[`{ hotel(1..5) } = 1.`: "ogni modello avrà solo un predicato `hotel`".]

== Funzioni esterne

Con Python (o Lua) si possono definire funzioni, calcolate *durante il grounding*. Nel programma si chiamano con `@`.

#example(name: [Massimo comun divisore])[
  ```asp
  #script (python)
  import clingo
  N = clingo.Number
  def gcd(a, b):
      if a.number == 0:
          return b
      return gcd(N(b.number % a.number), a)
  #end.

  p(210,213).
  p(1365,385).
  gcd(X,Y,@gcd(X,Y)) :- p(X,Y).
  ```
  Risultato: `gcd(210,213,3)` e `gcd(1365,385,35)`. I valori arrivano come simboli: `.number` ne estrae l'intero, `Number` ricrea il simbolo.
]

= Il commesso viaggiatore

#fonte[sezione 6.2, pp. 62--65.]

Dato un grafo con costi sugli archi, si cerca il giro di costo *minimo* che visita ogni nodo esattamente una volta.

#example(name: [Istanza])[
  I nodi sono 6. Ogni fatto `cost(X,Y,C)` è un arco da X a Y di costo C.
  ```asp
  node(1..6).
  cost(1,2,2). cost(1,3,3). cost(1,4,1).
  cost(2,4,2). cost(2,5,2). cost(2,6,4).
  cost(3,1,3). cost(3,4,2). cost(3,5,2).
  cost(4,1,1). cost(4,2,2).
  cost(5,3,2). cost(5,4,2). cost(5,6,1).
  cost(6,2,4). cost(6,3,3). cost(6,5,1).
  edge(X,Y) :- cost(X,Y,_).
  ```
]

#example(name: [Encoding])[
  ```asp
  % Generate
  { cycle(X,Y) : edge(X,Y) } = 1 :- node(X).   % un arco uscente per nodo
  { cycle(X,Y) : edge(X,Y) } = 1 :- node(Y).   % un arco entrante per nodo
  % Define
  reached(Y) :- cycle(1,Y).
  reached(Y) :- cycle(X,Y), reached(X).
  % Test
  :- node(Y), not reached(Y).                  % un solo ciclo
  % Optimize
  #minimize { C,X,Y : cycle(X,Y), cost(X,Y,C) }.
  % Display
  #show cycle/2.
  ```
  Ottimo: $1 -> 2 -> 5 -> 6 -> 3 -> 4 -> 1$, di costo $2 + 2 + 1 + 3 + 2 + 1 = 11$.
]

Nella tupla `C,X,Y` compaiono anche `X` e `Y`, altrimenti due archi con lo stesso costo conterebbero una volta sola.

= Planning incrementale: il mondo dei blocchi

#fonte[sezione 6.3, pp. 65--69.]

== Il problema della lunghezza

#appunto[Modellazione incrementale, _multishot_.]

Per cercare un piano bisogna *fissarne prima la lunghezza massima*, di solito con una costante `t`. Ma se la lunghezza del piano più corto non è nota?
- Con un sistema ASP tradizionale (_single-shot_) si riprova con limiti diversi, e ogni volta grounding e solving ripartono *da zero*.
- In modalità *incrementale* clingo allunga l'orizzonte un passo alla volta, aggiungendo solo la parte nuova.

#appunto["Questo approccio ci permette di tenere traccia dei tentativi precedenti."]

== Tre sottoprogrammi

#definition(name: [Direttive `#program`])[
  - `base`: la parte *statica*, istanziata una volta, al passo 0;
  - `step(t)`: come si passa *dallo stato $t-1$ allo stato $t$*, istanziata per ogni $t > 0$;
  - `check(t)`: il controllo del *goal*, istanziata per ogni $t >= 0$.
]

#example(name: [Istanza (anomalia di Sussman)])[
  ```asp
  block(b0). block(b1). block(b2).
  init(on(b1,table)). init(on(b2,b0)). init(on(b0,table)).
  goal(on(b1,b0)).    goal(on(b2,b1)). goal(on(b0,table)).
  ```
  All'inizio `b2` è su `b0`. Alla fine si vuole la pila `b2` su `b1` su `b0`.
]

#example(name: [Encoding incrementale])[
  ```asp
  #include <incmode>.

  #program base.
  location(table).
  location(X) :- block(X).
  holds(F,0)  :- init(F).

  #program step(t).
  { move(X,Y,t) : block(X), location(Y), X != Y } = 1.        % genera
  :- move(X,Y,t), holds(on(A,X),t-1).                         % X coperto
  :- move(X,Y,t), holds(on(B,Y),t-1), B != X, Y != table.     % Y occupato
  moved(X,t)       :- move(X,Y,t).
  holds(on(X,Y),t) :- move(X,Y,t).                            % effetto
  holds(on(X,Z),t) :- holds(on(X,Z),t-1), not moved(X,t).     % inerzia

  #program check(t).
  :- query(t), goal(F), not holds(F,t).

  #show move/3.
  ```
]

#appunto[
  - `#program base`: "parte del programma che viene *sempre* considerata".
  - `#program step(t)`: "info per generare la *mossa successiva*".
]

=== Il ruolo di `query(t)`

`query(t)` è un atomo fornito dalla modalità incrementale: è vero *solo per il passo corrente*. Senza di esso, il vincolo "il goal deve valere al passo 1" resterebbe attivo anche ai passi successivi e renderebbe impossibile ogni piano più lungo.

=== Come procede clingo

#table(
  columns: (auto, 1.5fr, 1.2fr),
  [Passo], [Si aggiunge], [Esito],
  [0], [`base`, `check(0)`], [goal non raggiunto],
  [1], [`step(1)`, `check(1)`], [goal non raggiunto],
  [2], [`step(2)`, `check(2)`], [goal non raggiunto],
  [3], [`step(3)`, `check(3)`], [*trovato*: ci si ferma],
)

Piano: `move(b2,table,1)`, `move(b1,b0,2)`, `move(b2,b1,3)`. Poiché ci si ferma al primo successo, è anche il *più corto*.

#exam(answer: [
  Perché le condizioni stabiliscono *quali atomi appartengono all'insieme* su cui si sceglie. Con `{ move(X,Y,t) : block(X), location(Y), X != Y } = 1.` c'è *una sola* regola, con un unico insieme che contiene tutte le mosse possibili: se ne sceglie esattamente una.

  Con `{ move(X,Y,t) } = 1 :- block(X), location(Y), X != Y.` il grounding produce *una regola per ogni coppia* $(X, Y)$, ciascuna con un insieme di un solo elemento. Ogni regola obbliga il proprio elemento a essere vero: si dovrebbero eseguire *tutte* le mosse insieme, e il programma non avrebbe soluzioni.
])[
  In `{ move(X,Y,t) : block(X), location(Y), X != Y } = 1.` perché le condizioni stanno qui e non nel body?
]

#integrazione(titolo: [di chi è la risposta])[
  La domanda è segnata in rosso sul PDF (p. 67) come "domanda d'esame". Sul PDF la risposta non c'è: quella in appendice è stata scritta per questi appunti e verificata con clingo.
]

== Quando si può usare il multishot

#appunto[
  - "Per fare multishot il programma deve essere *stratificabile*."
  - "Multishot non può funzionare con tutti i programmi."
  - "Problema di pianificazione #sym.arrow.r probabile che si possa fare multishot."
]

La guida precisa la condizione: gli atomi *nelle teste* delle regole aggiunte a passi diversi devono essere *distinti*. Qui è garantito perché `move`, `moved` e `holds` contengono `t`.

#integrazione(titolo: [che cosa significa "stratificabile" qui])[
  Il programma si deve poter dividere in *strati temporali*: lo strato $t$ usa solo ciò che è definito in $t$ o prima, e non ridefinisce atomi vecchi. Nel planning viene naturale, perché lo stato $t$ dipende solo da $t - 1$.

  In teoria della programmazione logica "programma stratificato" ha un significato più preciso (nessun ciclo attraverso la negazione), che *non* è la condizione richiesta dalla guida.
]

== Ispezionare il grounding

Per vedere le regole ground di un programma incrementale la guida indica l'opzione `--lparse-debug=plain`: clingo risolve come al solito e in più stampa le regole, precedute da `%`.

#integrazione[In clingo 5 l'opzione si chiama `--output-debug=text`.]

= Opzioni da riga di comando

#fonte[sezione 7, pp. 70--75.]

#appunto[gringo è il grounder, clasp il solver. Le _solving options_ sono "da provare nel progetto".]

== Opzioni principali

#table(
  columns: (1.15fr, 2fr),
  [Opzione], [Effetto],
  [`--time-limit=t`], [si ferma dopo `t` secondi],
  [`--models=n`, `-n n`], [calcola al più `n` modelli; `0` significa *tutti*],
  [`--enum-mode=m`, `-e m`], [come enumerare i modelli],
  [`--opt-mode=m`], [come trattare l'ottimizzazione],
  [`--parallel-mode=n`, `-t n`],
  [usa `n` thread. Con `compete` ogni thread prova una strategia diversa; con `split` si dividono lo spazio di ricerca],
)

== Modalità di enumerazione

#table(
  columns: (auto, 1fr),
  [Modo], [Significato],
  [`bt`], [enumerazione basata sul *backtracking*],
  [`brave`], [*unione* degli answer set: atomi veri in *almeno uno*],
  [`cautious`], [*intersezione* degli answer set: atomi veri in *tutti*],
)

#appunto[Collegamento con `bt`: "Prolog: la SLD-risoluzione è un albero di backtracking".]

#example(name: [Brave e cautious])[
  ```asp
  a :- not b.
  b :- not a.
  c.
  ```
  Answer set: ${a, c}$ e ${b, c}$. *Brave*: ${a, b, c}$. *Cautious*: ${c}$.
]

== Ottimizzazione

- `--opt-mode=optN`: calcola l'ottimo, poi *elenca tutti i modelli ottimi*. Con l'impostazione normale se ne ottiene uno solo.
- `--opt-strategy={bb,usc}`: sceglie la strategia.
  - `bb`, _branch and bound_: trova una soluzione e cerca di migliorarla, finché non è più possibile;
  - `usc`, _unsatisfiable core_: parte dal costo ideale e lo alza finché il problema diventa risolvibile.
- `--restart-on-model`: riavvia la ricerca dopo ogni modello. Spesso aiuta a convergere prima verso l'ottimo.

== Configurazioni predefinite

`--configuration=c` imposta molte opzioni insieme. Alcuni valori: `tweety` (problemi ASP tipici), `trendy` (problemi industriali), `crafty` (problemi costruiti a tavolino), `handy` (problemi grandi), `jumpy` (impostazioni più aggressive), `frumpy` (conservative).

#appunto[`trendy` #sym.arrow.r ottimizzazione.]

#example(name: [Un comando completo])[
  ```
  clingo istanza.lp encoding.lp -n 0 --opt-mode=optN --time-limit=60 -t 4
  ```
  Tutti i modelli ottimi, in al massimo 60 secondi, con 4 thread.
]

#exam-appendix()
