# modalita_flessibile — note

## Fonte

- RGS MEF — Conto Annuale, ZIP annuale `{year}Tutto.zip` (portale `https://contoannuale.rgs.mef.gov.it/web/sicosito/download`), estratto in `_local/seed/dati/{year}/` da `scripts/extract_dati.py`; file `../../_local/seed/dati/{year}/MODALITA_LAVORO_FLESSIBILE_{year}.CSV`; copertura 2011-2024. modalità flessibili di lavoro: una riga per anno × ente × contratto × macrocategoria × categoria; misure telelavoro (`tl_u/d`), lavoro agile (`agile_u/d`), coworking (`cowork_u/d`), turnazione (`turn_u/d`).

## Struttura

- Clean: 107379 righe su 14 partizioni annuali, 19 colonne (`anno`, `istituzione`, `contratto`, `macrocategoria`, `categoria`, `tl_u`, `tl_d`, `agile_u`, `agile_d`, `cowork_u`, `cowork_d`, `turn_u`, `turn_d`, `codi_tipo_istituzione`, `codi_istituzione`, `desc_istituzione`, `codi_comparto`, `desc_comparto`, `occorrenza`).
- Mart: `modalita_flessibile_comparti` (70 righe, 12 colonne), `mart_sintesi` (70 righe, 10 colonne), `mart_trend` (5 righe, 9 colonne).

## Grano e chiave

- Clean: chiave `[anno, istituzione, contratto, macrocategoria, categoria, occorrenza]` unica; `not_null`: `[anno, istituzione, contratto]`; `min_rows`: 100.
  - `modalita_flessibile_comparti`: chiave `[anno, codi_comparto]`, `not_null`: `[anno, codi_comparto]`, `min_rows`: 5.
  - `mart_sintesi`: chiave `[anno, codi_comparto]`, `not_null`: `[anno, codi_comparto]`, `min_rows`: 5.
  - `mart_trend`: chiave `[codi_comparto]`, `not_null`: `[codi_comparto]`, `min_rows`: 5.

## Qualità

- Null nel clean: `agile_d` 74296, `codi_tipo_istituzione` 6776, `codi_comparto` 22, `desc_comparto` 22, `cowork_u` 74296, `cowork_d` 74296, `codi_istituzione` 6776, `desc_istituzione` 6776, `agile_u` 74296.
- Null in `modalita_flessibile_comparti`: `tot_agile_u` 50, `tot_agile_d` 50, `tot_cowork_d` 50, `tot_cowork_u` 50.

## Cautele

- Il clean fa left join con le anagrafiche di supporto 2024 (enti, comparti, qualifiche/voci): per gli anni storici le descrizioni di qualifica/voce possono restare NULL per codici non presenti nel dizionario 2024 (fenomeno noto, non un errore).
- Anno dinamico `{year}` e date/formati eterogenei 2014-2016 (schema pre-2017) gestiti da `scripts/extract_dati.py`; il 2013 è già schema moderno.
- Numeri in formato italiano convertiti con `normalize_italian_number()`; le descrizioni anagrafiche arrivano dai seed e restano NULL se il codice non matcha il dizionario 2024.
- Chiave con `occorrenza`; La fonte può ripetere la stessa combinazione dimensionale (granularità dichiarata >99,8% unica): `occorrenza` assegna un numero progressivo per dimensione (partizione sulle dimensioni, ordine per misure) e completa la chiave. I mart aggregano tutte le righe come prima.
- Dal 2020 la rilevazione include il lavoro agile; copertura 2011-2024.
