#import "../stile.typ": *

= Answer Set Programming

#fonte[capitolo 10, pp. 123--144.]

L'*Answer Set Programming* (ASP) è un approccio alternativo non solo alla negazione, ma a tutta la programmazione dichiarativa. Non si pone una domanda a un interprete: si descrive un problema in modo che *ogni modello del programma sia una soluzione*.

== Regole e vincoli

#definition(name: [Regola e vincolo ASP])[
  - Una *regola* ha la forma #h(0.4em) $L_0 <- L_1, ..., L_m, naf L_(m+1), ..., naf L_n$.
  - Un *vincolo* è una regola senza testa: #h(0.4em) $<- L_1, ..., L_m, naf L_(m+1), ..., naf L_n$.

  Ogni $L_i$ è un atomo. Il connettivo $naf$ denota la negazione per fallimento finito; $naf L$ si chiama _naf-literal_. Un *programma* ASP è un insieme di regole; un *codice* ASP può contenere anche vincoli.
]

- La regola `a :- b, not c.` dice: se `b` è vero e non c'è motivo di credere `c`, allora `a` è vero.
- Il vincolo `:- b, not c.` dice: *scarta* ogni soluzione in cui `b` è vero e `c` no.

#appunto[Il vincolo ASP "non è un vincolo della programmazione a vincoli": non restringe il dominio di una variabile, ma elimina modelli.]

#note[
  Un *programma* ASP (senza vincoli) ha sempre almeno un modello, per esempio tutta la base di Herbrand. Un *codice* può non averne: ${p. thick thick <- p.}$ equivale a $p and not p$. Attenzione però: avere un *modello* non significa avere un *answer set*, come vedremo tra poco.
]

== Differenze con Prolog

#appunto[In ASP "non c'è SLD".]

#table(
  columns: (auto, 1fr, 1fr),
  [], [Prolog], [ASP],
  [Esecuzione], [*top-down*, guidata dal goal], [in genere *bottom-up*, dai fatti alle conclusioni],
  [Risultato], [valori per le variabili del goal], [uno o più *answer set*, cioè insiemi di atomi veri],
  [Più soluzioni], [una alla volta, con il backtracking], [ogni answer set è una soluzione],
  [Ordine di letterali e clausole], [influenza risposta e terminazione], [irrilevante],
  [Terminazione], [può entrare in ciclo, anche senza negazione], [non accade con gli ASP-solver],
  [Cut], [presente], [assente: non c'è un SLD-albero da tagliare],
  [Negazione], [problemi se il letterale non è ground], [il problema non si pone],
  [Variabili e funzioni], [uso libero], [con restrizioni, perché il programma va reso ground],
)

#example(name: [Lo stesso programma nei due mondi])[
  ```prolog
  p :- not q.
  q :- not p.
  ```
  - *Prolog*, goal `?- p.`: per `p` serve `not q`, per `q` serve `not p`, per `p`... Non termina.
  - *ASP*: due answer set, ${p}$ e ${q}$. Il programma descrive una *scelta* tra due alternative.
]

== Il significato: gli answer set

#definition(name: [Grounding di un programma])[
  $"ground"(P)$ è l'insieme di tutte le istanze ground delle regole di $P$, ottenute sostituendo alle variabili, in tutti i modi possibili, gli elementi dell'universo di Herbrand #HP.
]

Gli answer set di $P$ sono quelli di $"ground"(P)$, e vanno cercati tra i sottoinsiemi *minimali* di #BP che sono modelli.

- *Senza negazione*: c'è un unico answer set, il modello minimo $T_P #su omega$.
- *Con la negazione*: non c'è in generale un modello minimo, e *non tutti i modelli minimali sono answer set*.

#example(name: [Un modello minimale che non convince])[
  `p :- not q.` ha due modelli minimali: ${p}$ e ${q}$. Ma perché $q$ dovrebbe essere vero? Nessuna regola lo giustifica. L'answer set è solo ${p}$.
]

=== Il ridotto

L'idea: *ipotizzo* che $S$ sia l'insieme degli atomi veri, uso l'ipotesi per eliminare i $naf$, poi controllo che il programma rimasto ricostruisca *esattamente* $S$.

