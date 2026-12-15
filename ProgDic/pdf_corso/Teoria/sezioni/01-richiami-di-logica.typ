#import "../stile.typ": *

= Richiami di logica del prim'ordine

#fonte[capitolo 2, pp. 12--24.]

La programmazione logica descrive un problema con formule. Per farlo servono tre ingredienti: *costanti* (gli oggetti), *funzioni* (oggetti costruiti da altri oggetti) e *predicati* (proprietà, vere o false).

#appunto[
  Dal linguaggio naturale alle formule:
  - "Esiste un uomo": $exists X thin p(X)$
  - "Tutti gli uomini sono mortali": $forall X (p(X) -> m(X))$
  - "Non tutti gli uomini sono italiani": $not forall X (p(X) -> i(X))$
  - "Ogni numero naturale è pari o dispari": $forall N (n(N) -> (p(N) or d(N)))$
]

== Alfabeto e termini

#definition(name: [Alfabeto])[
  Un linguaggio del primo ordine è determinato da un *alfabeto* $Sigma$ composto da:
  - un insieme $Pi$ di simboli di *predicato*;
  - un insieme $cal(F)$ di simboli di *funzione* (e di costante);
  - un insieme infinito numerabile $cal(V)$ di *variabili*.

  La funzione di *arità* $"ar"$ dice quanti argomenti vuole ogni simbolo. Le variabili hanno arità 0. Un simbolo $c in cal(F)$ con $"ar"(c) = 0$ è una *costante*.
]

Per convenzione $f, g, h$ sono funzioni, $a, b, c$ costanti, $p, q, r$ predicati, $X, Y, Z$ variabili.

#definition(name: [Termine])[
  I termini si costruiscono ricorsivamente:
  + una variabile è un termine;
  + se $t_1, ..., t_n$ sono termini e $f in cal(F)$ ha arità $n$, allora $f(t_1, ..., t_n)$ è un termine.

  Con $n = 0$ il secondo punto dice che anche le *costanti* sono termini.
]

Un termine è quindi il *nome di un oggetto*: da solo non è né vero né falso.

#example(name: [Costruire termini passo per passo])[
  Con $"ar"(a) = "ar"(b) = 0$ e $"ar"(f) = 2$:
  + $a$, $b$ e $X$ sono termini;
  + quindi $f(a, b)$ è un termine;
  + quindi anche $f(X, f(a, b))$ è un termine.

  Non sono termini $a b$ (manca un simbolo di funzione) e $f(a)$ (arità sbagliata).
]

#definition(name: [Sottotermine])[
  $s$ è un *sottotermine* di $t$ se è una sottostringa di $t$ ed è a sua volta un termine. È *proprio* se è diverso da $t$.
]

Ogni termine si può disegnare come un *albero finito*: i sottotermini corrispondono ai sottoalberi.

#example(name: [Albero di un termine])[
  Il termine $f(f(a, b), g(X, b))$ ha come sottotermini $a$, $b$, $X$, $f(a,b)$, $g(X,b)$ e se stesso.
  #figura(grafo(8, 3.3, (
    r: (4, 0.3, $f$, .25, .25), f: (2, 1.6, $f$, .25, .25), g: (6, 1.6, $g$, .25, .25),
    a: (1, 2.9, $a$, .25, .25), b: (3, 2.9, $b$, .25, .25), x: (5, 2.9, $X$, .25, .25), c: (7, 2.9, $b$, .25, .25),
  ), (
    (a: "r", b: "f"), (a: "r", b: "g"), (a: "f", b: "a"), (a: "f", b: "b"), (a: "g", b: "x"), (a: "g", b: "c"),
  )), [Albero del termine $f(f(a, b), g(X, b))$.])
]

Altre notazioni: $s equiv t$ significa che i due termini sono *sintatticamente uguali*, cioè scritti allo stesso modo; $"vars"(t)$ è l'insieme delle variabili che occorrono in $t$.

#definition(name: [Termine ground])[
  Un termine $t$ è *ground* se non contiene variabili, cioè $"vars"(t) = emptyset$. L'insieme di tutti i termini ground costruibili con $cal(F)$ si indica con $T(cal(F))$.
]

== Atomi, letterali, variabili libere

#definition(name: [Atomo e letterale])[
  Se $p in Pi$ ha arità $n$ e $t_1, ..., t_n$ sono termini, $p(t_1, ..., t_n)$ è una *formula atomica* (o *atomo*). È *ground* se tutti i $t_i$ lo sono. Un *letterale* è un atomo (letterale positivo) o la sua negazione (letterale negativo).
]

