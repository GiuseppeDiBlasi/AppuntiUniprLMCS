// Compila questo file: typst compile main.typ
#import "stile.typ": *

// T e F davanti a un atomo: "assegnato vero" e "assegnato falso"
#let T(x) = $upright(bold(T)) #x$
#let F(x) = $upright(bold(F)) #x$

#show: academic-paper.with(
  title: "Come ragiona un ASP solver",
  subtitle: "Unit propagation e backjumping",
  authors: ((name: "Giuseppe Di Blasi & Chiara Grassi", affiliation: "Scienze Informatiche, Università di Parma"),),
  date: "Dicembre 2026",
  abstract: [Riassunto breve del capitolo "Solving" delle slide di Torsten Schaub, _Answer Set Solving in Practice_. I dettagli tecnici sono ridotti al minimo. Al centro ci sono le due idee che rendono veloce un solver come clasp: propagare le conseguenze obbligate e, dopo un errore, tornare indietro nel punto giusto.],
  toc: false,
)
#show: impaginazione

= L'idea generale

Dopo il grounding resta un programma senza variabili. Il solver deve decidere, per ogni atomo, se è *vero* o *falso*.

Provare tutte le combinazioni è impossibile: con 100 atomi sarebbero $2^100$. Il solver alterna quindi tre attività:
+ *propagare*: assegnare tutto ciò che è *obbligato*;
+ *decidere*: se nulla è obbligato, *scegliere* un valore;
+ *imparare*: se nasce una contraddizione, capirne la causa e tornare indietro.

L'idea delle slide è esprimere tutte le deduzioni dell'ASP con *un solo meccanismo*, la unit propagation sui nogood, già usato con successo per il problema SAT.

== Nogood: le combinazioni vietate

Scriviamo $#T($a$)$ per "$a$ è vero" e $#F($a$)$ per "$a$ è falso".

#definition(name: [Nogood])[
  Un *nogood* è un insieme di assegnamenti che *non possono valere tutti insieme*. Una soluzione assegna un valore a tutto senza contenere per intero alcun nogood.
]

#example(name: [Leggere un nogood])[
  ${#T($a$), #F($b$)}$ vieta "$a$ vero e $b$ falso". Quindi se $a$ è vero, anche $b$ deve esserlo.
]

I nogood si ricavano dal programma. Dalle regole `x :- y.` e `x :- not z.` si ottiene, per esempio:
- ${#F($x$), #T($y$)}$: non può essere che $y$ sia vero e $x$ falso;
- "$x$ vero con entrambi i corpi falsi" è vietato: $x$ ha bisogno di una giustificazione.

Alcuni nogood aggiuntivi (_loop nogood_) vietano le giustificazioni circolari, come `a :- b.` con `b :- a.` Possono essere moltissimi, quindi il solver li aggiunge solo quando servono.

= Unit propagation

#definition(name: [Unit propagation])[
  Se *tutti gli elementi di un nogood tranne uno* sono già assegnati, quello rimasto deve assumere il valore *opposto*, altrimenti il nogood sarebbe violato.

  La propagazione ripete questo passo finché non si può più dedurre nulla.
]

È il ragionamento del sudoku: se in una riga manca una sola casella, il numero è obbligato. Non si tira a indovinare.

#example(name: [Una catena di deduzioni])[
  Nogood: #h(0.3em) (1) ${#F($b$)}$ #h(0.6em) (2) ${#F($a$), #T($b$)}$ #h(0.6em) (3) ${#T($a$), #F($b$)}$

  #table(
    columns: (auto, 1.7fr, auto),
    [Passo], [Ragionamento], [Assegnamento],
    [1], [il nogood (1) ha un solo elemento: $b$ non può essere falso], [$#T($b$)$],
    [2], [nel (2) $#T($b$)$ vale, quindi $#F($a$)$ non può valere], [$#T($b$), #T($a$)$],
    [3], [nel (3) $#F($b$)$ è già smentito: non c'è altro da dedurre], [fine],
  )
  Soluzione trovata *senza fare alcuna scelta*.
]

Durante la propagazione possono accadere tre cose:
- *tutto è assegnato* senza violazioni: abbiamo una soluzione;
- *qualcosa resta libero*: il solver deve fare una *decisione*;
- *un nogood è violato*: c'è un *conflitto*.

== Decisioni e livelli

Ogni decisione apre un nuovo *livello*, e tutto ciò che ne segue per propagazione appartiene allo stesso livello. Il livello 0 contiene solo ciò che è obbligato, senza scelte.

#note[Un conflitto al livello 0 significa che non c'è alcuna scelta da ritrattare: il programma *non ha answer set*.]

= Backjumping

Quando nasce un conflitto bisogna annullare qualcosa. Ma che cosa?

#table(
  columns: (auto, 1fr, 1fr),
  [], [Backtracking (DPLL)], [Backjumping (CDCL)],
  [Torna], [all'*ultima* decisione], [fino al livello *rilevante* per il conflitto, anche saltandone molti],
  [Poi], [prova il valore opposto], [la propagazione deduce da sola un nuovo valore],
  [Impara], [nulla: può ripetere lo stesso errore], [un nuovo nogood che vieta quell'errore],
  [Esempio], [smodels], [clasp],
)

#integrazione(titolo: [un'analogia])[
  Scegli nell'ordine: destinazione, albergo, ristorante. Poi scopri che il passaporto è scaduto, e quella destinazione lo richiede.
  - Il *backtracking* cambia ristorante, poi albergo, e ogni volta sbatte sullo stesso problema.
  - Il *backjumping* capisce che la causa è la *destinazione* e torna direttamente lì. In più ricorda: "senza passaporto, niente mete di quel tipo".
]

== Che cosa succede dopo un conflitto

#definition(name: [Le quattro mosse])[
  + *Analizza*: partendo dal nogood violato si risale alle cause, sostituendo a ogni deduzione il motivo che l'ha prodotta. Ci si ferma quando resta *un solo* elemento del livello attuale.
  + *Impara*: il risultato è un nuovo nogood, che viene memorizzato.
  + *Salta indietro*: si torna al livello più alto tra quelli degli *altri* elementi del nogood. I livelli intermedi si cancellano.
  + *Propaga*: lì il nogood imparato ha un solo elemento non assegnato, quindi la unit propagation ne deduce l'opposto.
]

