#import "../../Template typst/template.typ": (
  c-border, definition, exam, example, formula, note, separator, theorem, warning,
)
#import "@preview/fletcher:0.5.8" as fletcher: diagram, edge, node

= Lezione 14, 15, 16; dal 6 novembre al 13 novembre 2026

Riprendiamo con le metodologie di clustering gerarchico, ci eravamo fermati al
metodo CURE, adesso introduciamo il metodo *Chameleon*.

== Metodologie di clustering gerarchico pt.2

=== Metodo Chameleon

Il metodo *Chameleon* si basa sulla modellazione dinamica per stabilire la relazione tra le coppie di cluster.
Sviluppato per superare le debolezze delle metodologie ROCK e CURE.

- ROCK enfatizza l'interconnettività tra i cluster ignorando le informazioni relative alla vicinanza dei cluster.
- CURE considera la prossimità tra i cluster ignorando l'interconnettività.

#note[
  *Interconnettività tra cluster*: Quanto i punti di un cluster sono vicini tra loro, e quanto sono separati dai punti di altri cluster.
]


Nella metodologia Chameleon la somiglianza tra cluster viene calcolata in base a come gli oggetti sono ben collegati
all'interno di un cluster (*interconnettività*) e alla vicinanza tra cluster (*prossimità*).

Due cluster vengono uniti se la loro interconnettività è alta e se sono anche vicini tra loro.

Questo processo di fusione basato su interconnettività e prossimità permette di facilitare la scoperta di
cluster naturali e omogenei ed è possibile applicarla a qualunque tipo di dato affinché venga definita
una funzione di somiglianza.

==== Approccio k-NN

La metodologia Chameleon utilizza un approccio basato su *k-nearest-neighbor graph*.

#figure(image("img/lezione14/chameleon_pipeline_clustering.svg"), caption: [Esempio di clustering con Chamaleon.])

Chameleon utilizza un algoritmo di partizionamento per partizionare il grafo in un gran numero di sottogruppi
relativamente piccoli.

Sfrutta quindi un algoritmo di *clustering gerarchico agglomerativo* che unisce ripetutamente i sottogruppi in base alla loro somiglianza.
Per determinare le coppie più simili tra loro si tiene conto sia dell'interconnettività che della prossimità.

==== Partizionamento

Un cluster di partenza $bold(C)$ è *partizionato* in due sottogruppi $bold(C_i)$ e $bold(C_j)$ in modo da
*minimizzare* il peso degli archi che verrebbero tagliati dividendo il cluster $C$ in due sottogruppi $C_i$ e $C_j$.

Detto più semplicemente, si cerca il punto in cui il cluster è meno compatto e si effettua il taglio in modo da perdere
meno archi possibili.

Per esempio se avessimo un cluster $C$ formato da due gruppi collegati da un solo legame debole, allora la divisione migliore
per quel cluster è dividere su quel legame debole tra i due gruppi.

Il peso del taglio vene denotato come: $italic(bold("EC"_{C_i, C_j}))$ (*Edge Cut*)
questo rappresenta l'interconnettività assoluta tra i due cluster $C_i$ e $C_j$.

Chameleon quindi determina la somiglianza tra ciascuna coppia di cluster $C_i$ e $C_j$ in base alla loro
*interconnettività relativa*, $italic("RI")(C_i, C_j)$ e alla lora *vicinanza relativa*, $italic("RC")(C_i, C_j)$.


#definition(name: "Interconnettività relativa")[
  Nel dettaglio, l'*interconnettività relativa* tra due cluster $C_i$ e $C_j$ è definita come l'interconnettività
  assoluta tra $C_i$ e $C_j$, normalizzata rispetto all'interconnettività interna tra i due cluster.

  $ italic("RI") (C_i, C_j) = frac(|italic("EC")_{C_i, C_j}|, 1/2 (|italic("EC")_C_i + italic("EC")_C_j|)) $

  - $italic("EC")_(C_i, C_j)$ è l'interconnettività assoluta per il cluster formato dall'unione di $C_i$ e $C_j$.

  - $italic("EC")_C_i$ è la somma minima degli archi tagliati dal partizionamento che dividono $C_i$, o $C_j$ in due parti approssimativamente uguali.
]

