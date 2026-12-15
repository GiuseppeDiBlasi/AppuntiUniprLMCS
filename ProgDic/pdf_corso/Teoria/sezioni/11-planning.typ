#import "../stile.typ": *

= Answer set planning

#fonte[capitolo 12, pp. 161--174.]

Finora il mondo era fermo. In un problema di *planning* (pianificazione) il mondo *cambia* a causa di azioni, e la domanda è:

#align(center)[_quale sequenza di azioni porta dallo stato iniziale a quello desiderato?_]

== Descrivere il mondo: il linguaggio $cal(A)$

#definition(name: [Fluente, stato, azione, situazione])[
  - Un *fluente* esprime una proprietà di un oggetto del mondo, che può cambiare nel tempo.
  - Lo *stato* del mondo è rappresentato dall'insieme dei fluenti: quelli nell'insieme sono veri, gli altri falsi.
  - Un'*azione* modifica l'insieme dei fluenti veri, portando il mondo da uno stato a un altro.
  - Una *situazione* è la sequenza delle azioni compiute a partire dallo stato iniziale.
]

#appunto["Fluente = predicato": si può pensare a un fluente come a un predicato il cui valore di verità dipende dal momento.]

#definition(name: [Effect proposition])[
  Descrive l'effetto di un'azione:
  $ a "causes" f "if" p_1, ..., p_n, not q_1, ..., not q_r. $
  Se nello stato attuale i $p_i$ sono veri e i $q_j$ falsi, eseguire $a$ rende vero $f$. Se $f$ è della forma $not g$, rende falso $g$. La parte "if" può mancare.
]

#example(name: [Prendere un blocco])[
  Tre blocchi $b_1, b_2, b_3$ sono sul tavolo. L'azione `prendi(X)`:
  $ "prendi"(X) "causes" not "sul_tavolo"(X), not "mano_vuota", not "libero"(X), "afferrato"(X). $
  È uno *schema*: vale per ogni blocco, quindi riassume tre proposizioni.
]

Un insieme di effect proposition deve essere *consistente*: non può accadere che la stessa azione, nello stesso stato, renda vero sia $f$ sia $not f$.

Per le osservazioni si usano due forme: $"initially" f$ ("all'inizio vale $f$") e $f "after" a_1, ..., a_m$ ("$f$ vale dopo quelle azioni").

== Quattro tipi di ragionamento

#table(
  columns: (auto, 1fr, 1.1fr),
  [Tipo], [Che cosa so], [Che cosa voglio sapere],
  [Proiezione temporale], [solo lo stato iniziale], [il futuro, dopo certe azioni],
  [Ragionamento sulla situazione iniziale], [informazioni su varie situazioni], [com'era l'inizio],
  [Assimilazione di osservazioni], [osservazioni su stato iniziale e successivi], [entrambe le cose],
  [*Planning*], [mondo $D$, stato iniziale $O$, goal $G$], [*quali azioni* compiere],
)

#definition(name: [Piano])[
  Dati una descrizione del mondo $D$, osservazioni $O$ sullo stato iniziale e un insieme di fluenti $G = {g_1, ..., g_ell}$ (il *goal*), un *piano* è una sequenza $a_1, ..., a_n$ tale che $g_j "after" a_1, ..., a_n$ per ogni $j$.
]

#example(name: [Il tacchino])[
  Due azioni:
  $ &"carica" "causes" "fucile_carico" \ &"spara" "causes" not "tacchino_vivo" "if" "fucile_carico" $
  Goal: $not "tacchino_vivo"$. Sappiamo solo che all'inizio il tacchino è vivo.
  - `spara` *non* è un piano: il fucile potrebbe essere scarico.
  - `carica; spara` è un piano.
  - Se sapessimo anche $"initially" "fucile_carico"$, basterebbe `spara`.
]

== Tradurre in ASP: calcolo delle situazioni

Si usano tre entità: situazioni, azioni e fluenti. `res(a,s)` è la *situazione che si ottiene da `s` compiendo `a`*; `holds(f,s)` dice che `f` vale in `s`.

#appunto[`holds` "controlla la validità del fluente" in una situazione.]

#table(
  columns: (1.1fr, 1.6fr),
  [In $cal(A)$], [In ASP],
  [$a "causes" f "if" p, not q$], [`holds(f,res(a,S)) :- holds(p,S), not holds(q,S).`],
  [$a "causes" not g "if" p, not q$], [`ab(g,a,S) :- holds(p,S), not holds(q,S).`],
  [$"initially" f$], [`holds(f,s0).`],
  [inerzia], [`holds(F,res(A,S)) :- holds(F,S), not ab(F,A,S).`],
)