#definition(name: [Ridotto e answer set])[
  Sia $P$ un programma ASP ground e $S$ un insieme di atomi. Il *ridotto* $P^S$ si ottiene:
  + *rimuovendo ogni regola* il cui corpo contiene $naf L$ con $L in S$;
  + *rimuovendo tutti i naf-literal* dai corpi delle regole rimaste.

  $P^S$ non contiene $naf$, quindi ha un unico answer set: il suo modello minimo. Se questo coincide con $S$, allora $S$ è un *answer set* di $P$.
]

#appunto[$S$ è l'insieme degli atomi "che reputiamo veri".]

#example(name: [Verificare tutti i candidati])[
  ```prolog
  p :- a.
  a :- not b.
  b :- not a.
  ```
  #table(
    columns: (auto, 1.4fr, 1fr, auto),
    [$S$], [Ridotto $P^S$], [Modello minimo], [Answer set?],
    [$emptyset$], [$p <- a. thick a. thick b.$], [${p, a, b}$], [no],
    [${a}$], [$p <- a. thick a.$], [${p, a}$], [no],
    [${b}$], [$p <- a. thick b.$], [${b}$], [*sì*],
    [${p}$], [$p <- a. thick a. thick b.$], [${p, a, b}$], [no],
    [${p, a}$], [$p <- a. thick a.$], [${p, a}$], [*sì*],
  )
  Leggiamo la riga ${b}$: $b in S$, quindi `a :- not b` si cancella; $a in.not S$, quindi `b :- not a` diventa il fatto $b$.

  Gli insiemi ${a, b}$, ${b, p}$ e ${a, b, p}$ si escludono subito: contengono propriamente un answer set.
]

#example(name: [Dipendenze a catena])[
  ```prolog
  a :- not b.
  b :- not c.
  d.
  ```
  Unico answer set: ${b, d}$. Il ridotto è $b. thick d.$ Invece ${a, d}$ non lo è: il suo ridotto è $a. thick b. thick d.$, che dà ${a, b, d}$.
]

#appunto["Se $c$ è falso, $b$ è vero, e $a$ non può esistere."]

#example(name: [Niente autogiustificazioni])[
  Con `p :- p.` e `q.` l'unico answer set è ${q}$. La regola `p :- p` non basta a rendere vero $p$: sarebbe una giustificazione circolare.
]

#example(name: [Nessun answer set])[
  ```prolog
  p :- not p, d.
  d.
  ```
  Ogni modello deve contenere $d$. Restano due candidati:
  - $S_1 = {d}$: ridotto $p <- d. thick d.$, modello minimo ${d, p} eq.not S_1$;
  - $S_2 = {d, p}$: ridotto $d.$, modello minimo ${d} eq.not S_2$.

  Il programma ha un *modello*, ${p, d}$, ma *nessun answer set*.
]

#note[
  *L'intuizione*: un atomo $p$ è in un answer set solo se è *forzato* a esserlo, come testa di una regola con corpo vero. La verità di $p$ non può essere giustificata da $naf p$.
]

Di conseguenza la regola `p :- not p, d.`, se $p$ non compare altrove, *impone che $d$ sia falso*: equivale al vincolo `:- d.`

#example(name: [Regole che filtrano])[
  #table(
    columns: (1fr, 1fr),
    [$P_1$], [$P_2$],
    [`p :- not p, d.` \ `r :- not d.` \ `d :- not r.`], [`p :- not p.   p :- not d.` \ `r :- not d.` \ `d :- not r.`],
    [Le ultime due regole danno ${d}$ e ${r}$; la prima vieta $d$. Answer set: ${r}$.], [Serve $p$ giustificato da `not d`, quindi $d$ falso. Answer set: ${r, p}$.],
  )
]

#example(name: [Due esercizi svolti])[
  *10.2* #h(0.4em) `p :- not q.` #h(0.3em) `q :- not p.` #h(0.3em) `r :- p.` #h(0.3em) `r :- q.` \
  Si sceglie $p$ oppure $q$; in entrambi i casi segue $r$. Answer set: ${p, r}$ e ${q, r}$.

  *10.3* #h(0.4em) `p :- not q.` #h(0.3em) `q :- not p.` #h(0.3em) `r :- not r.` #h(0.3em) `r :- p.` \
  `r :- not r` obbliga $r$ a essere vero per un altro motivo, cioè `r :- p`. Answer set: solo ${p, r}$.
]

=== Programmi con variabili