#definition(name: "Vicinanza relativa")[
  Nel dettaglio, la *vicinanza relativa* tra due cluster $C_i$ e $C_j$ è definita come la vicinanza
  assoluta tra $C_i$ e $C_j$, normalizzata rispetto alla vicinanza interna tra i due cluster.

  $
    italic("RC") (C_i, C_j) = frac(S_"EC"_{C_i, C_j}, frac(|C_i|, |C_i| + |C_j|) S_"EC"_C_i + frac(|C_j|, |C_i| + |C_j|) S_"EC"_C_i)
  $

  - $S_italic("EC")_(C_i, C_j)$ è il peso medio degli archi  che connettono i vertici di $C_i$ ai veritici di $C_j$.

  - $S_italic("EC")_C_i$ è il peso medio delgi archi che appartengono alla bisettrice di taglio del cluster $C_i$.
]

#figure(image("img/lezione14/chameleon_partizionamento_iniziale.svg"), caption: [Partizionamento iniziale di Chameleon])

=== Vantaggio di Chameleon

La metodologia Chameleon ha dimostrato di avere un potere maggiore nello scoprire *cluster di forma arbitraria di alta qualità* rispetto a diversi algoritmi come BIRCH e DBSCAN che si basano su densità. Nel caso peggiore, con Chameleon, l'elaborazione dei dati ad alta dimensionalità può richiedere un tempo $O(n^2)$ nel caso peggiore.

#figure(image("img/lezione14/datasets_ds1_ds5.svg"), caption: [Esempio utilizzo Chamaleon su dataset.])

=== Algoritmi randomizzati

==== Algoritmi randomizzati: 1-mediana (centroide)

Iniziamo a vedere come funzionano gli algoritmi di clustering randomizzati.
Un algoritmo basato su 1-mediana, o centroide, di un sottoinsieme $S$ di uno spazio metrico è quell'elemento che *minimizza* la somma delle
distanze dagli altri elementi di $S$. Cioè $c$ in $S$ che minimizza la funzione $w(c) = sum_(s in S) d(s, c)$.

#pagebreak()

Un modo efficiente per calcolarla in modo *approssimato* è:

+ Dividere $S$ in triple random
+ Per ogni tripla T seleziona la 1-mediana di T e butta via gli altri due punti
+ Continua ricorsivamente suddividendo in triple e selezionando le 1-mediane
+ La 1-mediana finale è l'output

#figure(image("img/lezione14/eliminazione_punti.svg"), caption: [Esempio di algoritmo 1-mediana.])

=== Algoritmi randomizzati: diametro

Questo tipo di algoritmi trova cluster di forma *ipersferica*.

+ Ad ogni round, gli elementi che passano il turno precedente sono partizionati in modo casuale in sottoinsiemi, $X_1, dots, X_n$
+ Ogni sottoinsieme $X_i$ è processato localmente tramite una procedura che calcola la 1-mediana $x_i$
+ Gli elementi $x_i, dots, x_k$ vanno alla fase successiva
+ L'algoritmo viene applicato ricorsivamente
+ L'algoritmo termina quando rimangono solo due elementi. Tali elementi sono scelti per approssimare il diametro di $S$

#theorem(name: "Numero di distanze eseguite")[
  Dato un insieme $S$ di cardinalità $n = 3^r$, l'algoritmo esegue esattamente $3/2 (n - 1)$ distanze.
]

== Antipole clustering (Nelle slide Antilope)

