#import "../stile.typ": *

= Unificazione

#fonte[capitolo 4, pp. 33--39.]

Per usare una regola, Prolog deve capire se la sua testa "combacia" con ciò che sta cercando. L'operazione che lo stabilisce è l'*unificazione*.

#appunto[Unificare significa "confrontare due termini e chiedermi come posso renderli uguali".]

== Unificatore e m.g.u.

#definition(name: [Unificatore e m.g.u.])[
  Dati due termini $s$ e $t$ e una sostituzione $theta$:
  - $theta$ è un *unificatore* di $s$ e $t$ se $s theta equiv t theta$. Se ne esiste uno, i due termini sono *unificabili*;
  - $theta$ è un *m.g.u.* (_most general unifier_) se è un unificatore e $theta <= sigma$ per ogni altro unificatore $sigma$.
]

$theta <= sigma$ significa che $theta$ è *più generale*: $sigma$ si ottiene da $theta$ aggiungendo altre sostituzioni.

#appunto[L'm.g.u. è quello con il "numero di cambi minimi": rende uguali i termini senza impegnarsi più del necessario.]

#example(name: [Tanti unificatori, un solo m.g.u.])[
  Termini: $f(g(X, a), Z)$ e $f(Y, b)$.
  - $[Y\/g(c, a), X\/c, Z\/b]$ è un unificatore, ma obbliga $X$ a valere $c$ senza motivo.
  - $[Y\/g(h(W), a), X\/h(W), Z\/b]$ è un altro unificatore, anch'esso troppo specifico.
  - $[Y\/g(X, a), Z\/b]$ è l'*m.g.u.*: lascia $X$ libera.
]

Questa è l'*unificazione sintattica*: due termini si unificano solo se diventano *scritti* allo stesso modo. Nessuno sa, per esempio, che $1 + 2$ e $3$ valgono uguale.

Visivamente, unificare vuol dire *sovrapporre due alberi etichettati*: i nodi con un simbolo di funzione devono coincidere, mentre una variabile può essere rimpiazzata da un intero sottoalbero.

== Sistemi di equazioni e atomi

#definition(name: [Sistema di equazioni])[
  $C equiv (s_1 = t_1 and dots.c and s_n = t_n)$, con $s_i$ e $t_i$ termini. $theta$ è unificatore di $C$ se $s_i theta equiv t_i theta$ per ogni $i$.
]

#definition(name: [Unificatore di due atomi])[
  $theta$ unifica gli atomi $A_1$ e $A_2$ se:
  - hanno *stesso predicato e stessa arità*: $A_1 equiv p(s_1, ..., s_n)$ e $A_2 equiv p(t_1, ..., t_n)$;
  - $theta$ unifica il sistema $s_1 = t_1 and dots.c and s_n = t_n$.

  Se è anche m.g.u. si scrive $theta = "mgu"(A_1, A_2)$.
]

== L'algoritmo di unificazione

Si parte dal sistema e si applicano queste regole finché è possibile.

#table(
  columns: (auto, 1.55fr, 1.25fr, 1.45fr),
  [], [Se trovo], [Diventa], [In parole],
  [(1)], [$f(s_1, ..., s_n) = f(t_1, ..., t_n)$], [$s_1 = t_1 and ... and s_n = t_n$], [confronto gli argomenti],
  [(2)], [$f(...) = g(...)$, simboli diversi], [*false*], [fallimento (anche per arità diverse)],
  [(3)], [$X = X$], [si elimina], [equazione inutile],
  [(4)], [$t = X$, con $t$ non variabile], [$X = t$], [porto la variabile a sinistra],
  [(5)], [$X = t$, con $X in C$ e $X in.not t$], [$C[X\/t] and X = t$], [sostituisco $X$ ovunque],
  [(6)], [$X = t$, con $X$ dentro $t$ e $X equiv.not t$], [*false*], [*occur-check*: termine infinito],
)

Se non si arriva a *false*, il sistema finale è in *forma risolta* e fornisce direttamente l'm.g.u.

#example(name: [Esecuzione passo per passo])[
  Unifichiamo $f(X, Y, Z)$ e $f(Y, Z, X)$.
  + Regola (1): #h(0.3em) $X = Y and Y = Z and Z = X$
  + Regola (5) su $X = Y$: #h(0.3em) $X = Y and Y = Z and Z = Y$
  + Regola (5) su $Y = Z$: #h(0.3em) $X = Z and Y = Z and Z = Z$
  + Regola (3): #h(0.3em) $X = Z and Y = Z$

  L'm.g.u. è $[X\/Z, Y\/Z]$: le tre variabili devono coincidere.
]

#integrazione(titolo: [due casi di fallimento])[
  - $f(a, X) = f(b, c)$: la regola (1) dà $a = b and X = c$; la regola (2) su $a = b$ dà *false*.
  - $X = f(X)$: la regola (6) dà *false*. Sostituendo si otterrebbe $f(f(f(...)))$ senza fine.
]

#appunto["Le variabili logiche non hanno assegnamento ma *unificazione*."]

Dopo `X = 5`, nella stessa derivazione $X$ *è* 5: non può diventare 6, come farebbe `x` in un linguaggio imperativo.