#example(name: [Gli uccelli volano, i pinguini no])[
  ```prolog
  vola(X)     :- uccello(X), not anormale(X).
  anormale(X) :- pinguino(X).
  uccello(X)  :- pinguino(X).
  uccello(tweety).
  pinguino(skippy).
  ```
  *1. Grounding.* L'universo è ${"tweety", "skippy"}$. Ogni regola con $X$ produce due istanze, per esempio:
  ```prolog
  vola(tweety) :- uccello(tweety), not anormale(tweety).
  vola(skippy) :- uccello(skippy), not anormale(skippy).
  ```
  *2. Candidato.* $S$ = `uccello(tweety)`, `pinguino(skippy)`, `uccello(skippy)`, `anormale(skippy)`, `vola(tweety)`.

  *3. Ridotto.* `anormale(skippy)` è in $S$, quindi la regola per `vola(skippy)` sparisce. `anormale(tweety)` non c'è, quindi resta `vola(tweety) :- uccello(tweety)`.

  *4. Verifica.* Iterando $T_(P^S)$ dal vuoto si ottiene proprio $S$: è un answer set.
]

#theorem(name: [Minimalità])[Ogni answer set di $P$ è un modello minimale di $P$.]

#theorem(name: [Complessità])[
  Stabilire se un programma ground ammette modelli stabili (cioè answer set) è un problema *NP-completo*.
]

== Tecniche di programmazione in ASP

=== Vincoli

#example(name: [Generare ed eliminare])[
  ```prolog
  a :- not b.
  b :- not a.
  :- a.
  ```
  Le prime due regole generano ${a}$ e ${b}$; il vincolo elimina ${a}$. Resta ${b}$.
]

#appunto[`:- a.` è il *vincolo*.]

=== Scegliere almeno un elemento (enumerazione generica)

```prolog
scelto(X)     :- possibile(X), not non_scelto(X).
non_scelto(X) :- possibile(X), not scelto(X).
p :- scelto(X).
:- not p.
```

Le prime due regole decidono, per ogni $X$, se è scelto oppure no. `p` è vero se c'è almeno un elemento scelto.

#appunto[`:- not p.` è il *vincolo*: elimina il caso in cui nessuno è scelto.]

Con `possibile(a). possibile(b). possibile(c).` si hanno $2^3 - 1 = 7$ answer set.

=== Scegliere esattamente un elemento (scelta univoca)

```prolog
scelto(X)             :- possibile(X), not differente_da_scelto(X).
differente_da_scelto(X) :- possibile(X), scelto(Y), X != Y.
```

`X` è scelto a meno che non ne sia stato scelto un altro. Con `a`, `b`, `c` si hanno 3 answer set.

== ASP-solver: grounding e solving

Un sistema ASP lavora in *due fasi distinte*. È la differenza pratica più importante rispetto a Prolog.

#figura(grafo(15, 1.9, (
  p: (1.6, 0.9, cella(c-def-bg, c-def-bd)[programma \ con variabili], 1.5, .55),
  g: (7.5, 0.9, cella(c-note-bg, c-note-bd)[programma \ ground], 1.5, .55),
  a: (13.4, 0.9, cella(c-ex-bg, c-ex-bd)[answer set], 1.5, .55),
), (
  (a: "p", b: "g", l: [*grounding*], lato: -.3), (a: "g", b: "a", l: [*solving*], lato: -.3),
)), [Le due fasi. Il grounding è svolto da lparse o gringo, il solving da smodels o clasp.])

#definition(name: [Grounding e solving])[
  - *Grounding*: elimina le variabili. Dopo l'analisi sintattica, trasforma $P$ in una forma ottimizzata di $"ground"(P)$.
  - *Solving*: riceve il programma senza variabili e ne calcola gli answer set.
]

#example(name: [Le due fasi su un esempio concreto])[
  ```prolog
  persona(anna). persona(bruno).
  invitato(X)     :- persona(X), not non_invitato(X).
  non_invitato(X) :- persona(X), not invitato(X).
  :- invitato(anna), invitato(bruno).
  ```
  *Grounding.* Le due regole con $X$ diventano quattro. `persona(anna)` è un fatto, quindi il grounder lo toglie dai corpi:
  ```prolog
  invitato(anna)      :- not non_invitato(anna).
  non_invitato(anna)  :- not invitato(anna).
  invitato(bruno)     :- not non_invitato(bruno).
  non_invitato(bruno) :- not invitato(bruno).
  :- invitato(anna), invitato(bruno).
  ```
  Non è stata presa alcuna decisione: abbiamo solo riscritto il programma.

  *Solving.* Ora si decide: $2 times 2 = 4$ combinazioni, meno quella vietata dal vincolo. Tre answer set: solo Anna, solo Bruno, nessuno.
]

