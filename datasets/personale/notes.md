# personale — note

## Fonte

- RGS MEF — Conto Annuale, ZIP annuale `{year}Tutto.zip` (portale `https://contoannuale.rgs.mef.gov.it/web/sicosito/download`), estratto in `_local/seed/dati/{year}/` da `scripts/extract_dati.py`; file `../../_local/seed/dati/{year}/ETA_{year}.CSV`; copertura 2011-2024. personale per fascia di età: una riga per anno × ente × contratto × categoria × qualifica × fascia × `tipo_rilevazione`; `tipo_rilevazione` è `ETA`, misure `uomini` e `donne`.

## Struttura

- Clean: 3251711 righe su 14 partizioni annuali, 24 colonne (`anno`, `istituzione`, `contratto`, `categoria`, `qualifica`, `fascia`, `uomini`, `donne`, `tipo_rilevazione`, `codi_tipo_istituzione`, `desc_tipo_istituzione`, `codi_istituzione`, `desc_istituzione`, `codi_fiscale`, `codi_comparto`, `desc_comparto`, `codi_aggregato`, `desc_aggregato`, `desc_contratto`, `codi_macrocategoria`, `desc_macrocategoria`, `desc_categoria`, `desc_qualifica`, `occorrenza`).
- Mart: `personale_eta_comparti` (999 righe, 8 colonne), `personale_eta_italia` (168 righe, 7 colonne), `mart_sintesi` (84 righe, 8 colonne), `mart_trend` (6 righe, 9 colonne).

## Grano e chiave

- Clean: chiave `[anno, istituzione, contratto, categoria, qualifica, fascia, tipo_rilevazione, occorrenza]` unica; `not_null`: `[anno, istituzione, contratto, qualifica]`; `min_rows`: 1000.
  - `personale_eta_comparti`: chiave `[anno, codi_comparto, tipo_rilevazione, fascia]`, `not_null`: `[anno, codi_comparto, tipo_rilevazione, fascia]`, `min_rows`: 10.
  - `personale_eta_italia`: chiave `[anno, fascia]`, `not_null`: `[anno, fascia]`, `min_rows`: 10.
  - `mart_sintesi`: chiave `[anno, codi_comparto]`, `not_null`: `[anno, codi_comparto]`, `min_rows`: 5.
  - `mart_trend`: chiave `[codi_comparto]`, `not_null`: `[codi_comparto]`, `min_rows`: 5.

## Qualità

- Null nel clean: `desc_aggregato` 1671, `desc_qualifica` 2431204, `codi_tipo_istituzione` 226474, `desc_tipo_istituzione` 226474, `codi_istituzione` 226474, `codi_aggregato` 1671, `desc_contratto` 1671, `codi_fiscale` 226474, `codi_macrocategoria` 2431204, `desc_categoria` 2431204, `desc_istituzione` 226474, `codi_comparto` 1671, `desc_comparto` 1671, `desc_macrocategoria` 2431204.

## Cautele

- Il clean fa left join con le anagrafiche di supporto 2024 (enti, comparti, qualifiche/voci): per gli anni storici le descrizioni di qualifica/voce possono restare NULL per codici non presenti nel dizionario 2024 (fenomeno noto, non un errore).
- Anno dinamico `{year}` e date/formati eterogenei 2014-2016 (schema pre-2017) gestiti da `scripts/extract_dati.py`; il 2013 è già schema moderno.
- Numeri in formato italiano convertiti con `normalize_italian_number()`; le descrizioni anagrafiche arrivano dai seed e restano NULL se il codice non matcha il dizionario 2024.
- Chiave con `occorrenza`; La fonte può ripetere la stessa combinazione dimensionale (granularità dichiarata >99,8% unica): `occorrenza` assegna un numero progressivo per dimensione (partizione sulle dimensioni, ordine per misure) e completa la chiave. I mart aggregano tutte le righe come prima.
