# Lezione 28 del 2 dicembre

## Seminario PPL 

Problema

Hardware più potente e software più complessi rispetto al passato

La verifica tramite metodi formali ha l'obiettivo di provare che tutte le possibili 
esecuzioni siano corrette in tutti gli ambienti d'esecuzione d'interesse.

- Static analysis è un metodo di verifica formale.

Come forma d'approssimazione si usa l'interpretazione astratta, framework per ragionare sulla nozione di approssimazione.
Un'analisi precisa costa troppo, l'opposto tipicamente è imprecisa.

Interpretazione concreta è generalmente costosa, se conosco la guardia del while (slide 27) posso fare interpretazione concreta.

inviluppo convesso: calcolare il poliedro per contenere tutti i punti tra due insiemi.

Monotonia su contenuto informativo: mantiene lo stesso livello di informazione tra input e output 

## Widening per poliedri convessi 

In questo caso il widening non è monotono. 

La costruzione semantica dipende dal linguaggio.

Per rappresentare il dominio dei segni mi servono almeno 2 bit.

Le aree verdi sono aree di impercisione.

Nei poliedri convessi possiamo avere qualunque tipo di pendenza.
La complessità in spazio è esponenziale e in tempo anche essa è esponenziale, nel caso peggiore.

Z-Poliedri: prodotto ridotto tra congruenze e poliedri convessi.

Congruenze trapezoidali.

Coni polinomiali

##  Dominio dei poliedri 

Per approssiamre un cerchio abbiamo un numero infinito possibile di lati, quindi possimao sempre trovare una approssimazone migliore. Per questo usiamo il widening.

Lo stesso poliedro può essere rappresentato in maniere diverse per la forma canonica.

Con un insieme di generatori G si possono descrivere tutte le linee dei raggi e dei punti (????????????)

La combinazione lineare mi permette di rappresentare tutto lo spazio 

Abbiamo anche la combinazione conica, ora sono vincolato dal verso dei segmenti


Teorema della doppia descrizione: dello stesso poliedro convesso, posso generare lo stesso poliedro con un insieme finito di punti generatori.

Motzkin, pricipio di dualità: i vincoli sono i generatori del polare del poliedro.

Per descrivere il poliedro intersezione basta fare l'unione dei vincoli.

## Test d'inclusione 

Usare il widening solo in determinate guardie dei loop.

Poliedro chiuso (topologicamente chiuso): se contiene i limiti di tutte le sue successioni convergenti. (???)

Si aggiunge una dimensione fittizia per rappresentare un poliedro chiuso di dimensione n.

Passare dai vincoli con disequazioni a generatori è altamente costoso come computazione, vale anche il procedimento inverso.

## 

Le operazioni sulla PPL sono interrompibili



