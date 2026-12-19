# titoli_studio — note

## Fonte

- RGS MEF — Conto Annuale, ZIP annuale `{year}Tutto.zip` (portale `https://contoannuale.rgs.mef.gov.it/web/sicosito/download`), estratto in `_local/seed/dati/{year}/` da `scripts/extract_dati.py`; file `../../_local/seed/dati/{year}/TITOLI_STUDIO_DATI_{year}.CSV`; copertura 2011-2024. titoli di studio del personale: una riga per anno × ente × contratto × categoria × qualifica × titolo_studio; misure `uomini` e `donne`.

## Struttura

- Clean: 2060521 righe su 14 partizioni annuali, 22 colonne (`anno`, `istituzione`, `contratto`, `categoria`, `qualifica`, `titolo_studio`, `uomini`, `donne`, `codi_tipo_istituzione`, `desc_tipo_istituzione`, `codi_istituzione`, `desc_istituzione`, `codi_fiscale`, `codi_comparto`, `desc_comparto`, `codi_aggregato`, `desc_aggregato`, `desc_contratto`, `codi_macrocategoria`, `desc_macrocategoria`, `desc_categoria`, `desc_qualifica`).
- Mart: `titoli_studio_comparti` (504 righe, 7 colonne), `mart_sintesi` (84 righe, 8 colonne), `mart_trend` (6 righe, 9 colonne).

## Grano e chiave

- Clean: chiave `[anno, istituzione, contratto, categoria, qualifica, titolo_studio, uomini, donne]` unica; `not_null`: `[anno, istituzione, titolo_studio]`; `min_rows`: 1000.
  - `titoli_studio_comparti`: chiave `[anno, codi_comparto, titolo_studio]`, `not_null`: `[anno, codi_comparto, titolo_studio]`, `min_rows`: 10.
  - `mart_sintesi`: chiave `[anno, codi_comparto]`, `not_null`: `[anno, codi_comparto]`, `min_rows`: 5.
  - `mart_trend`: chiave `[codi_comparto]`, `not_null`: `[codi_comparto]`, `min_rows`: 5.

## Qualità

- Null nel clean: `desc_istituzione` 123238, `codi_istituzione` 123238, `codi_aggregato` 830, `desc_contratto` 830, `codi_fiscale` 123238, `codi_macrocategoria` 1631992, `desc_categoria` 1631992, `desc_macrocategoria` 1631992, `codi_comparto` 830, `desc_comparto` 830, `desc_aggregato` 830, `desc_qualifica` 1631992, `codi_tipo_istituzione` 123238, `desc_tipo_istituzione` 123238.

## Cautele

- Il clean fa left join con le anagrafiche di supporto 2024 (enti, comparti, qualifiche/voci): per gli anni storici le descrizioni di qualifica/voce possono restare NULL per codici non presenti nel dizionario 2024 (fenomeno noto, non un errore).
- Anno dinamico `{year}` e date/formati eterogenei 2014-2016 (schema pre-2017) gestiti da `scripts/extract_dati.py`; il 2013 è già schema moderno.
- Numeri in formato italiano convertiti con `normalize_italian_number()`; le descrizioni anagrafiche arrivano dai seed e restano NULL se il codice non matcha il dizionario 2024.
- La chiave include anche le misure perché la fonte contiene più righe con le stesse dimensioni e valori diversi; non ci sono righe duplicate identiche nello snapshot.
