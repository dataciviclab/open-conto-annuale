# comandati — note

## Fonte

- RGS MEF — Conto Annuale, ZIP annuale `{year}Tutto.zip` (portale `https://contoannuale.rgs.mef.gov.it/web/sicosito/download`), estratto in `_local/seed/dati/{year}/` da `scripts/extract_dati.py`; file `../../_local/seed/dati/{year}/COMANDATI_FUORI_RUOLO_ESONERI_{year}.CSV`; copertura 2011-2024. comandati, distaccati e fuori ruolo: una riga per anno × ente × contratto × categoria × qualifica; misure `comand_dist_u/d`, `fuori_ruolo_u/d`; la fonte ha il refuso `DOMME` per donne gestito nel clean.

## Struttura

- Clean: 265137 righe su 14 partizioni annuali, 15 colonne (`anno`, `istituzione`, `contratto`, `categoria`, `qualifica`, `comand_dist_u`, `comand_dist_d`, `fuori_ruolo_u`, `fuori_ruolo_d`, `codi_tipo_istituzione`, `codi_istituzione`, `desc_istituzione`, `codi_comparto`, `desc_comparto`, `occorrenza`).
- Mart: `comandati_comparti` (84 righe, 8 colonne), `mart_sintesi` (84 righe, 8 colonne), `mart_trend` (6 righe, 9 colonne).

## Grano e chiave

- Clean: chiave `[anno, istituzione, contratto, categoria, qualifica, occorrenza]` unica; `not_null`: `[anno, istituzione, contratto]`; `min_rows`: 100.
  - `comandati_comparti`: chiave `[anno, codi_comparto]`, `not_null`: `[anno, codi_comparto]`, `min_rows`: 5.
  - `mart_sintesi`: chiave `[anno, codi_comparto]`, `not_null`: `[anno, codi_comparto]`, `min_rows`: 5.
  - `mart_trend`: chiave `[codi_comparto]`, `not_null`: `[codi_comparto]`, `min_rows`: 5.

## Qualità

- Null nel clean: `desc_istituzione` 16755, `codi_comparto` 178, `desc_comparto` 178, `codi_tipo_istituzione` 16755, `codi_istituzione` 16755.

## Cautele

- Il clean fa left join con le anagrafiche di supporto 2024 (enti, comparti, qualifiche/voci): per gli anni storici le descrizioni di qualifica/voce possono restare NULL per codici non presenti nel dizionario 2024 (fenomeno noto, non un errore).
- Anno dinamico `{year}` e date/formati eterogenei 2014-2016 (schema pre-2017) gestiti da `scripts/extract_dati.py`; il 2013 è già schema moderno.
- Numeri in formato italiano convertiti con `normalize_italian_number()`; le descrizioni anagrafiche arrivano dai seed e restano NULL se il codice non matcha il dizionario 2024.
- Chiave con `occorrenza`; La fonte può ripetere la stessa combinazione dimensionale (granularità dichiarata >99,8% unica): `occorrenza` assegna un numero progressivo per dimensione (partizione sulle dimensioni, ordine per misure) e completa la chiave. I mart aggregano tutte le righe come prima.
