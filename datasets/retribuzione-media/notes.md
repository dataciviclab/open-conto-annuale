# retribuzione_media — note

## Fonte

- RGS MEF — Conto Annuale, ZIP annuale `{year}Tutto.zip` (portale `https://contoannuale.rgs.mef.gov.it/web/sicosito/download`), estratto in `_local/seed/dati/{year}/` da `scripts/extract_dati.py`; file `../../_local/seed/dati/{year}/RETRIBUZIONE_MEDIA_{year}.CSV`; copertura 2011-2024. retribuzione media pro capite per categoria: una riga per anno × ente × contratto × categoria; misure `stipendio`, `ria`, `tredicesima`, `straordinario`, `indennita_fisse`, `altre_accessorie` (euro).

## Struttura

- Clean: 478991 righe su 14 partizioni annuali, 15 colonne (`anno`, `istituzione`, `contratto`, `categoria`, `stipendio`, `ria`, `tredicesima`, `straordinario`, `indennita_fisse`, `altre_accessorie`, `codi_tipo_istituzione`, `codi_istituzione`, `desc_istituzione`, `codi_comparto`, `desc_comparto`).
- Mart: `retribuzione_media_comparti` (1489 righe, 11 colonne), `mart_sintesi` (84 righe, 9 colonne), `mart_trend` (6 righe, 9 colonne).

## Grano e chiave

- Clean: chiave `[anno, istituzione, contratto, categoria]` unica; `not_null`: `[anno, istituzione, contratto]`; `min_rows`: 100.
  - `retribuzione_media_comparti`: chiave `[anno, codi_comparto, categoria]`, `not_null`: `[anno, codi_comparto, categoria]`, `min_rows`: 5.
  - `mart_sintesi`: chiave `[anno, codi_comparto]`, `not_null`: `[anno, codi_comparto]`, `min_rows`: 5.
  - `mart_trend`: chiave `[codi_comparto]`, `not_null`: `[codi_comparto]`, `min_rows`: 5.

## Qualità

- Null nel clean: `desc_istituzione` 23166, `codi_tipo_istituzione` 23166, `codi_istituzione` 23166, `codi_comparto` 112, `desc_comparto` 112.

## Cautele

- Il clean fa left join con le anagrafiche di supporto 2024 (enti, comparti, qualifiche/voci): per gli anni storici le descrizioni di qualifica/voce possono restare NULL per codici non presenti nel dizionario 2024 (fenomeno noto, non un errore).
- Anno dinamico `{year}` e date/formati eterogenei 2014-2016 (schema pre-2017) gestiti da `scripts/extract_dati.py`; il 2013 è già schema moderno.
- Numeri in formato italiano convertiti con `normalize_italian_number()`; le descrizioni anagrafiche arrivano dai seed e restano NULL se il codice non matcha il dizionario 2024.
- La chiave naturale `[anno, istituzione, contratto, categoria]` è unica nello snapshot; i mart calcolano medie per comparto/categoria.
