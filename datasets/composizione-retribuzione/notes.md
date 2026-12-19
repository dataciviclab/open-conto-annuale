# composizione_retribuzione — note

## Fonte

- RGS MEF — Conto Annuale, ZIP annuale `{year}Tutto.zip` (portale `https://contoannuale.rgs.mef.gov.it/web/sicosito/download`), estratto in `_local/seed/dati/{year}/` da `scripts/extract_dati.py`; file `../../_local/seed/dati/{year}/COMPOSIZIONE_RETRIBUZIONE_{year}.CSV`; copertura 2011-2024. composizione della retribuzione per voce di spesa: una riga per anno × ente × contratto × categoria × qualifica × voce_spesa; misura `importo`; `codi_tipo_voce_spesa`/`desc_voce_spesa`/`flag_segno` dal seed voci-spesa.

## Struttura

- Clean: 12847967 righe su 14 partizioni annuali, 25 colonne (`anno`, `istituzione`, `contratto`, `categoria`, `qualifica`, `voce_spesa`, `importo`, `codi_tipo_istituzione`, `desc_tipo_istituzione`, `codi_istituzione`, `desc_istituzione`, `codi_fiscale`, `codi_comparto`, `desc_comparto`, `codi_aggregato`, `desc_aggregato`, `desc_contratto`, `codi_macrocategoria`, `desc_macrocategoria`, `desc_categoria`, `desc_qualifica`, `codi_tipo_voce_spesa`, `desc_voce_spesa`, `flag_segno`, `occorrenza`).
- Mart: `retribuzioni_comparti` (56714 righe, 11 colonne), `retribuzioni_entrate` (3616 righe, 6 colonne), `mart_sintesi` (84 righe, 5 colonne), `mart_trend` (6 righe, 9 colonne).

## Grano e chiave

- Clean: chiave `[anno, istituzione, contratto, categoria, qualifica, voce_spesa, occorrenza]` unica; `not_null`: `[anno, istituzione, contratto, voce_spesa]`; `min_rows`: 1000.
  - `retribuzioni_comparti`: chiave `[anno, codi_comparto, codi_macrocategoria, codi_tipo_istituzione, voce_spesa, codi_tipo_voce_spesa]`, `not_null`: `[anno, codi_comparto, voce_spesa]`, `min_rows`: 10.
  - `retribuzioni_entrate`: chiave `[anno, codi_tipo_voce_spesa, desc_voce_spesa, desc_comparto]`, `not_null`: `[anno, codi_tipo_voce_spesa, desc_voce_spesa]`, `min_rows`: 10.
  - `mart_sintesi`: chiave `[anno, codi_comparto]`, `not_null`: `[anno, codi_comparto]`, `min_rows`: 5.
  - `mart_trend`: chiave `[codi_comparto]`, `not_null`: `[codi_comparto]`, `min_rows`: 5.

## Qualità

- Null nel clean: `desc_istituzione` 719235, `codi_tipo_istituzione` 719235, `desc_tipo_istituzione` 719235, `codi_istituzione` 719235, `codi_aggregato` 5265, `desc_contratto` 5265, `codi_comparto` 5265, `desc_comparto` 5265, `desc_macrocategoria` 9912059, `desc_aggregato` 5265, `desc_qualifica` 9912059, `codi_tipo_voce_spesa` 867460, `desc_voce_spesa` 867460, `codi_fiscale` 719235, `codi_macrocategoria` 9912059, `desc_categoria` 9912059, `flag_segno` 867460.
- Null in `retribuzioni_comparti`: `desc_voce_spesa` 3093, `codi_tipo_voce_spesa` 3093, `desc_macrocategoria` 14098, `codi_tipo_istituzione` 4189, `codi_macrocategoria` 14098.
- Null in `retribuzioni_entrate`: `desc_comparto` 286.

## Cautele

- Il clean fa left join con le anagrafiche di supporto 2024 (enti, comparti, qualifiche/voci): per gli anni storici le descrizioni di qualifica/voce possono restare NULL per codici non presenti nel dizionario 2024 (fenomeno noto, non un errore).
- Anno dinamico `{year}` e date/formati eterogenei 2014-2016 (schema pre-2017) gestiti da `scripts/extract_dati.py`; il 2013 è già schema moderno.
- Numeri in formato italiano convertiti con `normalize_italian_number()`; le descrizioni anagrafiche arrivano dai seed e restano NULL se il codice non matcha il dizionario 2024.
- Chiave con `occorrenza`; La fonte può ripetere la stessa combinazione dimensionale (granularità dichiarata >99,8% unica): `occorrenza` assegna un numero progressivo per dimensione (partizione sulle dimensioni, ordine per misure) e completa la chiave. I mart aggregano tutte le righe come prima.
- `importo` è nell'unità della fonte (euro); gli anni storici possono avere descrizioni voce NULL per mancato match col dizionario 2024.
- Componenti nullable della chiave: `retribuzioni_comparti`: `codi_macrocategoria` 14098, `codi_tipo_istituzione` 4189, `codi_tipo_voce_spesa` 3093; `retribuzioni_entrate`: `desc_comparto` 286. L'unicità resta verificata (DuckDB raggruppa i NULL), ma `not_null` copre solo le colonne sempre valorizzate: i consumer che assumono una PK tutta non-null devono gestire questi NULL.
