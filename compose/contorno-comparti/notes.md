# contorno_comparti — note

## Fonte

- Compose mart-only del Lab (`support` type file dai mart dei dataset fratelli). compose mart-only: legge i mart dei 13 dataset dati e produce una vista di contorno per comparto/anno e una sintesi Italia; nessun clean o raw proprio.

## Struttura

- Mart: `mart_contorno_comparti` (84 righe, 25 colonne), `mart_contorno_italia` (14 righe, 10 colonne).

## Grano e chiave

  - `mart_contorno_comparti`: chiave `[anno, codi_comparto]`, `not_null`: `[anno, codi_comparto, tot_dipendenti]`, `min_rows`: 50.
  - `mart_contorno_italia`: chiave `[anno]`, `not_null`: `[anno]`, `min_rows`: 10.

## Qualità

- Null in `mart_contorno_comparti`: `tot_modalita` 14.

## Cautele

- È un compose: dipende dai mart dei dataset fratelli e va eseguito dopo `make run-all`; gli anni coperti sono quelli comuni ai dataset (2011-2024).
- Le grandezze sono derivate dai mart sorgente (`tot_dipendenti`, spese, assenze, retribuzioni, ecc.); i NULL indicano fonte non disponibile per quel comparto/anno.
