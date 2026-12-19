# costo_lavoro — note

## Fonte

- RGS MEF — Conto Annuale, ZIP annuale `{year}Tutto.zip` (portale `https://contoannuale.rgs.mef.gov.it/web/sicosito/download`), estratto in `_local/seed/dati/{year}/` da `scripts/extract_dati.py`; file `../../_local/seed/dati/{year}/COSTO_LAVORO_{year}.CSV`; copertura 2011-2024. costo del lavoro per voce: una riga per anno × ente × contratto × voce_spesa; misura `totale_spesa` (euro); descrizione del tipo voce dal seed voci-spesa.

## Struttura

- Clean: 3418374 righe su 14 partizioni annuali, 18 colonne (`anno`, `istituzione`, `contratto`, `voce_spesa`, `totale_spesa`, `codi_tipo_istituzione`, `desc_tipo_istituzione`, `codi_istituzione`, `desc_istituzione`, `codi_fiscale`, `codi_comparto`, `desc_comparto`, `codi_aggregato`, `desc_aggregato`, `desc_contratto`, `codi_tipo_voce_spesa`, `desc_voce_spesa`, `flag_segno`).
- Mart: `costo_lavoro_comparti` (43069 righe, 9 colonne), `mart_sintesi` (84 righe, 6 colonne), `mart_trend` (6 righe, 9 colonne).

## Grano e chiave

- Clean: chiave `[anno, istituzione, contratto, voce_spesa]` unica; `not_null`: `[anno, istituzione, voce_spesa]`; `min_rows`: 1000.
  - `costo_lavoro_comparti`: chiave `[anno, codi_comparto, codi_tipo_istituzione, voce_spesa, codi_tipo_voce_spesa]`, `not_null`: `[anno, codi_comparto, voce_spesa]`, `min_rows`: 10.
  - `mart_sintesi`: chiave `[anno, codi_comparto]`, `not_null`: `[anno, codi_comparto]`, `min_rows`: 5.
  - `mart_trend`: chiave `[codi_comparto]`, `not_null`: `[codi_comparto]`, `min_rows`: 5.

## Qualità

- Null nel clean: `desc_istituzione` 149422, `codi_comparto` 754, `desc_comparto` 754, `desc_aggregato` 754, `codi_tipo_voce_spesa` 188352, `desc_voce_spesa` 188352, `codi_fiscale` 149422, `flag_segno` 188352, `codi_tipo_istituzione` 149422, `desc_tipo_istituzione` 149422, `codi_istituzione` 149422, `codi_aggregato` 754, `desc_contratto` 754.
- Null in `costo_lavoro_comparti`: `desc_voce_spesa` 2677, `codi_tipo_voce_spesa` 2677, `codi_tipo_istituzione` 2968.

## Cautele

- Il clean fa left join con le anagrafiche di supporto 2024 (enti, comparti, qualifiche/voci): per gli anni storici le descrizioni di qualifica/voce possono restare NULL per codici non presenti nel dizionario 2024 (fenomeno noto, non un errore).
- Anno dinamico `{year}` e date/formati eterogenei 2014-2016 (schema pre-2017) gestiti da `scripts/extract_dati.py`; il 2013 è già schema moderno.
- Numeri in formato italiano convertiti con `normalize_italian_number()`; le descrizioni anagrafiche arrivano dai seed e restano NULL se il codice non matcha il dizionario 2024.
- La chiave naturale `[anno, istituzione, contratto, voce_spesa]` è unica nello snapshot; `mart_sintesi` espone `tot_spesa_milioni`.
- Componenti nullable della chiave: `costo_lavoro_comparti`: `codi_tipo_istituzione` 2968, `codi_tipo_voce_spesa` 2677. L'unicità resta verificata (DuckDB raggruppa i NULL), ma `not_null` copre solo le colonne sempre valorizzate: i consumer che assumono una PK tutta non-null devono gestire questi NULL.