=== La regola di inerzia

Se sposto un libro, il colore delle pareti non cambia. È ovvio per noi, ma non per un programma: senza dirlo, dopo ogni azione non si saprebbe più nulla degli altri fluenti.

#definition(name: [Inerzia])[
  Un fluente *non cambia valore* se il cambiamento non è esplicitamente stabilito da una effect proposition:
  ```prolog
  holds(F,res(A,S)) :- holds(F,S), not ab(F,A,S).
  ```
  Ciò che era vero resta vero, a meno che sia "anormale" (`ab`) rispetto all'azione $A$.
]

È un uso tipico della negazione per fallimento: *per default* le cose restano come sono.

== Tradurre in ASP: il tempo esplicito

Il calcolo delle situazioni va bene per *verificare* un piano dato. Per *trovarlo* conviene introdurre il tempo: al posto della situazione si usa un istante $T$, e `occurs(a,T)` dice che l'azione `a` avviene al tempo `T`.

*1. Effetto positivo*, $a "causes" f "if" p, not q$:
```prolog
holds(f,T+1) :- occurs(a,T), holds(p,T), not_holds(q,T).
ab(f,a,T)    :- occurs(a,T), holds(p,T), not_holds(q,T).
```
*2. Effetto negativo*, $a "causes" not g "if" p, not q$:
```prolog
not_holds(g,T+1) :- occurs(a,T), holds(p,T), not_holds(q,T).
ab(g,a,T)        :- occurs(a,T), holds(p,T), not_holds(q,T).
```
*3. Stato iniziale*: `holds(f,1).` oppure `not_holds(g,1).`

*4. Inerzia*, sia per ciò che è vero sia per ciò che è falso:
```prolog
holds(F,T+1)     :- occurs(A,T), holds(F,T),     not ab(F,A,T).
not_holds(F,T+1) :- occurs(A,T), not_holds(F,T), not ab(F,A,T).
```

=== Dalla proiezione al planning

Finora le azioni erano date. Per *cercarle* si fissa la lunghezza $ell$ del piano e si aggiungono:

```prolog
not_occurs(A,T) :- occurs(B,T), A != B.        % genera: una e una sola
occurs(A,T)     :- T <= l, not not_occurs(A,T). %   azione per istante
:- not holds(h,l+1).                           % verifica: goal raggiunto
```

Le prime due regole sono la *scelta univoca* vista nel capitolo su ASP, ripetuta a ogni istante. L'ultima scarta i piani che non raggiungono il goal. *Ogni answer set è un piano.*

#note[
  Così si accettano solo piani di lunghezza *esattamente* $ell$. Per ammetterne di più corti si aggiunge un'azione fittizia `no-op`, che non ha effetti e lascia solo scorrere il tempo.
]

#integrazione(titolo: [il tacchino in clingo, completo])[
  ```asp
  #const l = 2.
  tempo(1..l).   azione(carica;spara).

  % stato iniziale
  holds(tacchino_vivo,1).   not_holds(fucile_carico,1).

  1 { occurs(A,T) : azione(A) } 1 :- tempo(T).               % genera

  holds(fucile_carico,T+1)     :- occurs(carica,T).          % effetti
  ab(fucile_carico,T)          :- occurs(carica,T).
  not_holds(tacchino_vivo,T+1) :- occurs(spara,T), holds(fucile_carico,T).
  ab(tacchino_vivo,T)          :- occurs(spara,T), holds(fucile_carico,T).

  holds(F,T+1)     :- holds(F,T),     tempo(T), not ab(F,T). % inerzia
  not_holds(F,T+1) :- not_holds(F,T), tempo(T), not ab(F,T).

  :- not not_holds(tacchino_vivo,l+1).                       % goal
  #show occurs/2.
  ```
  Unico piano: `occurs(carica,1) occurs(spara,2)`. Con $ell = 1$ non esistono piani.
]

== Il mondo dei blocchi

Blocchi sul tavolo o impilati, e una mano che ne sposta uno alla volta. I *fluenti* sono `sopra(X,Y)`, `sul_tavolo(X)`, `libero(X)`, `mano_vuota` e `afferrato(X)`.

