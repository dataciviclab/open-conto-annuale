# distribuzione — note

## Fonte

- RGS MEF — Conto Annuale, ZIP annuale `{year}Tutto.zip` (portale `https://contoannuale.rgs.mef.gov.it/web/sicosito/download`), estratto in `_local/seed/dati/{year}/` da `scripts/extract_dati.py`; file `../../_local/seed/dati/{year}/DISTRIBUZIONE_GEOGRAFICA_COMPARTO_{year}.CSV`; copertura 2011-2024. distribuzione geografica del personale: una riga per anno × regione × ente × contratto × categoria × qualifica; misure `uomini` e `donne`; `regione` è il codice regione della fonte.

## Struttura

- Clean: 1571269 righe su 14 partizioni annuali, 13 colonne (`anno`, `regione`, `istituzione`, `contratto`, `categoria`, `qualifica`, `uomini`, `donne`, `codi_tipo_istituzione`, `codi_istituzione`, `desc_istituzione`, `codi_comparto`, `desc_comparto`).
- Mart: `distribuzione_comparti` (84 righe, 6 colonne), `distribuzione_italia` (1940 righe, 11 colonne), `mart_sintesi` (84 righe, 8 colonne), `mart_trend` (6 righe, 9 colonne).

## Grano e chiave

- Clean: chiave `[anno, regione, istituzione, contratto, categoria, qualifica, uomini, donne]` unica; `not_null`: `[anno, regione, istituzione]`; `min_rows`: 1000.
  - `distribuzione_comparti`: chiave `[anno, codi_comparto]`, `not_null`: `[anno, codi_comparto]`, `min_rows`: 5.
  - `distribuzione_italia`: chiave `[anno, regione, codi_comparto]`, `not_null`: `[anno, regione]`, `min_rows`: 100.
  - `mart_sintesi`: chiave `[anno, codi_comparto]`, `not_null`: `[anno, codi_comparto]`, `min_rows`: 5.
  - `mart_trend`: chiave `[codi_comparto]`, `not_null`: `[codi_comparto]`, `min_rows`: 5.

## Qualità

- Null nel clean: `desc_istituzione` 82094, `codi_tipo_istituzione` 82094, `codi_istituzione` 82094, `codi_comparto` 2425, `desc_comparto` 2425.
- Null in `distribuzione_italia`: `codi_comparto` 124, `desc_comparto` 124.

## Cautele

- Il clean fa left join con le anagrafiche di supporto 2024 (enti, comparti, qualifiche/voci): per gli anni storici le descrizioni di qualifica/voce possono restare NULL per codici non presenti nel dizionario 2024 (fenomeno noto, non un errore).
- Anno dinamico `{year}` e date/formati eterogenei 2014-2016 (schema pre-2017) gestiti da `scripts/extract_dati.py`; il 2013 è già schema moderno.
- Numeri in formato italiano convertiti con `normalize_italian_number()`; le descrizioni anagrafiche arrivano dai seed e restano NULL se il codice non matcha il dizionario 2024.
- La chiave include anche le misure perché la fonte contiene più righe con le stesse dimensioni e valori diversi; non ci sono righe duplicate identiche nello snapshot.
- `mart_distribuzione_italia` aggrega per regione/anno/ente; `codi_regione` è nel mart.
- Componenti nullable della chiave: `distribuzione_italia`: `codi_comparto` 124. L'unicità resta verificata (DuckDB raggruppa i NULL), ma `not_null` copre solo le colonne sempre valorizzate: i consumer che assumono una PK tutta non-null devono gestire questi NULL.
