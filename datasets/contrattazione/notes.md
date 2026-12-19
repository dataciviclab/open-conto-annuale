# contrattazione — note

## Fonte

- RGS MEF — Conto Annuale, ZIP annuale `{year}Tutto.zip` (portale `https://contoannuale.rgs.mef.gov.it/web/sicosito/download`), estratto in `_local/seed/dati/{year}/` da `scripts/extract_dati.py`; file `../../_local/seed/dati/{year}/CONTRATTAZIONE_INTEGRATIVA_{year}.CSV`; copertura 2011-2024. contrattazione integrativa: una riga per anno × ente × contratto × macrocategoria × tipo_voce_spesa × natura × fondo × voce_spesa_fua; misura `importo`. La tabella CONTRATTAZIONE_INTEGRATIVA non esiste negli anni più vecchi (fuori copertura 2011-2024).

## Struttura

- Clean: 2190729 righe su 14 partizioni annuali, 15 colonne (`anno`, `istituzione`, `contratto`, `macrocategoria`, `tipo_voce_spesa`, `natura`, `fondo`, `voce_spesa_fua`, `importo`, `codi_tipo_istituzione`, `codi_istituzione`, `desc_istituzione`, `codi_comparto`, `desc_comparto`, `occorrenza`).
- Mart: `contrattazione_comparti` (84 righe, 5 colonne), `mart_sintesi` (84 righe, 5 colonne), `mart_trend` (6 righe, 9 colonne).

## Grano e chiave

- Clean: chiave `[anno, istituzione, contratto, macrocategoria, tipo_voce_spesa, natura, fondo, voce_spesa_fua, occorrenza]` unica; `not_null`: `[anno, istituzione, importo]`; `min_rows`: 1000.
  - `contrattazione_comparti`: chiave `[anno, codi_comparto]`, `not_null`: `[anno, codi_comparto]`, `min_rows`: 5.
  - `mart_sintesi`: chiave `[anno, codi_comparto]`, `not_null`: `[anno, codi_comparto]`, `min_rows`: 5.
  - `mart_trend`: chiave `[codi_comparto]`, `not_null`: `[codi_comparto]`, `min_rows`: 5.

## Qualità

- Null nel clean: `codi_tipo_istituzione` 110424, `codi_istituzione` 110424, `desc_istituzione` 110424, `codi_comparto` 117, `desc_comparto` 117.

## Cautele

- Il clean fa left join con le anagrafiche di supporto 2024 (enti, comparti, qualifiche/voci): per gli anni storici le descrizioni di qualifica/voce possono restare NULL per codici non presenti nel dizionario 2024 (fenomeno noto, non un errore).
- Anno dinamico `{year}` e date/formati eterogenei 2014-2016 (schema pre-2017) gestiti da `scripts/extract_dati.py`; il 2013 è già schema moderno.
- Numeri in formato italiano convertiti con `normalize_italian_number()`; le descrizioni anagrafiche arrivano dai seed e restano NULL se il codice non matcha il dizionario 2024.
- Chiave con `occorrenza`; La fonte può ripetere la stessa combinazione dimensionale (granularità dichiarata >99,8% unica): `occorrenza` assegna un numero progressivo per dimensione (partizione sulle dimensioni, ordine per misure) e completa la chiave. I mart aggregano tutte le righe come prima.
