#import "../../Template typst/template.typ": (
  c-border, definition, exam, example, formula, note, separator, theorem, warning,
)
#import "@preview/fletcher:0.5.8" as fletcher: diagram, edge, node

= Lezione 14 del 6 novembre 2026 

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



