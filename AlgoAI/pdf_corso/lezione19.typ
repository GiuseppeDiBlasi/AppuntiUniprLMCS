#import "../../Template typst/template.typ": (
  c-border, definition, exam, example, formula, note, separator, theorem, warning,
)
#import "@preview/fletcher:0.5.8" as fletcher: diagram, edge, node

= Lezione 19 del 27 novembre 2026

In questa lezione affrontiamo la *casualità*, ovvero contesti in cui utilizziamo i numeri casuali e come
affrontare problemi legati ad essi.
I numeri casuali permettono di creare simulazioni di natura probabilistica di fenomeni fisici, per esempio la modellazione
del traffico stradale, simulazioni aerodinamiche, problemi finanziari.

== Generatori di numeri casuali

Prima di poter realizzare un generatore di numeri casuali, dobbiamo stabilire cosa sia un numero casuale.

Le proprietà statistiche che una sequenza di numeri casuale deve possedere sono *uniformità* e *indipendenza*.

- *Uniformità*: Se si eseguono $N$ osservazioni di un numero casuale, il numero atteso in ogni sottointervallo è pari a $N/n$.
- *Indipendenza*: La probabilità di ottenere un valore in un particolare intervallo è indipendente dai valori precedentemente ottenuti.

Un metodo per la generazione di numeri casuali è il metodo *middle-square*, suggerito da John von Neumann:

#definition(name: "Metodo middle-square")[
  È un metodo di generazione di numeri pseudo-casuali distribuiti in modo uniforme.

  Ogni possibile numero in un determinato intervallo è ugualmente probabile. Ad oggi questo metodo
  ha solamente una rilevanza storica.

]

Come *tutti* i generatori di numeri casuali, il metodo middle-square richiede un valore iniziale, chiamato *seme* dal quale vengono generati i valori successivi.
Ogni nuovo numero nella successione è determinato univocamente dal suo predecessore. La successione generata quindi non potrà essere casuale ma avrà solo il carattere di *apparente casualità*.

Un limite di questo algoritmo è che ogni successione di numeri generati inizierà a ripetersi prima o poi. Il numero di numeri della sequenza prima che intervenga una ripetizione si chiama *periodo della sequenza*. Più è lungo il periodo, e più abbiamo un buon generatore di numeri casuali.

Il metodo middle-square può degenerare in sequenze con periodi molto brevi.

#figure(
  image("img/lezione19/quadrato_centrale.svg"),
  caption: [Esempio di middle-square. Notare l'andamento dei valori generati in base al seme di partenza.],
)

#example(name: "Dado simulato")[
  Possiamo provare a utilizzare il metodo middle-square per simulare il lancio di un dado andando a definire il risultato ottenuto come:

  $ d = 1 + [frac(5 m s, 10^4)] $

  - $m s$, numero generato tramite metodo middle-square

  Simulando 10 lanci consecutivi a partire dal seme 8022 otteniamo risultati che sembrano abbastanza realistici:

  $ 5 3 3 4 3 3 4 2 3 1 $

  Ci basta aumentare il numero di lanci per ottenere risultati insoddisfacenti.
]

== Generatori lineari congruenziali

Nel 1948 venne proposto un generatore di numeri casuali distribuiti uniformemente detto *generatore lineare congruenziale o LCG*, tutt'oggi ancora utilizzato.

#definition(name: "Generatore lineare congruenziale")[
  Anche questo generatore ha bisogno di un numero di partenza per inizializzare la sequenza, sfrutta la seguente regola per generare la sequenza:

  $ x_(n + 1) = (alpha x_n + c) mod m; quad n >= 0 $

  - $a, c, m$: sono numeri interi costanti
  - $x_(n + 1)$, assume valori interi tra $0, 1, 2, dots, m - 1$
]

È fondamentale scegliere i parametri giusti per questo tipo di generatori.
Siccome dobbiamo scegliere i parametri giusti, ci chiediamo come possiamo valutare la qualità di un generatore di numeri casuali.

== Bontà di un generatore

Scegliere i parametri giusti è fondamentale per la qualità di un generatore di numeri casuali, ma cosa vuol dire parametri migliori o giusti?

Vogliamo che il *periodo* sia il più grande possibile, quindi $m$ dovrà essere molto grande.
Per un dato valore di $m$, i valori di $a$ e $c$ dovranno essere tali che la successione abbia periodo massimo.

Una scelta popolare è:

$ m = 2^32 - 1, a = 75, c = 0 $

Questo ci garantisce un periodo di $2^31 - 2 = 2.147.483.646$.
Il fatto che $m = 2^31 - 1$ sia un numero primo è fondamnetale al fine di ottenere il massimo periodo.

Si dice che la sequenza ottenuta ha periodo pieno se il suo periodo è proprio $m$, e ciò si verifica quando sono verificate le seguenti condizioni:

- Se $m$ e $c$ sono primi tra loro
- Se $m$ è divisibile per un numero primo $b$, per il quale deve essere divisibile anche $a - 1$
- Se $m$ è divisibile per 4, allora anche $a - 1$ deve essere divisibile per 4

=== Test di casualità

Una richiesta importante nella valutazione della bontà di un generatore uniforme di numeri è l'assenza di correlazione tra i numeri generati dall'algoritmo.
In poche parole non vogliamo che emerga una relazione tra $x_n$ e $x_(n + 1)$ per $n > 0$

Questa proprietà può essere verificata graficamente realizzando un grafico bidimensionale dei punti $(x_n, x_(n + j))$ con $j > 0$.
In questo grafico non devono comparire linee, forme o altre strutture regolari.

#figure(image("img/lezione19/test_casualita.svg"), caption: [Esempio di test di casualità.])

#note[
  Per stabilire se una sequenza generata sia casuale potremmo anche studiare la probabilità con cui ogni elemento compare all'interno della sequenza.

  Per esempio se consideriamo di generare una sequenza casuale formata dai numeri ${0, 1, 2}$, ci aspettiamo che ogni numero occorra all'interno della sequenza con la stessa probabilità.
  Questo però significa che se dovessimo generare la sequenza: $012012012012dots$

  Andando a studiare la frequenza di ogni singolo numero otterremmo un risultato apparentemente casuale ma la sequenza creata non è casuale.
  Dobbiamo tenere in considerazione anche l'ordine in cui questi numeri compaiono all'interno della sequenza.
]

== Generatore Mersenne Twister

Il generatore Mersenne Twister è un generatore più recente, veloce e di alta qualità; permette di generare punti equidistribuiti in spazi
fino a 623 dimensioni.
Ha un periodo molto lungo, $2^19937 - 1$.
Utilizza i numeri primi di Mersenne, da cui il nome, e alcune costanti dell'algoritmo sono anch'esse numeri primi di Mersenne.

Ha passato molti test statistici di casualità.

#pagebreak()

== Eventi multifattoriali

Se prendiamo in considerazione il lancio simultaneo di un numero $n$ di dadi, e inidchiamo con $X$ la variabile aleatoria che indica il punteggio ottenuto.

Se $n = 2$ non è difficile calcolare la probabilità, infatti la variabile $X$ assume valori tra $2, dots, 12$ è sufficiente considerare il rapporto tra i casi favorevoli ed il numero di possibili combinazioni del punteggio dei due dadi.

$
  mat(
    (1,1), (1,2), (1,3), dots, (1,6);
    (2,1), (2,2), (2,3), dots, (2,6);
    dots.v, dots.v, dots.v, , dots.v;
    (6,1), (6,2), (6,3), dots, (6,6);
    delim: #none
  )
$

Per numeri di $n$ molto grandi il calcolo diventa più complesso, da un punto di vista della probabilità il lancio di $n$ dadi è equivalente al lancio di un singolo dado lanciato $n$ volte.

Nel caso di due dadi, il punteggio più probabile è 7, quello meno probabili sono 2 e 12.
All'aumentare del numero dei dadi le frequenze tendono ad essere distribuite secondo una campana gaussiana.

#figure(
  image("img/lezione19/dadi_istogrammi.svg", width: 70%),
  caption: [A sinistra, frequenze dei punteggi con 2 dadi. \ A destra frequenze con un maggior numero di dadi.],
)

#pagebreak()

== Metodo Monte Carlo: stima di $pi$

Supponendo di lanciare un numero $N$ di freccette ad un bersaglio formato da un quadrato di lato $L$ contenente una circonferenza.
Assumiamo che le freccette vengano lanciate casualmente all'interno del quadrato e che quindi colpiscano il quadrato e che quindi
colpiscano il quadrato in ogni posizione con uguale probabilità.

#figure(image("img/lezione19/monte_carlo_pi.svg", width: 40%), caption: [L = 2 con 1000 lanci.])


Dopo molti lanci la frazione di freccette che ha colpito la circonferenza sarà uguale al rapporto tra l'area della circonferenza e quella del quadrato.
Quindi:

$ frac(pi L^2, 4 L^2) = 1/4 pi approx N_c / N $

- $N$, numero totale di freccette lanciate
- $N_c$, numero di freccette cadute all'interno della circonferenza

Potremmo usare il valore $4 N_c / N$ come approssimazione di $p$.

Aumentando $N$, la stima di $pi$ migliora ma la convergenza non è veloce e nemmeno uniforme. La presenza di fluttuazioni è una caratteristica dei metodi Monte Carlo.

#figure(image("img/lezione19/stima_pi.svg", width: 60%), caption: [Variazione della stima al variare del valore $N$.])
