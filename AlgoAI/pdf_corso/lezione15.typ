#import "../../Template typst/template.typ": (
  c-border, definition, exam, example, formula, note, separator, theorem, warning,
)
#import "@preview/fletcher:0.5.8" as fletcher: diagram, edge, node

= Lezione 15 del 9 novembre 2026

== Valutazione del clustering

Nelle scorse 2 lezioni abbiamo visto le metodologie di clustering, in questa lezione invece parliamo
delle tecniche di *valutazione* delle strutture di clutsering.

Come già detto nelle scorse lezioni, un buon metodo di clustering produrrà cluster di *alta qualità* con:

- *alta* similarità *intra*-classe
- *bassa* similarità *inter*-classe

La qualità del risultato è influenzata dalla misura di similarità utilizzata e dall'algoritmo di clustering scelto.

La qualità di un buon metodo di clustering si valuta anche in base nella sua capacità di trovare *pattern nascosti*.

Un problema per quanto riguarda il clustering, come visto a lezione, è che non esiste un numero corretto di cluster per un dato problema.

#figure(
  image("img/lezione15/clustering_comparison.svg", width: 60%),
  caption: [Qui possiamo vedere un esempio dei vari risultati da parte di varie tecniche di clustering. Ma guardando nel modo in cui questi punti sono distribuiti, ha effettivamente senso fare clustering?],
)

A questo punto dobbiamo chiederci come facciamo a validare la bontà di un cluster? E perché ci serve valutarne la bontà?

=== Misure per validare il clustering

Ci serve valutare la bontà di un cluster per evitare di trovare pattern quando invece si tratta di rumore, poter comparare algoritmi diversi, per poter valutare due insiemi di cluster e comparare due cluster.

Possiamo utilizzare due indici:

- *External index*: Misura quanto i cluster individuati corrispondono ad etichette di classe fornite esternamente, quindi abbiamo delle conoscenze sui dati dei cluster
  - Entropia
- *Internal index*: Misura la qualità del clustering senza informazioni o conoscenza
  - Sum of Squared Error (SSE)

Possono essere chiamati *criteri* o, come in questo caso, *indici*.

==== Indice interno, misura di correlazione

Possiamo usare una misura di correlazione per valutare la qualità di un cluster.
Abbiamo due matrici:

- *Matrice di prossimità*: $(n times n)$ per gli $n$ oggetti.
  - Similarità tra ogni coppia di oggetti. Dovrebbe essere $approx 1$ per coppie che stanno nello stesso cluster.

- *Matrice di incidenza*: $(n times n)$
  - Entry $(i, j) = 1$; allora due oggetti appartengono allo stesso cluster
  - Entry $(i, j) = 0$; allora i due oggetti appartengono a cluster diversi

Per ottenere la matrice di correlazione, andiamo a calcolare la correlazione tra le due matrici. Se abbiamo un'alta correlazione i punti che appartengono allo stesso cluster sono vicini.

Se avessimo dei cluster costruiti sulla base della *densità* o *contiguità spaziale* dei punti questa misura non è più adatta.
Questa misura di correlazione funziona molto bene su cluster *ipersferici*.

#figure(image("img/lezione15/correlation_clusters.svg", width: 60%), caption: [Esempio di correlazione tra cluster.])

#figure(
  image("img/lezione15/similarity_matrix_clusters.svg", width: 60%),
  caption: [Esempio di correlazione con heatmap.],
)

#figure(
  image("img/lezione15/kmeans_random_similarity.svg", width: 60%),
  caption: [Esempio con dati randomici e k-means come algoritmo di clustering.],
)

#figure(
  image("img/lezione15/correlazione_DBSCAN.svg", width: 60%),
  caption: [Esempio di correlazione con DBSCAN. La correlazione non è una buona misura di similarità per il metodo DBSCAN.],
)

=== Indice interno, SSE

Per utilizzare la *sum of squared error* si deve definire un prototipo (centroide/medoide) degli elementi del cluster.
L'indice SSE è un buon indice per confrontare due insiemi di clustering e sia due cluster; possiamo sfrutarlo anche per
calcolare il numero ottimale di cluster nel metodo k-means.

#figure(image("img/lezione15/sse_kmeans.svg", width: 60%), caption: [Calcolo SSE su k-means.])

#pagebreak()

==== Altre misure interne, coesione e separazione

Abbiamo anche altri due indici interni, come la *coesione* e la *separazione*.

La *coesione* misura l'affinità tra gli oggetti di un cluster, mentre la *separazione* misura quanto i cluster sono distinti e ben separati rispetto agli altri cluster.

#figure(image("img/lezione15/cohesion_separation.svg", width: 60%), caption: [Misure di coesione e separazione.])

#figure(
  image("img/lezione15/prototype_view.svg", width: 60%),
  caption: [View basata su prototipo, ovvero definizione di centroidi o medoidi.],
)

#figure(image("img/lezione15/cohesion_separation_graph_view.svg", width: 60%), caption: [View basata su grafo.])

==== Altre misure interne, Silhouette Coefficient

Il *Silhouette Coefficient* combina le idee della coesione e della seperation, per singoli punti, cluster singoli o risultati del clustering.

#definition(name: "Silhouette Coefficient")[
  Per un punto $i$:

  - Sia $C_i$ il cluster di $i$
  - Calcolare: $a_i$ = distanza media di $i$ dagli altri punti di $C_i$
  - Calcolare: $b_i$ = distanza media minima di $i$ dai punti del cluster $C$ tale che $C != C_i$
  - Silhouette Coefficient $s_i$ per il punto $i$:

  $ s_i = frac((b_i - a_i), max(a_i, b_i)) $
]

#figure(image("img/lezione15/silhouette_score.svg", width: 60%), caption: [Silhouette Coefficient.])

Il coefficiente di silhouette ha *sempre* valori compresi tra -1 e 1. Il caso -1 è quello che vogliamo evitare, perché significherebbe che $a_i > b_i$.
Vogliamo avere un valore positivo, ovvero $a_i < b_i$, con $a_i$ molto piccolo ($approx 0$), in questo caso $s_i$ tende a 1.

Su un *singolo cluster* il coefficiente è la media dei coefficienti di tutti i punti del cluster.
Per un *clustering completo* è la media dei coefficienti di tutti i punti.

=== Metodo del gomito

Il *metodo del gomito* utilizza un grafico tra la somma intra-cluster dei quadrati delle distanze tra i punti di ciascun cluster e il rispettivo centroide, e il numero di cluster ($K$).

Per determinare il numero ottimale di cluster, si seleziona un valore tale per $K$ nel punto di 'gomito', o il punto dopo dove l'errore inizia a diminuire in modo lineare.

#figure(
  image("img/lezione15/metodo_gomito.svg", width: 60%),
  caption: [Metodo del gomito.],
)

Nell'immagine qui sopra non abbiamo un punto di flesso molto marcato, valori ottimali per $K$ possono essere sia 5, 6 o 7.
