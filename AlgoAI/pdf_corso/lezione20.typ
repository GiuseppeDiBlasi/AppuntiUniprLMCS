#import "../../Template typst/template.typ": (
  c-border, definition, exam, example, formula, note, separator, theorem, warning,
)
#import "@preview/fletcher:0.5.8" as fletcher: diagram, edge, node

= Lezione 20 del 30 novembre 2026

In questa lezione vedremo *algoritmi di ricerca locale* e *metaeuristiche*.

Gli algoritmi di ricerca locale vengono utilizzati in problemi di ottimizzazione, un loro limite e che tengono traccia
solo dello stato corrente e si spostano su stati adiacenti. Non tengono traccia dei cammini e non abbiamo nessuna garanzia di
raggiungere l'ottimo globale ma abbiamo prestazioni efficienti.
Ad ogni stato è associato una funzione obiettivo.

#figure(image("img/lezione20/paesaggio.svg", width: 70%), caption: [Panorama dello spazio degli stati.])

Guardando allo schema dello spazio degli stati abbiamo che uno stato ha una sua posizione sulla superficie e una altezza che corrisponde al valore della funzione obiettivo.
Un algoritmo di ottimizzazione provoca un movimento lungo questa superficie.
L'obiettivo dell'algoritmo è trovare l'avvallamento più basso o il picco più alto, dipende se vogliamo minimizzare o massimizzare il valore della funzione obiettivo.

== Ricerca Hill climbing

La ricerca *Hill climbing* è un algoritmo di ricerca locale, lo avevamo già introdotto nella lezione sugli algoritmi di ricerca.

Definendo formalmente l'algoritmo:

#definition(name: "Algoritmo Hill climbing")[
  Dato lo stato attuale $i$ e la funzione obiettivo $f$:

  - Si considera l'insieme $N(i)$ degli stati 'vicini' di $i$, occorre definire un criterio per scegliere il successivo stato:
    - Il migliore, cioè quello che migliora di più la funzione $f$: *Hill climbing a salita rapida*
    - Uno a caso tra quelli che migliorano $f$: *Hill climbing stocastico*
    - Il primo: *Hill climbing con prima scelta*

  Si definiscono i criteri di arresto per evitare che l'algoritmo impieghi troppo tempo con spazi ad alta dimensione:

  - Numero massimo di iterazioni
  - Miglioramenti esigui, terminiamo quando nessuno degli stati vicini migliora la funzione $f$ secondo una soglia $epsilon$
  - Soluzione ottima locale, non abbiamo nessuna soluzione nel vicinato che migliora quella attuale
]

```C

function Hill-climbing(S, N, f)
// S spazio degli stati
// N : S → P(S) funzione di vicinato
// f : S → R funzione obiettivo
    s ← x in S    // s Stato iniziale.
    loop do
        vicino ← x in N(S)    // x scelto con criterio (i)
        if f(vicino) ≤ f(s) then
            return s    // interrompe la ricerca. s è massimo locale
        s = vicino

```

=== Limiti ricerca Hill climbing

Se l'obiettivo della ricerca Hill climbing è quella di massimizare $f$, cerchiamo picchi lungo lo spazio di ricerca, tuttavia potremmo ritrovarci bloccati da problemi come:

#grid(
  columns: (1fr, 1fr, 1fr),
  column-gutter: 1em,
  align: center + horizon,

  figure(
    image("img/lezione20/massimi_locali.svg", width: 100%),
    caption: [Massimi locali],
  ),
  figure(
    image("img/lezione20/pianori_spalle.svg", width: 100%),
    caption: [Pianori o spalle],
  ),
  figure(
    image("img/lezione20/crinali.svg", width: 100%),
    caption: [Crinali (o creste)],
  ),
)

=== Migliorie a Hill climbing

Possibili migliorie per mitigare questi limiti per l'algoritmo HIll climbing possono essere:

- Hill climbing *stocastico*: si sceglie a caso tra le mosse in salita, converge più lentamente ma a volte trova soluzioni migliori

- Hill climbing *con scelta casuale*: genera mosse a caso e risulta essere più efficace quando ci sono molti punti nel vicinato dello stato attuale. Ha una convergenza lenta ma può evitare massimi locali non ottimali

- Hill climbing a *riavvio casuale*: ripartire da un punto scelto a caso, se la probabilità di successo è $p$, saranno necessarie in media $1/p$ ripartenze per trovare la soluzione. Il suo funzionamento dipende molto dalla forma del panorama degli stati.


== Simulated annealing

Un algoritmo di ricerca come *Simulated annealing* sfrutta l'idea del processo di solidificaizone del metallo fuso.

