# assenze — note

## Fonte

- RGS MEF — Conto Annuale, ZIP annuale `{year}Tutto.zip` (portale `https://contoannuale.rgs.mef.gov.it/web/sicosito/download`), estratto in `_local/seed/dati/{year}/` da `scripts/extract_dati.py`; file `../../_local/seed/dati/{year}/ASSENZE_{year}.CSV`; copertura 2011-2024. assenze per causale: una riga per anno × ente × contratto × categoria × qualifica × causale; misure `assenze_uomini` e `assenze_donne`; dettagli causale (`tipo_causale`, `descrizione_causale`) dal seed anag-causali.

## Struttura

- Clean: 4338580 righe su 14 partizioni annuali, 26 colonne (`anno`, `istituzione`, `contratto`, `categoria`, `qualifica`, `causale_assenza`, `assenze_uomini`, `assenze_donne`, `codi_tipo_istituzione`, `desc_tipo_istituzione`, `codi_istituzione`, `desc_istituzione`, `codi_fiscale`, `codi_comparto`, `desc_comparto`, `codi_aggregato`, `desc_aggregato`, `desc_contratto`, `codi_macrocategoria`, `desc_macrocategoria`, `desc_categoria`, `desc_qualifica`, `codice_tipo_causale`, `tipo_causale`, `descrizione_causale`, `occorrenza`).
- Mart: `assenze_comparti` (21431 righe, 13 colonne), `mart_sintesi` (84 righe, 8 colonne), `mart_trend` (6 righe, 9 colonne).

## Grano e chiave

- Clean: chiave `[anno, istituzione, contratto, categoria, qualifica, causale_assenza, occorrenza]` unica; `not_null`: `[anno, istituzione, contratto, causale_assenza]`; `min_rows`: 1000.
  - `assenze_comparti`: chiave `[anno, codi_comparto, codi_macrocategoria, codi_tipo_istituzione, causale_assenza]`, `not_null`: `[anno, codi_comparto, causale_assenza]`, `min_rows`: 10.
  - `mart_sintesi`: chiave `[anno, codi_comparto]`, `not_null`: `[anno, codi_comparto]`, `min_rows`: 5.
  - `mart_trend`: chiave `[codi_comparto]`, `not_null`: `[codi_comparto]`, `min_rows`: 5.

## Qualità

- Null nel clean: `desc_istituzione` 291267, `descrizione_causale` 898770, `codi_comparto` 2099, `desc_comparto` 2099, `codi_tipo_istituzione` 291267, `desc_tipo_istituzione` 291267, `tipo_causale` 898770, `desc_aggregato` 2099, `desc_qualifica` 3362686, `desc_macrocategoria` 3362686, `codi_istituzione` 291267, `codi_aggregato` 2099, `desc_contratto` 2099, `codice_tipo_causale` 898770, `codi_fiscale` 291267, `codi_macrocategoria` 3362686, `desc_categoria` 3362686.
- Null in `assenze_comparti`: `desc_macrocategoria` 4940, `descrizione_causale` 3159, `codi_macrocategoria` 4940, `codi_tipo_istituzione` 1519, `tipo_causale` 3159.

## Cautele

- Il clean fa left join con le anagrafiche di supporto 2024 (enti, comparti, qualifiche/voci): per gli anni storici le descrizioni di qualifica/voce possono restare NULL per codici non presenti nel dizionario 2024 (fenomeno noto, non un errore).
- Anno dinamico `{year}` e date/formati eterogenei 2014-2016 (schema pre-2017) gestiti da `scripts/extract_dati.py`; il 2013 è già schema moderno.
- Numeri in formato italiano convertiti con `normalize_italian_number()`; le descrizioni anagrafiche arrivano dai seed e restano NULL se il codice non matcha il dizionario 2024.
- Chiave con `occorrenza`; La fonte può ripetere la stessa combinazione dimensionale (granularità dichiarata >99,8% unica): `occorrenza` assegna un numero progressivo per dimensione (partizione sulle dimensioni, ordine per misure) e completa la chiave. I mart aggregano tutte le righe come prima.
- Componenti nullable della chiave: `assenze_comparti`: `codi_macrocategoria` 4940, `codi_tipo_istituzione` 1519. L'unicità resta verificata (DuckDB raggruppa i NULL), ma `not_null` copre solo le colonne sempre valorizzate: i consumer che assumono una PK tutta non-null devono gestire questi NULL.
