# passaggi — note

## Fonte

- RGS MEF — Conto Annuale, ZIP annuale `{year}Tutto.zip` (portale `https://contoannuale.rgs.mef.gov.it/web/sicosito/download`), estratto in `_local/seed/dati/{year}/` da `scripts/extract_dati.py`; file `../../_local/seed/dati/{year}/PASSAGGI_QUALIFICA_{year}.CSV`; copertura 2011-2024. passaggi di qualifica: una riga per anno × ente × contratto × categoria/qualifica di partenza × categoria/qualifica di arrivo × tipo_passaggio; misura `numero_passaggi`.

## Struttura

- Clean: 216488 righe su 14 partizioni annuali, 20 colonne (`anno`, `istituzione`, `contratto`, `numero_passaggi`, `categoria_partenza`, `qualifica_partenza`, `categoria_arrivo`, `qualifica_arrivo`, `tipo_passaggio`, `codi_tipo_istituzione`, `desc_tipo_istituzione`, `codi_istituzione`, `desc_istituzione`, `codi_fiscale`, `codi_comparto`, `desc_comparto`, `codi_aggregato`, `desc_aggregato`, `desc_contratto`, `occorrenza`).
- Mart: `passaggi_comparti` (84 righe, 5 colonne), `mart_sintesi` (84 righe, 5 colonne), `mart_trend` (6 righe, 9 colonne).

## Grano e chiave

- Clean: chiave `[anno, istituzione, contratto, categoria_partenza, qualifica_partenza, categoria_arrivo, qualifica_arrivo, tipo_passaggio, occorrenza]` unica; `not_null`: `[anno, istituzione, numero_passaggi]`; `min_rows`: 100.
  - `passaggi_comparti`: chiave `[anno, codi_comparto]`, `not_null`: `[anno, codi_comparto]`, `min_rows`: 5.
  - `mart_sintesi`: chiave `[anno, codi_comparto]`, `not_null`: `[anno, codi_comparto]`, `min_rows`: 5.
  - `mart_trend`: chiave `[codi_comparto]`, `not_null`: `[codi_comparto]`, `min_rows`: 5.

## Qualità

- Null nel clean: `desc_istituzione` 9320, `desc_aggregato` 223, `codi_fiscale` 9320, `categoria_arrivo` 14618, `codi_istituzione` 9320, `codi_aggregato` 223, `desc_contratto` 223, `codi_tipo_istituzione` 9320, `desc_tipo_istituzione` 9320, `categoria_partenza` 14468, `codi_comparto` 223, `desc_comparto` 223.

## Cautele

- Il clean fa left join con le anagrafiche di supporto 2024 (enti, comparti, qualifiche/voci): per gli anni storici le descrizioni di qualifica/voce possono restare NULL per codici non presenti nel dizionario 2024 (fenomeno noto, non un errore).
- Anno dinamico `{year}` e date/formati eterogenei 2014-2016 (schema pre-2017) gestiti da `scripts/extract_dati.py`; il 2013 è già schema moderno.
- Numeri in formato italiano convertiti con `normalize_italian_number()`; le descrizioni anagrafiche arrivano dai seed e restano NULL se il codice non matcha il dizionario 2024.
- Chiave con `occorrenza`; La fonte può ripetere la stessa combinazione dimensionale (granularità dichiarata >99,8% unica): `occorrenza` assegna un numero progressivo per dimensione (partizione sulle dimensioni, ordine per misure) e completa la chiave. I mart aggregano tutte le righe come prima.
- Le qualifiche di partenza/arrivo sono codici della fonte; il join alle descrizioni qualifica non è applicato nel clean.
- Componenti nullable della chiave: clean: `categoria_partenza` 14468, `categoria_arrivo` 14618. L'unicità resta verificata (DuckDB raggruppa i NULL), ma `not_null` copre solo le colonne sempre valorizzate: i consumer che assumono una PK tutta non-null devono gestire questi NULL.