Inizialmente la *temperatura* del metallo fuso è molto elevata, e a livello fisico le molecole hanno molta più libertà di movimento (*energia*), man mano che il metallo fuso si raffredda, la temperatura diminuisce e le molecole tendono ad avere sempre meno libertà di movimento.
L'algoritmo sfrutta la stessa idea, inizialmente il sistema transita da uno stato all'altro anche con salti piuttosto ampi fino a convergere in uno stato con la minima energia.

#definition(name: "Simulated annealing")[
  - Per simulated annealing il sistema viene portato alla temperatura di fusione. Si generano casualmente le configurazioni
  - Il sistema partendo da uno stato attuale $i$ può transitare a uno stato $j$ perturbando lo stato $i$
  - Calcolo della funzione obiettivo
  - La transizione avviene seguendo il *criterio di Metropolis* $P = e^(frac(E_i - E_j, K_b T))$
  - La temperatura viene abbassata lentamente in modo tale che il solido raggiunga l'equilibrio termico ad ogni temperatura
]

=== Generazione casuale

Assumiamo che lo stato $X in {-1, 1}^n$:

Dato $x(t)$, lo stato al tempo $t$, scegliamo casualmente $i in {1, 2, dots, n}$ e settiamo $x_i = x_i ("flip")$ ottenendo $x(t + 1)$

=== Criterio di Metropolis

Ad ogni passo $t + 1$ si sceglie il nuovo stato a caso:

- Se migliora lo stato corrente $x(t)$, allora viene espanso
- Altrimenti lo stato $t + 1$ viene scelto con una probabilità $e^(frac(E(x(t + 1)) - E(x(t)), T))$



La tempeartura $T$ decresce con il progredire di $t$, quindi diminuisce anche la probabilità di accettare peggioramenti, secondo un piano definito.

Accettare peggioramenti all'inizio permette di esplorare meglio lo spazio delle soluzioni.


#pagebreak()

=== Schema di raffreddamento

I parametri utilizzati per il raffreddamento sono:
- Temperatura iniziale
- Numero di passi a temperatura costante
- Funzione di decremento
- Criterio di arresto

Il concetto fondamentale che guida la scelta dei parametri è quello del quasi equilibrio.

#figure(
  image("img/lezione20/temperatura.svg", width: 70%),
  caption: [Andamento della temperatura al variare dei parametri.],
)

=== Criteri d'arresto

Possiamo avere vari criteri di arresto, simili a quelli dell'algoritmo Hill climbing:

- Raggiungimento del valore ottimo se è noto, vogliamo trovare i passi che mi portano al valore ottimo
- Numero massimo di iterazioni, o temperatura sotto un certo valore
- Miglioramento di energia al di sotto di un valore prefissato
- Combinazione di più criteri

== Tabù search

Un altro algoritmo è *Tabù search*, rispetto a simulated annealing, sceglie una soluzione vicina da esplorare basata sul privilegiare
soluzioni che sono in regioni non ancora esplorate andando a *proibire (tabù)* di ritornare, anche in modo parziale, sui propri passi nell'immediato.

L'obiettivo è raggiunto *memorizzando* le scelte fatte circa le componenti della soluzione corrente e proibendo di riusare tali scelte.

Data una soluzione, si ricerca quindi una nuova soluzione, anche peggiore,
nell’intorno di quella corrente evitando quelle che hanno portato a
quest’ultima anche se sono migliori.

Abbiamo diversi tipi di proibizioni:

- *Fissa*: si impediscono mosse recentemente fatte per un periodo fissato, poi vengono riammesse
- *Randomizzata*: si impediscono le mosse recentemente fatte per un periodo casuale, poi si riammettono
- *Reattiva*: si impediscono mosse fatte recentemente per un periodo dipendente dalla qualità delle mosse. Prendendo due mosse, se la prima mossa ha portato a un miglioramento maggiore della soluzione rispetto a alla seconda, il suo tempo di proibizione sarà inferiore della seconda.

=== Proibizione fissa

Definiamo $M = {mu_1, dots, mu_p}$ l'insieme delle possibili mosse:

- $S_t$ soluzione al tempo $t$ e $I(S_t)$ le soluzioni vicine a $S_t$  \ $I(S_t) = {S | S "è ottenibile da " S_t "applicando" 1 "mossa" mu_i in M}$
- $T$, parametro di proibizione fissa, è la quatità di tempo di proibizione di riuso di una mossa
- $I_p(S_t) subset I(S_t)$ è l'insieme delle soluzioni permesse, determinate a partire da $S_t$ applicando una mossa che non è stata usata durante le ultime $T$ iterazioni
- $"UU"[mu_i]$, ultima iterazione $t$ nella quale è stata usata la mossa $mu_i$; $mu_i^-1$ mossa inversa a $mu_i$
- Criterio della mossa permessa:
  - $I_p (S_t) = {S | S "è ottenibile da" S_t "applicando" 1 "mossa" mu_i in M "tale che" "UU"[mu_i^-1] < t - T}$
  - $S_(t + 1) = S in I_p(S_t)$ tale che $m(I, S) <= m(I, S') forall S_i in I_p(S_t)$

- Se $T = 0$ non ci sono proibizioni, equivale alla ricerca locale classica
- Maggiore è $T$, maggiore  è il numero di iterazioni prima di rivisitare una soluzione
- $T$ non può essere troppo grande, tutte le mosse diventerebbero proibite e la ricerca si bloccherebbe
- $T$ deve garantire almeno 2 mosse per iterazione

=== Proibizione randomizzata

Invece di determinare dei valori per $T$, si utilizza un approccio casuale:

- Ogni $n$ iterazioni, si sceglie casualmente un nuovo $T_f$, in questo modo un cattivo valore influenza un numero finito di iterazioni

- Per rendere l'approccio efficace, l'algoritmo viene eseguito più volte, partendo sempre dalla soluzione greedy. La soluzione finale è data dalla soluzione migliore che è stata trovata da tutte esecuzioni

- Con $T_f$ casuale con tante iterazioni  ed esecuzioni ripetute dà risultati paragonabili a quelli ottenuti con il $T_f$ ottimale

=== Proibizione reattiva

Invece di scegliere in modo casuale il valore per $T_f$, si cerca di scegliere un buon valore il più spesso possibile.

La qualità di $T_f$ è determinata in due modi:
- Tramite una fase di preprocessamento che analizza la proprietà del problema
- Misurando i miglioramenti delle soluzioni determinate con un certo $T_f$ durante l'esecuzione dell'algoritmo stesso

La fase di preprocessamento prevede d eseguire delle prove con valori
di Tf fissati e con diversi valori di iterazioni e di classificare i diversi $T_f$
in funzione della qualità della soluzione che hanno determinato.

Al termine del perprocessamento, la proibizione più piccola con voto
maggiore, insieme alle altre, vengono usate in ordine nell’algoritmo
vero e proprio con regole precise.

== Local beam search

A differenza di simulated annealing, nella *local beam search* si prendono in considerazione i k stati precedenti invece di solamente 1 stato.
In local beam search si scelgono i top $k$ successori, ogni $k$ dei successori può essere eseguito in parallelo; le ricerche sui successori che portano a buone soluzioni vengono scelte per creare nuove soluzioni tramite la loro unione.

Un problema di local beam search è che spesso tutti i $k$ successori finiscono sullo stesso ottimo locale.

Per risolvere questo problema si scelgono i $k$ successori randomicamente con una preferenza verso quelli migliori.

#note[
  È un processo simile a quello della *selezione naturale*, Abbiamo una scelta 'randomica' dei successori e scegliamo quelli che ci portano verso la soluzione migliore.

  Questo ci porta verso il concetto di *algoritmi genetici*:
  #align(center)[ local beam search + generazione di successori da coppie di stati ]
]

#figure(image("img/lezione20/algoritmo_genetico.svg", width: 70%), caption: [Esempio di algoritmo genetico.])

#pagebreak()

== Metaeuristiche

Una *metaeuristica* è una procedura di livello superiore, o euristica progettata per trovare, generare o selezionare un'euristica che può fornire una soluzione sufficientemente buona ad un problema di ottimizzazione, specialmente se lavoriamo con *informazioni incomplete*, imperfette o con *capacità di calcolo limitata*; e in generale per risolvere problemi 'difficili'.

#figure(image("img/lezione20/metaeuristiche.svg", width: 70%), caption: [Classificazione metaeuristiche.])

Le metaeuristiche permetto di fare ricerche *diversificate*, ovvero ricerche che non sono confinate ad un numero ridotto di regioni.
Ci permettono tramite l'*intensificazione* di poter esplorare in profondità delle regioni promettenti nella speranza di trovare una soluzione migliore.

Questo però non ci garantisce che verrà trovata una soluzione ottima globale.

Abbiamo due categorie di metaeuristiche:

- *Soluzione singola*: una singola soluzione candidata che viene migliorata mediante ricerca locale, questo può portare a far bloccare la ricerca in minimi locali.

- *Basate su popolazione*: abbiamo molteplici soluzioni candidate durante il processo di ricerca; evitiamo blocchi in minimi locali e abbiamo pìu soluzioni possibili.

#figure(image("img/lezione20/metaeuristiche_albero.svg", width: 60%), caption: [Albero metaeuristiche.])