È una tecnica di clustering gerarchico progettata per *grandi dataset in spazi metrici generici*.
È molto utilizzata per l'*indicizzazione* di database multimediali e nel campo della bioinformatica.

La definizione di antipole clustering è la seguente:

#definition(name: "Antipole clustering")[
  Sia $S$ un insieme di oggetti di uno spazio metrico $(X, d)$ e sia $sigma$ un numero reale positivo.

  Un $bold(sigma-"antipole")$ per $S$ è una coppia $(a, b)$ di elementi $S$ tale che $d(a, b) > sigma$
]

=== Fasi algoritmo

La fase 1 dell'algoritmo antipole consiste in:

+ Dividere l'insieme $S$ in triple random
+ Per ogni tripla $T$ selezionare i poli $a$ e $b$
  - Se il diametro $d(a, b) > sigma$ allora STOP e ritorna $(a, b)$.
  - Altrimenti $a$ e $b$ vanno al round successivo e butta via il terzo, che è la 1-mediana di $T$.
+ Continua ricorsivamente suddividendo in triple, selezionando i poli ed eventualmente producendo in output il diametro > $sigma$
+ Ritorna *FAIL*.

#theorem(name: "Complessità computazionale Antipole")[
  Dato un insieme $S$ di cardinalità $n$, l'algoritmo esegue al più $n$ distanze.
]

La fase 2 consiste in:

+ Se antipole è *FAIL* allora non spezzare e ritorna il cluster
+ Altrimenti sia $(a, b)$ l'antipole tale che $d(a, b)$ è maggiore della soglia. Spezza in due sottoinsiemi secondo la maggiore vicinanza ad a o b.
+ Continua ricorsivamente sui due sottoinsiemi finché si ottiene l'insieme finale di cluster.


#figure(image("img/lezione14/antipole_clustering.svg", width: 80%), caption: [Esempio di Antipole clustering.])

== Range search e Nearest neighbor

Dati un oggetto $q$ e un database $D$, ed una soglia $t$, la *Range Query* $(q, t)$ chiede di trovare
tutti gli oggetti di $D$ che distano meno di $t$ dall'oggetto $q$.

La versione *k-nearest-neighbor Query*, chiede di trovare i k oggetti nel database $D$ più vicini all'oggetto $q$.

=== Proprietà triangolare

- $d(q, C) <= d(q, o') + d(o', C)$
- $d(q, o') >= d(q, C) - d(o', C)$
- $d(o', C) <= r$ quindi $-d(o', C) >= -r$
- $d(q, o') >= d(q, C) - d(o', C) >= d(q, C) - r > t$ \
  Possiamo scartare tutti gli elementi del cluster