#table(
  columns: (auto, 1fr, 1fr),
  [], [Grounding], [Solving],
  [Domanda], [Quali istanze delle regole esistono?], [Quali atomi sono veri?],
  [Ingresso], [programma con variabili], [programma proposizionale],
  [Uscita], [programma proposizionale], [answer set],
  [Rischio], [programma ground *troppo grande*], [ricerca *troppo lunga*],
  [Strumenti], [lparse, gringo], [smodels, clasp],
)

#appunto["Clingo attualmente è il più efficiente." Unisce grounder (gringo) e solver (clasp) in un solo comando.]

#note[
  *E Prolog?* Prolog *non* fa grounding: le variabili restano tali e ricevono un valore durante la derivazione, grazie all'unificazione. Per questo può trattare domini infiniti come `num/1`, ma può anche non terminare. ASP prepara tutto prima: deve quindi poter costruire un programma ground *finito*.
]

#integrazione(titolo: [perché il grounding può esplodere])[
  Una regola con $k$ variabili su un dominio di $n$ elementi può avere fino a $n^k$ istanze. Con $n = 100$:
  - 2 variabili: $10 thin 000$ istanze;
  - 3 variabili: $1 thin 000 thin 000$ di istanze.

  Nei programmi ASP conviene quindi usare poche variabili per regola.
]

== Dependency graph

Perché il grounding sia finito, per ogni variabile si deve poter stabilire un insieme *finito* di valori possibili. Il programma deve essere *strongly range restricted*. Per definirlo serve il grafo delle dipendenze.

#definition(name: [Dependency graph])[
  Il *dependency graph* $D_P$ è un grafo etichettato:
  - i *nodi* sono i simboli di predicato di $P$;
  - c'è un *arco* da $p_i$ a $p_j$ se in una regola $p_i$ è nella testa e $p_j$ nel corpo;
  - l'*etichetta* è $+$ se $p_j$ compare in un letterale positivo, $-$ se compare sotto $naf$. Può essere anche la coppia $+, -$.

  Un ciclo è *negativo* se almeno una delle sue etichette contiene $-$.
]

#appunto[Gli archi vanno dalla *testa* al *corpo*.]

#definition(name: [Predicato di dominio])[
  $p$ è un *predicato di dominio* se nessun cammino che parte da $p$ contiene cicli negativi.
]

Intuitivamente è un predicato di cui *si sa già tutto* prima di cercare le soluzioni: le sue istanze vere sono finite e calcolabili.

#definition(name: [Strongly range restricted])[
  Una regola è *strongly range restricted* se ogni sua variabile compare anche in un *predicato di dominio* nel corpo. Un programma lo è se lo sono tutte le sue regole.
]

#example(name: [Costruire il grafo, trovare l'errore, correggerlo])[
  ```prolog
  differente_da_scelto(X) :- scelto(Y), X != Y.
  scelto(X) :- possibile(X), not differente_da_scelto(X).
  possibile(a). possibile(b). possibile(c).
  ```
  *1. Gli archi.* Prima regola: `differente_da_scelto` #sym.arrow.r `scelto` con $+$. Seconda: `scelto` #sym.arrow.r `possibile` con $+$ e `scelto` #sym.arrow.r `differente_da_scelto` con $-$.

  #figura(grafo(13, 3.4, (
    d: (6.5, 0.35, `differente_da_scelto`, 2, .32), s: (2.2, 2.9, `scelto`, .85, .32), p: (10.8, 2.9, `possibile`, 1.1, .32),
  ), (
    (a: "d", b: "s", l: $+$, curva: .55), (a: "s", b: "d", l: $-$, curva: .55, colore: c-warn-bd), (a: "s", b: "p", l: $+$),
    (a: "d", b: "p", l: [$+$ in $P'$], tratto: "dashed"),
  )), [$D_P$ con linee continue; l'arco tratteggiato si aggiunge in $P'$.])

  *2. I cicli.* `scelto` #sym.arrow.r `differente_da_scelto` #sym.arrow.r `scelto` contiene un $-$: è negativo.

  *3. I predicati di dominio.* Solo `possibile`: da esso non parte alcun arco.

  *4. Il controllo.* Nella prima regola `X` non compare in alcun predicato di dominio: `X` potrebbe essere qualunque cosa. $P$ *non* è strongly range restricted.

  *5. La correzione* $P'$: si aggiunge `possibile` per ogni variabile.
  ```prolog
  differente_da_scelto(X) :- possibile(X), possibile(Y), scelto(Y), X != Y.
  ```
]

