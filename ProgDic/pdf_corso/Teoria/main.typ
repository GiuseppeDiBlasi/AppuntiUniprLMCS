// Compila questo file: typst compile main.typ
// Ogni sezione principale sta in un file separato dentro sezioni/
#import "stile.typ": *

#show: academic-paper.with(
  title: "Programmazione dichiarativa",
  subtitle: "Prolog e Answer Set Programming — dalle dispense di Dovier e Formisano",
  authors: ((name: "Giuseppe Di Blasi & Chiara Grassi", affiliation: "Scienze Informatiche, Università di Parma"),),
  date: "Dicembre 2026",
  abstract: [Appunti costruiti sulle parti evidenziate e sulle note a mano del file Inc-dovier-3. L'ordine è quello delle dispense. I riquadri indicano la provenienza: le note a mano sono marcate come "Appunto a mano", mentre ciò che è stato aggiunto per spiegare meglio è marcato come "Integrazione".],
  toc: true,
  toc-depth: 2,
)
#show: impaginazione

#include "sezioni/01-richiami-di-logica.typ"
#include "sezioni/02-clausole-definite.typ"
#include "sezioni/03-unificazione.typ"
#include "sezioni/04-sld-risoluzione.typ"
#include "sezioni/05-semantica-e-tp.typ"
#include "sezioni/06-prolog-in-breve.typ"
#include "sezioni/07-tecniche-di-programmazione.typ"
#include "sezioni/08-programmi-generali.typ"
#include "sezioni/09-answer-set-programming.typ"
#include "sezioni/10-problemi-con-asp.typ"
#include "sezioni/11-planning.typ"