- $d(o', q) <= d(o', C) + d(C, q)$
- $d(o', C) <= r$
- $d(o', q) <= r + d(q, C) <= t$ \
  Tutti gli elementi del cluster sono ad una distanza minore o uguale di $t$ da $q$
- $d(q, C) - r > t$ ne segue $d(q, C) > t + r$
- $r + d(q, C) <= t$ ne segue $d(q, C) <= t - r$
- $d(q, C) <= t + r$ e $d(q, C) > t - r$ \
  Ogni elemento del cluster deve essere esaminato per verificare se si trova ad una distanza minore di $t$ da $q$.

#figure(image("img/lezione14/proprietà_triangoalre.svg", width: 80%), caption: [Proprietà trinagolare.])

== Clustering basato sulla densità

Il clustering basato sulla densità utilizza come criterio di cluster locale la densità di come sono connessi i punti.

Le caratteristiche principali sono:

- Scoprire cluster di forma arbitraria
- Manipolare rumore
- 1 scan dei dati
- Ha bisogno di parametri di densità per definire al condizione di stop

#figure(image("img/lezione14/cluster_densita.svg", width: 80%), caption: [Esempio di clustering basato su densità.])

==== Parametri clustering su densità

Il clustering basato su densità ha come parametri:

- _*Eps*_: Raggio massimo del vicinato, intorno.
- _*MinPts*_: Minimo numero di punit nel Eps-intorno $N_"Eps" (q)$ di quel punto, con $N_"Eps" (q) = {p in D : "dist"(p, q) <= italic("Eps")}$

Un punto $p$ è *direttamente raggiungibile per densità* da un punto $q$ rispetto a _Eps_, _MinPts_ se:
- $p$ appartiene a $N_"Eps" (q)$
- Condizione di punto centrale (core point): $|N_"Eps" (q)| >= italic("MinPts")$

#figure(
  image("img/lezione14/raggiungibilità_diretta_densità.svg", width: 40%),
  caption: [Direttamente raggiungibile per densità.],
)

Un punto $p$ è *raggiungibile per densità* da un punto $q$ rispetto a _Eps_, _MinPts_ se e solo se vi è una
catena di punti $p_1, dots, p_n, quad p_1 = q$, $p_n = p$ tali che $p_i + 1$ è direttamente raggiungibile per densità da $p_i$

#figure(image("img/lezione14/raggiungibilità_per_densità.svg", width: 40%), caption: [Raggiungibilità per densità.])


Un punto $p$ è *connesso per densità* a un punto $q$ rispetto a _Eps_, _MinPts_ se vi è un punto o tale che sia $p$ che $q$ sono
raggiungibili per densità da o rispetto a _Eps_ e _MinPts_

Si crea una catena di core points.

#figure(image("img/lezione14/connessione_per_densita.svg", width: 40%), caption: [Connessione per densità.])

=== DBSCAN

La metodologia *DBSCAN, Density Based Spatial Clustering* è una tecnica di clustering basato su *densità*.
Riesce a lavorare anche in presenza di rumore all'interno del dataset.

Un cluster in DBSCAN viene definito come un insieme massimale di punti connessi per densità:


Un cluster $C$ in $D$ rispetto a $epsilon$ (_Eps_) e _MinPts_ è un insieme non vuoto di punti $D$ tale che:

+ $forall p, q in D$ se $p in C$ e $q$ è raggiungibile per densità da $p$ rispetto a $epsilon$ e _MinPts_ allora $q in C$. (*Massimalità*)
+ $forall p, q in C$, $p$ è connesso per densità a $q$. (*Connettività*)

#figure(image("img/lezione14/dbscan.svg", width: 40%), caption: [Esempio di DBSCAN.])

==== Algoritmo DBSCAN

+ Selezionare un punto $p$ in modo arbitrario
+ Se $p$ è core point: ossia per cui sia $|N_"Eps" (p)| >= italic("MinPts")$
  - Ritrova tutti i punti raggiungibili per densità da $p$ rispetto a _Eps_ e _MinPts_, si è formato un cluster
  - Il cluster così individuato è indipendente da quale dei suoi core point si è partiti poiché fra i core point la relazione di raggiungibile per densità è simmetrica
+ Altrimenti p è marcato come noise. Se dovesse essere un punto nel border esso sarà recuperato durante successive iterazioni dell'algoritmo
+ Continua il processo fino a quando tutti i punti sono stati processati


Siccome DBSCAN riesce a lavorare molto bene con il rumore all'interno dei dati, viene applicato anche come tecnica di *outlier detection*.

#figure(image("img/lezione14/dbscan_vs_kmeans.svg", width: 80%), caption: [Differenze tra DBSCAN e k-means.])

== Constraint-based clustering

Questa metodologia di clustering si basa sulla clusterizzazione in presenza di *vincoli*.

Ipotizzando di voler decidere dove posizionare macchine ATM (bancomat); vogliamo che gli ATM siano accessibili in modo
efficiente ai clienti della banca.
Per questo dobbiamo tenere conto di eventuali ostacoli che possono presentarsi nel piano, per esempio come fiumi, montagne, condomini etc...

#figure(image("img/lezione14/clustering_ostacoli.svg", width: 60%), caption: [Clustering con vincoli.])

La misura della distanza deve tenere conto di questi *vincoli*.

Un punto $p$ è *visibile* da un punto $q$, nella regione $R$, se una linea retta può essere tracciata tra $p$ e $q$ senza intersecare ostacoli.

#figure(
  image("img/lezione14/vg.svg", width: 60%),
  caption: [Esempio di visibilità tra punti $p$ e $q$. Questo è un *grafo di visibilità*.],
)