Backjumping e unit propagation lavorano quindi insieme: il salto porta esattamente nel punto in cui il nogood appena imparato produce una *nuova* deduzione.

== L'esempio delle slide

```asp
x :- not y.      u :- x, y.      v :- x.
y :- not x.      u :- v.         v :- u, y.
w :- not x, not y.
```

#block(sticky: true)[*Prima parte: verso il conflitto*]

#table(
  columns: (auto, 1.2fr, 1.8fr),
  [Livello], [Decisione], [Conseguenze per propagazione],
  [1], [$u$ vero], [nessuna],
  [2], [il corpo "`not x, not y`" è falso], [$w$ falso],
  [3], [il corpo "`not y`" è falso], [$x$ falso, $y$ vero, $v$ vero, ...],
)

Al livello 3 $u$ e $v$ sono veri, ma si giustificano *solo a vicenda*: `u` grazie a `v`, e `v` grazie a `u` (con `y`). Un sostegno esterno potrebbe venire solo da $x$, che è falso. È una giustificazione circolare: *conflitto*.

*Seconda parte: analisi.* Risalendo alle cause restano due elementi:
$ {#T($u$), #F($x$)} $
cioè: *$u$ vero e $x$ falso non possono stare insieme*.

*Terza parte: salto.* $#T($u$)$ è del livello 1, $#F($x$)$ del livello 3. La decisione del livello 2 *non c'entra*: si salta direttamente al livello 1.

#figura(
  grafo(
    14,
    3.5,
    (
      l1: (1.9, 1.9, cella(c-def-bg, c-def-bd)[*Livello 1* \ $u$ vero], 1.45, .55),
      l2: (5.7, 1.9, cella(rgb("#f4f4f6"), rgb("#7a7f87"))[*Livello 2* \ irrilevante], 1.45, .55),
      l3: (9.5, 1.9, cella(c-note-bg, c-note-bd)[*Livello 3* \ $x$ falso], 1.45, .55),
      c: (12.8, 1.9, text(fill: c-warn-bd, weight: "bold")[conflitto], .8, .3),
    ),
    (
      (a: "l1", b: "l2"),
      (a: "l2", b: "l3"),
      (a: "l3", b: "c", colore: c-warn-bd),
      (a: "l3", b: "l1", curva: 2.6, l: [*backjumping*], colore: c-ex-bd),
    ),
  ),
  [Il salto dal livello 3 al livello 1 ignora il livello 2.],
)

*Quarta parte: propagazione al livello 1.* Con $u$ vero, il nogood imparato obbliga $x$ a essere vero. Da qui tutto segue senza nuove decisioni: $v$ vero, $y$ falso, $w$ falso.

Answer set trovato: ${u, v, x}$.

= In sintesi

- La *unit propagation* deduce ciò che è obbligato, e riduce le scelte da fare.
- Un *conflitto* non è solo un errore da annullare: analizzandolo si *impara* un nogood.
- Il *backjumping* torna alla scelta che conta davvero, saltando quelle irrilevanti.
- Non si inverte mai "a mano" una decisione: è il nogood imparato a spingere la ricerca in una zona nuova.

#table(
  columns: (auto, 1fr),
  [Termine], [In una frase],
  [Nogood], [combinazione di assegnamenti vietata],
  [Unit propagation], [manca un solo elemento: il suo valore è obbligato],
  [Decisione], [scelta fatta quando nulla è obbligato],
  [Livello], [numero di decisioni attive quando un valore è stato assegnato],
  [Conflitto], [un nogood è violato],
  [Backjumping], [ritorno diretto al livello rilevante per il conflitto],
)
