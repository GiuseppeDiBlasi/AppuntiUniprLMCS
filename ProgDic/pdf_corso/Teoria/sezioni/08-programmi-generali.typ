#import "../stile.typ": *

= Programmi generali: la negazione

#fonte[capitolo 9, pp. 113--119.]

I programmi definiti trattano solo conoscenza *positiva*. Sono Turing completi, ma in molte situazioni è scomodo non poter dire "non".

== Perché serve la negazione

#example(name: [Studenti non sposati])[
  ```prolog
  studente(mark).   studente(bill).
  sposato(joe).     sposato(mark).     sposato(bob).

  studente_single(X) :- studente(X), not sposato(X).
  ```
  Risposta: solo `bill`. Allo stesso modo, due liste sono disgiunte se *non* si intersecano:
  ```prolog
  interseca(X,Y) :- member(Z,X), member(Z,Y).
  disgiunte(X,Y) :- not interseca(X,Y).
  ```
]

#integrazione(titolo: [come si scrive oggi])[
  Nelle dispense la negazione in Prolog è `not`. In SWI-Prolog la forma standard è `\+`: si scrive quindi `studente_single(X) :- studente(X), \+ sposato(X).`
]

#definition(name: [Programma e goal generale])[
  Un *programma generale* ammette letterali negativi nel *corpo* delle clausole. Un *goal generale* è un goal in cui sono ammessi letterali negativi.
]

== Che cosa si perde

La clausola $p(a) <- not q(a)$ equivale a $p(a) or q(a)$: ha *due* letterali positivi, quindi non è una clausola di Horn.

#appunto["Il not ci crea simmetrie": dal punto di vista logico $p(a)$ e $q(a)$ hanno lo stesso ruolo.]

Per questo molte proprietà dei programmi definiti non valgono più:

- *L'intersezione di modelli può non essere un modello.* ${p(a)}$ e ${q(a)}$ sono modelli, ma la loro intersezione $emptyset$ non lo è.
- *Può non esistere un modello minimo*, ma solo più modelli minimali.
- *#TP non è più monotono.* Con `p(a) :- not q(a)` si ha $T_P (emptyset) = {p(a)}$ ma $T_P ({q(a)}) = emptyset$: sapendo di più, si deriva di meno.
- *La SLD-risoluzione non è adeguata.*

#example(name: [Un caso fuori portata per la SLD])[
  ```prolog
  p(a) :- p(b).
  p(a) :- not p(b).
  p(b) :- p(a).
  ```
  Dalle prime due: che $p(b)$ sia vero o falso, $p(a)$ è vero. Dalla terza, allora, è vero anche $p(b)$. Quindi `?- p(a), p(b).` *è conseguenza logica* del programma, ma per dimostrarlo serve una procedura più potente della SLD.
]

#appunto[Tra $p(a)$ e $p(b)$ c'è un "loop di dipendenze": ciascuno è definito tramite l'altro.]

== Quando rispondere "sì" a un goal negato?

La domanda è: *quando si deve dare risposta positiva a $<- not A$?* Ci sono tre proposte.

=== Closed World Assumption (CWA)

#definition(name: [CWA])[
  Si risponde `yes` a $<- not A$ quando *non esiste alcuna SLD-derivazione di successo* per $<- A$, cioè quando $A in.not T_P #su omega$.
]

In parole: *ciò che non è dimostrabile è falso*. È l'ipotesi di un orario ferroviario: se un treno non c'è, non esiste. Il problema è che in generale non c'è un algoritmo che lo stabilisca sempre: la ricerca di una dimostrazione potrebbe non finire mai.

=== Negation as Failure (NaF)

#appunto["Ci concentriamo su questo": è la regola usata da Prolog.]

#definition(name: [Negazione per fallimento finito])[
  Si risponde `yes` a $<- not A$ quando l'SLD-albero per $<- A$ è un *albero di fallimento finito*.
]

Cercando di dimostrare $A$ possono accadere tre cose:

#table(
  columns: (1.6fr, auto, 1.6fr),
  [SLD-albero per $<- A$], [Risposta a $not A$], [Motivo],
  [contiene un successo], [`no`], [$A$ è dimostrato],
  [fallimento finito], [`yes`], [ho provato tutto: $A$ non è dimostrabile],
  [infinito, senza successi], [nessuna], [dovrei visitare tutto l'albero],
)

#example(name: [CWA e NaF d'accordo])[
  ```prolog
  p(a).   p(b).   q(a).
  r(X) :- p(X), q(X).
  ```
  Goal `?- not r(b).`
  - *CWA*: $M_P = {p(a), p(b), q(a), r(a)}$ non contiene $r(b)$, quindi `yes`.
  - *NaF*: avvia una computazione *ausiliaria* per `r(b)`. Diventa `p(b), q(b)`, poi `q(b)`, che fallisce. L'albero è finito e senza successi, quindi `yes`.
]