Un *grafo di visibilità* è un grafo $"VG" = (V, E)$, tale che:
- Ogni vertice degli ostacoli sono nodi del grafo
- Esiste un arco tra $v_1$ e $v_2$ in $E$ se $v_1$ è visibile da $v_2$

Lo shortest path nel grafo di visibilità tra due punti $p$ e $q$ è la *distanza da usare per clusterizzare*.


== Valutazione del clustering

Dopo aver fatto clustering, dobbiamo anche capire se abbiamo ottenuto un risultato valido oppure no.
Adesso vediamo alcune tecniche di valutazione per le metodologie di clustering.

Come già detto nelle scorse lezioni, un buon metodo di clustering produrrà cluster di *alta qualità* con:

- *alta* similarità *intra*-classe
- *bassa* similarità *inter*-classe

La qualità del risultato è influenzata dalla misura di similarità utilizzata e dall'algoritmo di clustering scelto.

La qualità di un buon metodo di clustering si valuta anche in base nella sua capacità di trovare *pattern nascosti*.

Un problema per quanto riguarda il clustering, come visto a lezione, è che non esiste un numero corretto di cluster per un dato problema.

#figure(
  image("img/lezione14/clustering_comparison.svg", width: 60%),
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

#figure(image("img/lezione14/correlation_clusters.svg", width: 60%), caption: [Esempio di correlazione tra cluster.])

#figure(
  image("img/lezione14/similarity_matrix_clusters.svg", width: 60%),
  caption: [Esempio di correlazione con heatmap.],
)

#figure(
  image("img/lezione14/kmeans_random_similarity.svg", width: 60%),
  caption: [Esempio con dati randomici e k-means come algoritmo di clustering.],
)

#figure(
  image("img/lezione14/correlazione_DBSCAN.svg", width: 60%),
  caption: [Esempio di correlazione con DBSCAN. La correlazione non è una buona misura di similarità per il metodo DBSCAN.],
)

=== Indice interno, SSE

Per utilizzare la *sum of squared error* si deve definire un prototipo (centroide/medoide) degli elementi del cluster.
L'indice SSE è un buon indice per confrontare due insiemi di clustering e sia due cluster; possiamo sfrutarlo anche per
calcolare il numero ottimale di cluster nel metodo k-means.

#figure(image("img/lezione14/sse_kmeans.svg", width: 60%), caption: [Calcolo SSE su k-means.])

#pagebreak()

==== Altre misure interne, coesione e separazione

Abbiamo anche altri due indici interni, come la *coesione* e la *separazione*.

La *coesione* misura l'affinità tra gli oggetti di un cluster, mentre la *separazione* misura quanto i cluster sono distinti e ben separati rispetto agli altri cluster.

#figure(image("img/lezione14/cohesion_separation.svg", width: 60%), caption: [Misure di coesione e separazione.])

#figure(
  image("img/lezione14/prototype_view.svg", width: 60%),
  caption: [View basata su prototipo, ovvero definizione di centroidi o medoidi.],
)

#figure(image("img/lezione14/cohesion_separation_graph_view.svg", width: 60%), caption: [View basata su grafo.])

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

#figure(image("img/lezione14/silhouette_score.svg", width: 60%), caption: [Silhouette Coefficient.])