#warning[
  Termini e atomi si scrivono in modo simile ma sono cose diverse: `padre(bruno)` come termine è un *oggetto* ("il padre di Bruno"), `padre(antonio, bruno)` come atomo è un'*affermazione* che può essere vera o falsa.
]

#definition(name: [Variabile libera e legata])[
  Una variabile $X$ occorre *libera* in $phi$ se:
  - $phi$ è un atomo e $X$ compare nei suoi argomenti;
  - $phi$ è $not psi$ e $X$ è libera in $psi$;
  - $phi$ è $psi or eta$ e $X$ è libera in $psi$ oppure in $eta$;
  - $phi$ è $exists Y psi$, $X$ è libera in $psi$ e $X eq.not Y$.

  Se $X$ è presente ma non libera, è *legata*. Con $"vars"(phi)$ si indicano le variabili libere di $phi$. Se $"vars"(phi) = emptyset$, $phi$ è un *enunciato*.
]

#appunto[
  - "$X$ è maggiorenne?" #h(0.4em) $->$ $X$ è *libera*: la risposta dipende da chi è $X$.
  - "Esiste un $X$ tale che $X$ è maggiorenne" #h(0.4em) $->$ $X$ *non è libera*.
]

== Interpretazioni

Finora i simboli sono solo scrittura. Un'interpretazione assegna loro un significato.

#definition(name: [Interpretazione])[
  Un'*interpretazione* (o struttura) $cal(A) = ⟨ A, (dot)^cal(A) ⟩$ per $Sigma$ consiste di un insieme non vuoto $A$, il *dominio*, e di una funzione $(dot)^cal(A)$ che associa:
  - a ogni costante $c$ un elemento $(c)^cal(A) in A$;
  - a ogni funzione $f$ di arità $n > 0$ una funzione $(f)^cal(A) : A^n -> A$;
  - a ogni predicato $p$ di arità $n$ una relazione $(p)^cal(A) subset.eq A^n$.
]

#example(name: [Dare significato ai simboli])[
  Alfabeto con costante $z$, funzione $s$ e predicato binario $d$. Una possibile interpretazione $cal(A)_1$:
  - il dominio sono i numeri naturali;
  - $z$ denota $0$;
  - $s$ denota la funzione successore;
  - $d$ denota la relazione ${⟨ 0,0 ⟩, ⟨ 1,2 ⟩, ⟨ 2,4 ⟩, ...}$, cioè "il secondo è il doppio del primo".

  In $cal(A)_1$ il termine $s(s(z))$ vale 2 e l'atomo $d(s(z), s(s(z)))$ è vero, perché 2 è il doppio di 1.
]

Se un termine contiene variabili, per valutarlo bisogna prima dire quanto valgono.

#definition(name: [Assegnamento e valutazione])[
  Sia $B supset.eq "vars"(t)$. Un *assegnamento* è una funzione $sigma : B -> A$ che dà a ogni variabile un elemento del dominio. La valutazione di $t$ è:
  $ (t sigma)^cal(A) = cases(
    sigma(X) & "se" t equiv X,
    (c)^cal(A) & "se" t equiv c "è una costante",
    (f)^cal(A)((t_1 sigma)^cal(A), ..., (t_n sigma)^cal(A)) & "se" t equiv f(t_1, ..., t_n)
  ) $
]

#appunto[$"vars"(t)$ è l'insieme delle variabili che occorrono in $t$.]

In $cal(A)_1$, con $sigma(X) = 3$, il termine $s(s(X))$ vale 5.

#note[
  $cal(A) ⊨ phi$ si legge "$cal(A)$ *soddisfa* $phi$" (o "è *modello* di $phi$"); $cal(A) ⊭ phi$ si legge "non soddisfa". Un insieme di enunciati si chiama *teoria*.
]

== Universo, base e modelli di Herbrand

Le interpretazioni possibili sono infinite e molto diverse tra loro. Herbrand propone di sceglierne una famiglia particolare, in cui *ogni termine denota se stesso*. È quella usata in Prolog e in ASP.

#definition(name: [Universo di Herbrand])[
  L'insieme $T(cal(F))$ di tutti i *termini ground* dell'alfabeto $Sigma = (cal(F), Pi, cal(V))$.
]

#definition(name: [Pre-interpretazione di Herbrand])[
  $cal(H) = ⟨ T(cal(F)), (dot)^cal(H) ⟩$ ha come dominio l'universo di Herbrand e interpreta ogni termine ground come se stesso:
  $ c^cal(H) = c, quad quad (f(t_1, ..., t_n))^cal(H) = f(t_1^cal(H), ..., t_n^cal(H)). $
]

Si chiama "pre" perché non dice ancora quali predicati sono veri.

