# AppuntiUnipr

## Appunti primo anno

Si trovano sotto la cartella "1_ANNO", contengono tutti i corsi seguiti con appunti
prove d'esame e altro materiale 

## Appunti secondo anno

I file PDF contenenti gli appunti si trovano sotto la cartella:

*nomecorso*/pdf_corso/main.pdf

All'interno ci sono anche i file markdown (.md) con gli appunti presi durante la lezione.

I corsi del secondo anno sono:

- SAandSV: Analisi statica e verifica del software
- AlgoAI: Algoritmi per intelligenza artificiale
- LabAlgoAI: Lab. di Algoritmi per intelligenza artificiale
- ProgDic: Programmazione dichiarativa


## Compilazione pdf degli appunti 

Per compilare i pdf degli appunti scritti in **typst** occorre spostarsi nella directory interessata
per esempio "/AppuntiUniprLMCS/nomecorso/pdf_corso/" e utilizzare il seguente comando:

typst compile --root ../.. main.typ

Questo perché il template utilizzato dentro al main si trova in una cartella che non è la root del documento.

---- IN CORSO -----