Il coefficiente di silhouette ha *sempre* valori compresi tra -1 e 1. Il caso -1 è quello che vogliamo evitare, perché significherebbe che $a_i > b_i$.
Vogliamo avere un valore positivo, ovvero $a_i < b_i$, con $a_i$ molto piccolo ($approx 0$), in questo caso $s_i$ tende a 1.

Su un *singolo cluster* il coefficiente è la media dei coefficienti di tutti i punti del cluster.
Per un *clustering completo* è la media dei coefficienti di tutti i punti.

=== Metodo del gomito

Il *metodo del gomito* utilizza un grafico tra la somma intra-cluster dei quadrati delle distanze tra i punti di ciascun cluster e il rispettivo centroide, e il numero di cluster ($K$).

Per determinare il numero ottimale di cluster, si seleziona un valore tale per $K$ nel punto di 'gomito', o il punto dopo dove l'errore inizia a diminuire in modo lineare.

#figure(
  image("img/lezione14/metodo_gomito.svg", width: 60%),
  caption: [Metodo del gomito.],
)

Nell'immagine qui sopra non abbiamo un punto di flesso molto marcato, valori ottimali per $K$ possono essere sia 5, 6 o 7.

==== Calinski Harbasz

Un altro metodo come il punteggio *Calinski Harbasz* che permette di calcolare il rapporto di dispersione tra
e all'interno dei cluster, quindi incorpora anche le informazioni sulla distanza tra i cluster. Più è alto il punteggio, migliore è la prestazione.

È anche noto come criterio del rapporto di varianza ed è definito come:

#pagebreak()

#definition(name: "Metodo Calinski Harbasz")[
  $ s = frac("tr"(B_k), "tr"(W_k)) times frac(n_E - k, k - 1) $

  - $"tr"(B_k)$, è la traccia della matrice di dispersione tra i gruppi
  - $"tr"(W_k)$, è la traccia della matrice di dispersione all'interno del cluster definita da:
    - $W_k = sum_(q=1)^k sum_(x in C_q) (x - c_q) (x - c_q)^T$
    - $B_k = sum_(q=1)^k n_q (c_q - c_E) (c_q - c_E)^T$

  - $C_q$, punti del cluster $q$
  - $n_q = |C_q|$
  - $c_q$, centroide del cluster q
  - $E$, l'insieme globale di punti
  - $n_E = |E|$
  - $c_E$, centroide del cluster $E$

]

#figure(image("img/lezione14/calinski_harabasz_elbow.svg", width: 60%), caption: [Metodo Calinski Harbasz.])

Dal grafico possiamo vedere che il valore ottimale di $K$ sia 6. Sebbene il punteggio Calinski Harbasz sia
veloce da calcolare, è generalmente più alto per i cluster convessi rispetto ad altri tipi di cluster, come i cluster di densità.

=== Indice Davis-Bouldin

L'indice *Davis-Bouldin* è  definito come la misura di somiglianza media di ciascun cluster con il suo cluster più simile.
La somiglianza è data dal rapporto tra le distanze all'interno del cluster e le distanze tra i cluster. In questo modo, cluster più distanti
e meno dispersi porteranno a un punteggio migliore.

L'indice è generalmente più alto per i cluster convessi rispetto ad altri tipi di cluster, per esempio come i cluster basati su densità.

#definition(name: "Indice Davis-Bouldin")[
  È definito come la similarità media tra ogni cluster $C_i, i = 1, dots, k$, ed il cluste più simile ad esso $C_j$:

  $ "DB" = 1/k sum_(i = 1)^k max_(i != j) R_(i j) $

  con:

  $ R_(i j) = frac(s_i + s_j, d_(i j)) $

  - $s_i$, distanza media tra ogni punto del cluster $i$ ed il suo centroide
  - $d_(i j)$, distanza tra i centroidi del cluster $i$ e $j$
]




#figure(image("img/lezione14/davies_bouldin_clustering.svg", width: 60%), caption: [Esempio di indice Davis-Bouldin.])

