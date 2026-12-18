# ca_anag_enti_seed — note

## Fonte

- Anagrafica di supporto `../../anagrafica/_data/TipoIstituzione_Istituzione.CSV` (CSV locale, delimitatore `;`), dizionario fisso 2024 del Conto Annuale RGS; una riga per anno e chiave naturale indicata sotto. anagrafica enti (`anagrafica/_data/TipoIstituzione_Istituzione.CSV`): una riga per anno × codice istituzione; contiene tipo istituzione, descrizione, codice fiscale e chiave composita `istituzione` (tipo||codice).

## Struttura

- Clean: 12843 righe su 1 partizioni annuali, 7 colonne (`anno`, `codi_tipo_istituzione`, `desc_tipo_istituzione`, `codi_istituzione`, `desc_istituzione`, `codi_fiscale`, `istituzione`).
- Mart: `ca_anag_enti_seed` (12843 righe, 7 colonne).

## Grano e chiave

- Clean: chiave `[anno, codi_istituzione]` unica; `not_null`: `[anno, codi_istituzione]`; `min_rows`: 1000.
  - `ca_anag_enti_seed`: chiave `[anno, codi_istituzione]`, `not_null`: `[anno, codi_istituzione]`, `min_rows`: 1000.

## Qualità

- Null nel clean: `codi_fiscale` 19.
- Null in `ca_anag_enti_seed`: `codi_fiscale` 19.

## Cautele

- `codi_istituzione` è un intero; `istituzione` è la chiave composita usata dai join dei clean; la chiave del dataset è `[anno, codi_istituzione]`.