#example(name: [CWA e NaF in disaccordo])[
  ```prolog
  q(X) :- q(s(X)).
  p(X) :- q(0).
  ```
  Goal `?- not p(0).`
  - *CWA*: $M_P = emptyset$, quindi `yes`.
  - *NaF*: la computazione ausiliaria è `p(0)`, `q(0)`, `q(s(0))`, `q(s(s(0)))`, ... *infinita*. NaF non risponde.
]

=== SLDNF: la SLD con la negazione

La procedura che realizza la NaF si chiama *SLDNF*. Se il letterale selezionato è:
- *positivo*: si fa un normale passo di SLD;
- *negativo*, $not A$ con $A$ *ground*: si avvia una computazione ausiliaria per $<- A$. Se ha successo, il ramo fallisce; se fallisce finitamente, si toglie $not A$ dal goal e si continua.

#example(name: [La simmetria si rompe])[
  Il programma `p(a) :- not q(a).` è logicamente equivalente a $p(a) or q(a)$.

  #table(
    columns: (auto, 1fr, auto),
    [Goal], [Computazione], [Risposta],
    [$p(a)$], [diventa $not q(a)$; $q(a)$ fallisce], [`yes`],
    [$not p(a)$], [$p(a)$ ha successo], [`no`],
    [$q(a)$], [nessuna clausola], [`no`],
    [$not q(a)$], [$q(a)$ fallisce], [`yes`],
  )
  Quindi $italic("Oss")(P) = {p(a)}$ o, contando anche i negativi, ${p(a), not q(a)}$. È *un particolare modello minimale*, non il modello minimo, che non esiste.
]

=== Attenzione alle variabili

#example(name: [L'ordine cambia la risposta])[
  ```prolog
  uguale(X,X).                              % (1)
  p :- not uguale(X,1), uguale(X,2).        % (2)
  p :- uguale(X,2), not uguale(X,1).        % (3)
  q :- not p.                               % (4)
  ```
  $P_1 = {(1), (2), (4)}$ e $P_2 = {(1), (3), (4)}$ sono *logicamente equivalenti*: cambia solo l'ordine nel corpo. Goal `?- p.`
  - In $P_1$ si valuta `not uguale(X,1)` con $X$ *libera*. `uguale(X,1)` ha successo con $X = 1$, quindi la negazione fallisce: risposta `no`, *sbagliata*.
  - In $P_2$ prima $X$ diventa 2, poi si valuta `not uguale(2,1)`, che riesce: risposta `yes`, corretta.
]

#note[
  *Condizione sufficiente* per la correttezza e la completezza: il letterale negato deve essere *ground*, e nell'albero ausiliario non devono comparire altre negazioni.

  In pratica: scrivi i letterali negati *dopo* quelli che danno un valore alle loro variabili.
]

=== Regola di Herbrand e completamento

#definition(name: [Regola di Herbrand])[
  Si inferisce $not A$ quando $A$ è *falso in tutti i modelli di Herbrand del completamento* $"Comp"(P)$.
]

L'idea del completamento: le regole dicono *quando* un atomo è vero; il completamento aggiunge che è vero *solo* in quei casi. Il "se" diventa "*se e solo se*".

#example(name: [Costruire il completamento])[
  ```prolog
  r(a,c).   p(a).   p(b).
  q(X) :- p(X), r(X,Y).
  q(X) :- s(X).
  ```
  *1. Forma normalizzata* $"norm"(P)$: nelle teste solo variabili.
  ```prolog
  r(X1,X2) :- X1=a, X2=c.
  p(X1)    :- X1=a.
  p(X1)    :- X1=b.
  q(X1)    :- p(X1), r(X1,Y1).
  q(X1)    :- s(X1).
  ```
  *2. Si uniscono le clausole con la stessa testa*, usando $<->$:
  $ r(X_1, X_2) &<-> (X_1 = a and X_2 = c) \
    p(X_1) &<-> (X_1 = a) or (X_1 = b) \
    q(X_1) &<-> exists Y_1 (p(X_1) and r(X_1, Y_1)) or s(X_1) \
    s(X_1) &<-> "false" $
  $s$ non ha clausole, quindi è sempre falso. A queste formule si aggiungono gli assiomi dell'uguaglianza.
]

== Confronto tra le tre regole

#theorem(name: [CWA, Herbrand e NaF])[
  Sia $P$ un programma definito e $A in #BP$. Allora $not A$ è inferibile tramite:
  + *CWA* se e solo se $A in #BP without T_P #su omega$;
  + *regola di Herbrand* se e solo se $A in #BP without "gfp"(T_P)$, dove gfp è il massimo punto fisso;
  + *NaF* se e solo se $A in #BP without T_P #giu omega$.
]

Poiché $T_P #su omega subset.eq "gfp"(T_P) subset.eq T_P #giu omega$, la NaF permette di concludere *meno* negazioni della regola di Herbrand, e questa meno della CWA. In cambio la NaF è quella che si può realizzare in pratica.