#figure(
  image("img/lezione14/db_index_clusters.svg", width: 60%),
  caption: [In questo caso si puo usare l'indice Davis-Bouldin anche per determinare la presenza di una struttura di clustering.],
)


== Criteri interni per gerarchie

Come facciamo a stabilire se una gerarchia fitta bene i dati su cui l'abbiamo calcolata?
Oppure se possiamo fidarci di un determinato risultato di clustering gerarchico?

Potremmo usare la *Cophenetic correlation coefficient (CPCC)* e la *cophenetic distance*.
La cophenetic distance indica il livello di un dendrogramma dove due oggetti sono stati messi nello stesso cluster per la prima volta

#figure(image("img/lezione14/dendrogram.svg", width: 60%), caption: [Esempio di cophenetic distance.])


#definition(name: "Cophenetic distnace")[

  La cophenetic distance misura quanto sono simili due oggetti 'dato l'albero', cioè la misura di distanza espressa dall'albero.
  $
    italic("CPCC") = (
    1/M sum_(i,j) d(i,j) d_c(i,j) - m_d m_c
    ) / (
    sqrt(1/M sum_(i,j) d^2(i,j) - m_d)
    sqrt(1/M sum_(i,j) d_C^2(i,j) - m_C)
    ) quad "con" 1 <= i < j <= n
  $

  - $m_D = 1/M sum_(i, j) d(i, j)$, misura la correlazione tra la distanza derivante dai dati e la distanza derivante dal dendrogramma che spiega i dati.

  - $m_C = 1/M sum_(i, j) d_c (i, j)$, CPCC varia tra -1 e 1, più e vicino a 1 e migliore è il risultato di clustering. Più è vicino ad 1 e più alta è la correlazione, se è più vicino a -1 allora sono anti-correlate.
]

== Misure esterne o supervisionate

Abbiamo misure *classification based*, che sono simili a quelle utilizzate per valutare i classificatori sulla base della capacità di riconoscere
correttamente l'appartenenza di un *test item* alla classe corretta.
Quindi vogliamo misurare la capacità dell'algoritmo di clustering nel ritrovare le classi presenti nel dataset di test.

Per valutare si prende un dataset classificato, e si va a partizionarlo in classi disgiunte, si ignora l'etichetta della classe, si applica l'algoritmo di clustering e si valuta il risultato ottenuto.

Per validare il risultato usiamo *precision*, *recall* e *F-measure*

Le usiamo per validare un singolo cluster $i$ rispetto alla classe $j$:

- $m$, numero totale di elementi da clusterizzare
- $m_i$, numero di elementi del cluster $i$
- $m_j$, numero di elementi della classe $j$
- $m_(i j)$, numero di elementi del cluster $i$ appartenenti alla classe $j$

- *precision*, $p_(i j) = m_(i j) / m_i$
- *recall*, $r_(i j) = m_(i j) / m_j$

Per estendere queste misure a un clustering completo, per ogni cluster scegliamo la massima precision, o la massima recall.
Sommiamo su tutti i cluster precision, recall e F-measure.

=== Purezza ad entropia di un clustering

Per la *purezza* di un clustering seguiamo lo stesso concetto della precisione, ovvero la probabilità che un membro del cluster $i$ appartenga alla classe $j$.

- Purezza di un *singolo cluster*, uguale a 1 se tutti appartengono ad una sola classe, quindi: $p_i = max_j p_(i j)$

- Purezza del *clustering completo*: $p = sum_(i = 1)^k frac(m_i, m) p_i$

Mentre per l'*entropia* di un clustering:

- Entropia del *singolo cluster*: se è uguale a 0, tutti appartengono ad una sola classe, altrimenti: $e_i = sum_(j = 1)^L p_(i j) log(p_(i j))$ \ questo indica come si distribuiscono i punti nel cluster.