#figura(grafo(13, 2.6, (
  a: (2, 0.55, rect(width: .8cm, height: .6cm, fill: c-def-bg, stroke: c-def-bd)[#align(center + horizon)[a]], .4, .3),
  b: (2, 1.18, rect(width: .8cm, height: .6cm, fill: c-ex-bg, stroke: c-ex-bd)[#align(center + horizon)[b]], .4, .3),
  c: (3.8, 1.18, rect(width: .8cm, height: .6cm, fill: c-note-bg, stroke: c-note-bd)[#align(center + horizon)[c]], .4, .3),
  t: (2.9, 1.52, line(length: 4cm), 2, .05), i: (2.9, 2.1, [stato iniziale], 1, .2),
  a2: (10, -0.08, rect(width: .8cm, height: .6cm, fill: c-def-bg, stroke: c-def-bd)[#align(center + horizon)[a]], .4, .3),
  c2: (10, 0.55, rect(width: .8cm, height: .6cm, fill: c-note-bg, stroke: c-note-bd)[#align(center + horizon)[c]], .4, .3),
  b2: (10, 1.18, rect(width: .8cm, height: .6cm, fill: c-ex-bg, stroke: c-ex-bd)[#align(center + horizon)[b]], .4, .3),
  t2: (10, 1.52, line(length: 3cm), 2, .05), g: (10, 2.1, [goal], 1, .2),
  x: (5.6, 0.8, [], .1, .1), y: (7.8, 0.8, [], .1, .1),
), ((a: "x", b: "y"),)), [Da "a su b, c sul tavolo" alla pila a--c--b.])

Ogni azione ha *condizioni di eseguibilità* ed *effetti*:

#table(
  columns: (auto, 1.2fr, 1.2fr, 1.2fr),
  [Azione], [Eseguibile se], [Diventa vero], [Diventa falso],
  [`prendi(X)`], [`libero(X)`, `sul_tavolo(X)`, `mano_vuota`], [`afferrato(X)`], [`libero(X)`, `sul_tavolo(X)`, `mano_vuota`],
  [`appoggia(X)`], [`afferrato(X)`], [`libero(X)`, `sul_tavolo(X)`, `mano_vuota`], [`afferrato(X)`],
  [`impila(X,Y)`], [`afferrato(X)`, `libero(Y)`], [`libero(X)`, `sopra(X,Y)`, `mano_vuota`], [`afferrato(X)`, `libero(Y)`],
  [`prendi_da_pila(X,Y)`], [`sopra(X,Y)`, `libero(X)`, `mano_vuota`], [`afferrato(X)`, `libero(Y)`], [`sopra(X,Y)`, `libero(X)`, `mano_vuota`],
)

Il programma si divide in due parti:
- *regole dipendenti dal dominio*: blocchi, fluenti, azioni, condizioni, effetti, stato iniziale e goal;
- *regole indipendenti dal dominio*: tempo, inerzia, scelta dell'azione, controllo del goal. Si riusano per qualunque problema di planning.

#example(name: [Regole dipendenti dal dominio])[
  ```asp
  blocco(a;b;c).

  azione(prendi(X))           :- blocco(X).
  azione(appoggia(X))         :- blocco(X).
  azione(impila(X,Y))         :- blocco(X), blocco(Y), X != Y.
  azione(prendi_da_pila(X,Y)) :- blocco(X), blocco(Y), X != Y.

  % condizioni di eseguibilita': un fatto per ogni prerequisito
  exec(prendi(X), (libero(X);sul_tavolo(X);mano_vuota)) :- blocco(X).
  exec(appoggia(X), afferrato(X)) :- blocco(X).
  exec(impila(X,Y), (afferrato(X);libero(Y))) :- azione(impila(X,Y)).
  exec(prendi_da_pila(X,Y), (sopra(X,Y);libero(X);mano_vuota))
      :- azione(prendi_da_pila(X,Y)).

  % effetti: neg(F) significa "F diventa falso"
  causa(prendi(X), (afferrato(X); neg(libero(X));
                    neg(sul_tavolo(X)); neg(mano_vuota)))
      :- blocco(X).
  causa(appoggia(X), (libero(X); sul_tavolo(X);
                      mano_vuota; neg(afferrato(X))))
      :- blocco(X).
  causa(impila(X,Y), (libero(X); sopra(X,Y); mano_vuota;
                      neg(afferrato(X)); neg(libero(Y))))
      :- azione(impila(X,Y)).
  causa(prendi_da_pila(X,Y),
        (afferrato(X); libero(Y); neg(sopra(X,Y));
         neg(libero(X)); neg(mano_vuota)))
      :- azione(prendi_da_pila(X,Y)).

  iniziale(mano_vuota; libero(a); libero(c)).
  iniziale(sul_tavolo(c); sul_tavolo(b); sopra(a,b)).
  finale(sopra(a,c);sopra(c,b)).
  ```
]

#integrazione(titolo: [regole indipendenti dal dominio, versione clingo])[
  ```asp
  #const l = 6.
  tempo(1..l).

  holds(F,1) :- iniziale(F).
  1 { occurs(A,T) : azione(A) } 1 :- tempo(T).          % genera
  :- occurs(A,T), exec(A,F), not holds(F,T).            % non eseguibile
  negato(neg(F)) :- causa(_,neg(F)).
  holds(F,T+1) :- occurs(A,T), causa(A,F), not negato(F).   % effetti
  ab(F,T)      :- occurs(A,T), causa(A,neg(F)).
  holds(F,T+1) :- holds(F,T), tempo(T), not ab(F,T).    % inerzia
  :- finale(F), not holds(F,l+1).                       % goal
  #show occurs/2.
  ```
  Il piano più corto ha 6 azioni ed è unico:
  + `prendi_da_pila(a,b)`
  + `appoggia(a)`
  + `prendi(c)`
  + `impila(c,b)`
  + `prendi(a)`
  + `impila(a,c)`

  Con $ell = 5$ non c'è soluzione.
]

#warning[
  Nel PDF (p. 171) il controllo del goal contiene due refusi: `not_goal(T) :- ..., holds(F,T)` dovrebbe avere `not holds(F,T)`, e `goal(T)` dovrebbe usare `not not_goal(T)`. Il testo che le accompagna descrive infatti questo comportamento.
]

=== Lo stesso problema in Prolog

In Prolog il planning è una *ricerca di un cammino* nello spazio degli stati. Si parte dallo stato iniziale, si prova un'azione legale, si calcola lo stato successivo e si continua in profondità.

```prolog
ricerca(Goal,Goal,_,[]).
ricerca(Stato,Goal,Visitati,[Azione|Azioni]) :-
    azione_legale(Azione,Stato),
    prossimo_stato(Azione,Stato,Prossimo),
    not member(Prossimo,Visitati),
    ricerca(Prossimo,Goal,[Prossimo|Visitati],Azioni).
```

La lista `Visitati` evita di tornare su stati già incontrati e di girare in ciclo.

#table(
  columns: (auto, 1fr, 1fr),
  [], [ASP], [Prolog],
  [Che cosa scrivo], [azioni, effetti, goal], [anche *come cercare*],
  [Lunghezza del piano], [va fissata prima ($ell$)], [non serve fissarla],
  [Piano trovato], [di lunghezza $ell$: provando $ell$ crescenti, il più corto], [il primo in profondità, spesso non il più corto],
  [Risposta], [un answer set per ogni piano], [un valore per la variabile `Piano`],
)

== Le torri di Hanoi

Quattro dischi da spostare dal primo al terzo perno, uno alla volta e mai un disco grande su uno piccolo. Il disco 1 è il più piccolo. I fluenti sono `infilato(D,P,T)` e `in_cima(D,P,T)`.

#example(name: [Hanoi in clingo])[
  ```asp
  #const n = 16.
  tempo(1..n).   passo(1..n-1).   perno(1..3).   disco(1..4).
  infilato(1..4,1,1).                                     % stato iniziale

  1 { mossa(D,P1,P2,S) : disco(D), perno(P1), perno(P2), P1 != P2 } 1
      :- passo(S).

  % effetto della mossa, poi inerzia
  infilato(D,P2,S+1) :- mossa(D,P1,P2,S).
  cambia(D,S)        :- mossa(D,P1,P2,S).
  infilato(D,P,S+1)  :- infilato(D,P,S), passo(S), not cambia(D,S).

  coperto(D,P,T) :- infilato(D,P,T), infilato(D1,P,T), D1 < D.
  in_cima(D,P,T) :- infilato(D,P,T), not coperto(D,P,T).

  % si muove solo il disco in cima, mai sopra uno piu' piccolo
  :- mossa(D,P1,P2,S), not in_cima(D,P1,S).
  :- mossa(D,P1,P2,S), infilato(D1,P2,S), D1 < D.
  % goal
  :- disco(D), not infilato(D,3,n).
  #show mossa/4.
  ```
  Con $n = 16$ istanti si hanno 15 mosse, il minimo per 4 dischi ($2^4 - 1$). La soluzione è unica.
]

#appunto[
  - Il vincolo `P1 = P2` serve a "evitare mosse banali": qui è diventato `P1 != P2` nella scelta.
  - *Un solo movimento per ogni istante*: nel PDF è un vincolo separato, ma "si poteva mettere nell'aggregato". È ciò che fa la regola `1 { ... } 1`.
  - "Per multishot solo `S`": nella versione multishot il passo $S$ non si elenca con `passo(S)`, ma è il parametro che cresce a ogni iterazione (si veda il riassunto della guida).
]