#example(name: [Uguaglianza sintattica e uguaglianza tra numeri])[
  Interpretiamo il predicato $=$ come uguaglianza *sintattica* tra termini ground: si confronta la scrittura.
  - Sui numeri naturali $NN ⊨ 0 + s(0) = s(0) + 0$, perché entrambi valgono 1.
  - In Herbrand $cal(H) ⊭ 0 + s(0) = s(0) + 0$, perché i due termini sono scritti diversamente.
]

#definition(name: [Base di Herbrand])[
  L'insieme di tutti gli *atomi ground* del linguaggio:
  $ cal(B)_(Pi, cal(F)) = {p(t_1, ..., t_n) : p in Pi, thin t_1, ..., t_n in T(cal(F))}. $
  Se $Pi$ e $cal(F)$ si ricavano da un programma $P$, si scrive #BP.
]

#appunto[La base di Herbrand è "l'insieme di tutto quello che posso scrivere".]

#definition(name: [Interpretazione e modello di Herbrand])[
  Un'*interpretazione di Herbrand* aggiunge alla pre-interpretazione il valore di verità di ogni atomo ground. Basta quindi elencare gli atomi veri: è un sottoinsieme $I subset.eq #BP$.

  $I$ è un *modello di Herbrand* di una teoria $T$ se $I ⊨ T$.
]

#table(
  columns: (1fr, 1.5fr, 1.5fr),
  [Concetto], [Contiene], [Domanda a cui risponde],
  [Universo], [termini ground], [Di quali *oggetti* posso parlare?],
  [Base], [tutti gli atomi ground], [Quali *affermazioni* posso scrivere?],
  [Interpretazione], [alcuni atomi ground], [Quali affermazioni considero *vere*?],
  [Modello], [come sopra, rispettando $P$], [Le affermazioni vere rispettano le *regole*?],
)

#example(name: [Dall'universo al modello minimo])[
  Sia $P$ l'insieme: #h(0.3em) $p(a)$, #h(0.5em) $r(b)$, #h(0.5em) $forall X (q(X) <- p(X))$.

  *1. Simboli.* $Pi_P = {p, q, r}$ e $cal(F)_P = {a, b}$.

  *2. Universo.* $T(cal(F)_P) = {a, b}$.

  *3. Base.* Ogni predicato su ogni termine: $#BP = {p(a), p(b), q(a), q(b), r(a), r(b)}$.

  *4. Interpretazioni.* Ogni sottoinsieme di #BP: sono $2^6 = 64$. Vediamone alcune.
  - $I = {p(a), r(b), q(b)}$ *non è* un modello: $p(a)$ è vero, ma manca $q(a)$.
  - $I_2 = #BP$ è un modello: tutto è vero.
  - $I_3 = {p(a), r(b), q(a), q(b)}$ è un modello, ma $q(b)$ non serve.
  - $I_4 = {p(a), r(b), q(a)}$ è un modello e non si può togliere nulla: è il *modello minimo*.
]

#appunto[
  - Un'interpretazione di Herbrand è un *sottoinsieme* di #BP.
  - Il modello minimo "ci permette di evitare ridondanza".
]

=== Quando manca una costante

#example(name: [Universo con costante aggiunta])[
  Nella teoria ${exists X (q(X) -> q(h(X))), thin forall X forall Y (p(g(X,Y)) or r(Y, h(Y)))}$ non compaiono costanti, quindi l'universo sarebbe vuoto. Si inserisce una costante $c$ "d'ufficio":
  $ T(cal(F)_T) = {c, h(c), g(c,c), h(h(c)), h(g(c,c)), g(h(c),c), ...}. $
  Basta un simbolo di funzione di arità positiva per ottenere un universo *infinito*.
]

#appunto[In questo esempio "ci serve una costante".]

=== Quando i modelli di Herbrand non bastano

#example(name: [Teoria senza modelli di Herbrand])[
  Sia $T = {p(a), thin exists X not p(X)}$. Allora $cal(F) = {a}$ e $cal(B)_T = {p(a)}$, con due sole interpretazioni:
  - $I_1 = emptyset$ non soddisfa $p(a)$;
  - $I_2 = {p(a)}$ non soddisfa $exists X not p(X)$, perché l'unico oggetto è $a$.

  $T$ non ha modelli di Herbrand. Ha però *altri* modelli: basta ampliare l'alfabeto o cambiare dominio, per esempio dominio ${a, b}$ e $M = {p(a)}$. Qui $b$ è l'oggetto che non soddisfa $p$.
]

#appunto[I modelli di $T$ esistono, "ma non sono di Herbrand".]

== Sostituzioni