- Entropia del *clustering completo*: $e = sum_(i = 1)^K frac(m_i, m) e_i$

=== Matrici di incidenza

Come misure esterne abbiamo anche le *matrici d'incidenza*:

- Matrice di *incidenza per il clustering* $(n times n)$
  - Entry $(i, j) = 1$, i due oggetti appartengono allo stesso cluster
  - Entry $(i, j) = 0$, i due oggetti appartengono a cluster diversi

- Matrice di *incidenza per le classi note* $(n times n)$
  - Entry $(i, j) = 1$, i due oggetti appartengono alla stessa classe
  - Entry $(i, j) = 0$, i due oggetti appartengono a classi differenti

Su queste matrici possiamo calcolarne la *correlazione*, oppure misurare la vicinanza tramite una misura di *similarità per dati binari*

- $f_(01)$ = numero di coppie $i, j$ con classe differente e cluster uguale
- $f_(10)$ = numero di coppie $i, j$ con classe uguale e cluster differente
- $f_(11)$ = numero di coppie $i, j$ con classe uguale e cluster uguale

Su queste misure possiamo applicare la *similarità di Jaccard*:

$ italic("jaccard_sim") = frac(f_(11), f_(01) + f_(10) + f_(11)) $


== Identificare gli outlier

Un problema con le metdologie di clustering è che alcuni metodi non tengono conto degli outlier dei dati. Questo può influenzare il risultato dell'algoritmo di clustering, soprattutto se è un algoritmo basato su centroidi o medoidi.

Gli outlier sono oggetti molto differenti dal resto di tutti gli altri dati. Un esempio di outlier possono essere le frodi bancarie, o pazienti con sintomi completamente diversi ma con la stessa malattia.

Prima di fare classificazione, conviene fare clustering, e prima ancora di applicare un algoritmo di clustering conviene fare *outlier detection*.
Si usa *DBSCAN* che è in grado di fare outlier detection.

Per identificare gli outlier si usano diversi fattori, come la *Local outlier factor (LOF)*:
- Essere un outlier in base al comportamento del suo vicinato
- Definire un grado di outlierness, cioè il local outlier factor (quanto è isolato un oggetto a confronto al suo intorno)

Si può usare la *K-distance(p)* di un oggetto $p$, che è la massima distanza di $p$ dai suoi $k$ più vicini punti. $K$ per i metodi come DBSCAN è il _MinPts_, ovvero il minimo numero di punti per poter definire un cluster.

Possiamo definire anche una versione alternativa della densità, come la *K-distance intorno*, dove $N_("k-distance"(p)) (p)$ sono i $k$ punti la cui distanza è al massimo k-distance da $p$.

Un'altra tecnica di identificazione degli outlier si basa sulla *reachability distance*, definita come: reach-dist$(p, o)$, dove $o$ è un punto dell'intorno di p con raggio MinPts-distance.

$ "reach-dist"(p, o) = max{d(p, o), "MinPts-distance"(o)} $

#figure(image("img/lezione14/reachability_distance.svg", width: 60%), caption: [Esempio di reachability distance.])

Per finire abbiamo anche altre due metriche:

#let mp = $italic("MinPts")$
#let lrd = $italic("lrd")$
#let LOF = $italic("LOF")$


- *Local reachability distance*: $lrd_mp (p) = abs(N_mp (p)) / (sum_(o in N_mp (p)) "reach-dist"_mp (p, o))$

#v(0.5cm)

- *Local outlier factor*: $LOF_mp (p) = 1 / abs(N_mp (p)) sum_(o in N_mp (p)) (lrd_mp (o)) / (lrd_mp (p))$

Se *LOF* = 1 allora p non è un outlier.

Per valori alti per LOF p è un outlier perché la distanza tra $p$ e $o$ è grande e sarà al numeratore nella sommatoria, mentre al denominatore avremo le MinPts-distance di $o$ le quali saranno piccole.