#appunto[
  - In `scelto(X) :- possibile(X), not differente_da_scelto(X)` il primo letterale dà $+$, il secondo $-$.
  - `possibile` "non ha cicli negativi", quindi è di dominio.
]

#note[
  Questa è la condizione richiesta da *lparse*. In clingo basta che le regole siano *safe*: ogni variabile deve comparire in un letterale *positivo* del corpo, anche se non è di dominio (si veda il riassunto della guida).
]

== La negazione esplicita

`not p` significa "$p$ non è dimostrabile", non "$p$ è falso". A volte serve la seconda cosa.

#definition(name: [Negazione esplicita])[
  `-p` afferma che $p$ *è falso*. È simile alla negazione della logica classica e deve essere *dimostrata*, come ogni altro atomo. Un answer set non può contenere sia `p` sia `-p`.
]

#example(name: [Il fiume con i piraña])[
  ```prolog
  attraversa :- not ci_sono_pirana.     % attraverso se NON SO che ci sono
  attraversa :- -ci_sono_pirana.        % attraverso se SO che NON ci sono
  ```
  Di fronte a un fiume torbido, la prima regola ci fa attraversare solo perché non abbiamo visto nulla. La seconda richiede una prova dell'assenza: è quella che vogliamo.
]

#appunto[La keyword `not` è la _negation as failure_.]

#example(name: [Combinare le due negazioni])[
  `-q :- not p.` si legge "$q$ è falso se non c'è evidenza che $p$ sia vero". Unico answer set: ${"-q"}$.
]

#example(name: [Tweety è ferito])[
  ```prolog
  vola(X)  :- uccello(X), not -vola(X).
  -vola(X) :- pinguino(X).
  uccello(tweety).   uccello(skippy).   pinguino(skippy).
  ```
  Un uccello vola *a meno che non si sappia che non vola*. Answer set: `vola(tweety)`, `-vola(skippy)` e i tre fatti.

  Se scopriamo che Tweety è ferito basta aggiungere il fatto `-vola(tweety).`: la conclusione cambia senza toccare le regole.
]

#appunto[In `not -vola(tweety)`: `not` è la negation as failure, `-vola(tweety)` è un'*informazione negativa*.]

== Esercizi: onesti e bugiardi

#appunto[Conviene "dividere i programmi logici in 2 file: dati e regole".]

Su un'isola gli onesti dicono sempre la verità e i bugiardi mentono sempre.

#integrazione(titolo: [soluzione dell'esercizio 10.10])[
  A dice: "io e B siamo entrambi bugiardi".
  ```asp
  abitante(a;b).
  1 { onesto(X) ; bugiardo(X) } 1 :- abitante(X).

  parla(a).
  frase(a) :- bugiardo(a), bugiardo(b).     % quando la frase di A e' vera
  :- parla(X), onesto(X), not frase(X).     % un onesto non dice il falso
  :- parla(X), bugiardo(X), frase(X).       % un bugiardo non dice il vero
  ```
  Un solo answer set: *A bugiardo, B onesto*. Se A fosse onesto, la sua frase lo direbbe bugiardo.
]

#integrazione(titolo: [soluzione dell'esercizio 10.11])[
  A dice: "B e C sono onesti". B dice: "A è bugiardo e C è onesto".
  ```asp
  abitante(a;b;c).
  1 { onesto(X) ; bugiardo(X) } 1 :- abitante(X).

  parla(a;b).
  frase(a) :- onesto(b), onesto(c).
  frase(b) :- bugiardo(a), onesto(c).
  :- parla(X), onesto(X), not frase(X).
  :- parla(X), bugiardo(X), frase(X).
  ```
  Un solo answer set: *sono tutti e tre bugiardi*.
]
