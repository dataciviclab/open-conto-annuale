# flessibili — note

## Fonte

- RGS MEF — Conto Annuale, ZIP annuale `{year}Tutto.zip` (portale `https://contoannuale.rgs.mef.gov.it/web/sicosito/download`), estratto in `_local/seed/dati/{year}/` da `scripts/extract_dati.py`; file `../../_local/seed/dati/{year}/LAVORO_FLESSIBILE_{year}.CSV`; copertura 2011-2024. lavoro flessibile: una riga per anno × ente × contratto × macrocategoria × categoria; misure `td_u/d` (tempo determinato), `fl_u/d` (formazione lavoro), `int_u/d` (interinale), `lsu_u/d` (lavoro socialmente utile).

## Struttura

- Clean: 168816 righe su 14 partizioni annuali, 18 colonne (`anno`, `istituzione`, `contratto`, `macrocategoria`, `categoria`, `td_u`, `td_d`, `fl_u`, `fl_d`, `int_u`, `int_d`, `lsu_u`, `lsu_d`, `codi_tipo_istituzione`, `codi_istituzione`, `desc_istituzione`, `codi_comparto`, `desc_comparto`).
- Mart: `flessibili_comparti` (84 righe, 12 colonne), `mart_sintesi` (84 righe, 10 colonne), `mart_trend` (6 righe, 9 colonne).

## Grano e chiave

- Clean: chiave `[anno, istituzione, contratto, macrocategoria, categoria, td_u, td_d, fl_u, fl_d, int_u, int_d, lsu_u, lsu_d]` unica; `not_null`: `[anno, istituzione, contratto]`; `min_rows`: 100.
  - `flessibili_comparti`: chiave `[anno, codi_comparto]`, `not_null`: `[anno, codi_comparto]`, `min_rows`: 5.
  - `mart_sintesi`: chiave `[anno, codi_comparto]`, `not_null`: `[anno, codi_comparto]`, `min_rows`: 5.
  - `mart_trend`: chiave `[codi_comparto]`, `not_null`: `[codi_comparto]`, `min_rows`: 5.

## Qualità

- Null nel clean: `desc_istituzione` 9918, `codi_comparto` 41, `desc_comparto` 41, `codi_tipo_istituzione` 9918, `codi_istituzione` 9918.

## Cautele

- Il clean fa left join con le anagrafiche di supporto 2024 (enti, comparti, qualifiche/voci): per gli anni storici le descrizioni di qualifica/voce possono restare NULL per codici non presenti nel dizionario 2024 (fenomeno noto, non un errore).
- Anno dinamico `{year}` e date/formati eterogenei 2014-2016 (schema pre-2017) gestiti da `scripts/extract_dati.py`; il 2013 è già schema moderno.
- Numeri in formato italiano convertiti con `normalize_italian_number()`; le descrizioni anagrafiche arrivano dai seed e restano NULL se il codice non matcha il dizionario 2024.
- La chiave include anche le misure perché la fonte contiene più righe con le stesse dimensioni e valori diversi; non ci sono righe duplicate identiche nello snapshot.
- La fonte ha il refuso `PERSONALE_TEMPO_PIEDO_DONNE` gestito da `extract_dati.py`.