#definition(name: [Sostituzione])[
  Una *sostituzione* è una funzione $sigma : cal(V) -> T(cal(F), cal(V))$ che cambia solo un numero finito di variabili: il suo dominio $"dom"(sigma) = {X : sigma(X) equiv.not X}$ è finito. Si scrive $[X_1\/t_1, ..., X_n\/t_n]$; ogni coppia $X\/t$ è un *binding*.
]

Casi particolari di $sigma = [X_1\/t_1, ..., X_n\/t_n]$:

#table(
  columns: (auto, 1.4fr, 1fr),
  [Nome], [Condizione], [Esempio],
  [Di variabili], [i $t_i$ sono tutte variabili], [$[X\/Z, Y\/Z]$],
  [Rinomina], [i $t_i$ sono variabili *distinte*], [$[X\/Z, Y\/W]$],
  [Variante], [rinomina con ${X_i} = {t_i}$], [$[X\/Y, Y\/X]$],
  [Ground], [i $t_i$ sono tutti ground], [$[X\/a, Y\/b]$],
)

#definition(name: [Applicazione])[
  $ t sigma = cases(sigma(X) & "se" t equiv X, f(t_1 sigma, ..., t_n sigma) & "se" t equiv f(t_1, ..., t_n)) $
  Tutte le variabili si sostituiscono *contemporaneamente*, una volta sola.
]

#example(name: [Applicare una sostituzione])[
  Sia $sigma = [X\/f(X, Y), Y\/g(X)]$.
  - $X sigma = f(X, Y)$
  - $h(f(X, Y), g(Y)) sigma = h(f(f(X, Y), g(X)), g(g(X)))$

  La $X$ introdotta dalla sostituzione non viene sostituita di nuovo.
]

#definition(name: [Composizione])[
  Siano $theta = [X_1\/r_1, ..., X_m\/r_m, Y_1\/s_1, ..., Y_n\/s_n]$ e $eta = [Z_1\/t_1, ..., Z_p\/t_p, Y_1\/v_1, ..., Y_n\/v_n]$, con $X_i eq.not Z_j$. Allora $theta eta$ si ottiene da
  $ [X_1\/r_1 eta, ..., X_m\/r_m eta, thin Y_1\/s_1 eta, ..., Y_n\/s_n eta, thin Z_1\/t_1, ..., Z_p\/t_p] $
  eliminando i binding del tipo $V\/V$.
]

In pratica: si applica $eta$ ai termini di $theta$, poi si aggiungono i binding di $eta$ sulle variabili che $theta$ non toccava.

#integrazione(titolo: [esempio di composizione])[
  Con $theta = [X\/f(Y), W\/Z]$ ed $eta = [Y\/a, Z\/W]$:
  + si applica $eta$ ai termini di $theta$: $X\/f(a)$ e $W\/W$;
  + si aggiungono $Y\/a$ e $Z\/W$;
  + si elimina $W\/W$.

  Risultato: $theta eta = [X\/f(a), Y\/a, Z\/W]$.
]

== Tradurre frasi in formule

Alfabeto: $n(X)$ "$X$ è un numero", $p(X)$ "$X$ è interessante", $r(X, Y)$ "$X$ è più piccolo di $Y$", $z$ lo zero.

#example(name: [Una frase non banale])[
  "Non c'è nessun numero tale che nessun numero sia più piccolo di lui."

  + Parte esterna, "non c'è nessun numero $X$ tale che...": $not exists X (n(X) and ...)$
  + Parte interna, "nessun numero $Y$ è più piccolo di $X$": $not exists Y (n(Y) and r(Y, X))$

  Insieme: $ not exists X (n(X) and not exists Y (n(Y) and r(Y, X))). $
  Equivale a dire che ogni numero ne ha uno più piccolo: $forall X (n(X) -> exists Y (n(Y) and r(Y, X)))$.
]

#appunto["Questo passaggio non è banale": la frase si spezza in $not exists X : n(X)$ e $not exists Y : n(Y), r(X, Y)$.]

#warning[
  Nella nota a mano gli argomenti sono scritti come $r(X, Y)$. Poiché $r(X, Y)$ significa "$X$ è più piccolo di $Y$", per dire "$Y$ è più piccolo di $X$" serve l'ordine inverso: $r(Y, X)$.
]

#definition(name: [Forma normale congiuntiva prenessa])[
  Una formula è in questa forma se è $Q_1 X_1 ... Q_n X_n phi$, dove ogni $Q_i$ è $forall$ o $exists$ e $phi$ è una *congiunzione di disgiunzioni di letterali*.
]

Per esempio $forall X exists Y ((p(X) or not q(Y)) and r(X, Y))$: prima tutti i quantificatori, poi gli "e" di tanti "o".
