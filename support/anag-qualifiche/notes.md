# ca_anag_qualifiche_seed — note

## Fonte

- Anagrafica di supporto `../../anagrafica/_data/ContrattoMacroCCategQualif.CSV` (CSV locale, delimitatore `;`), dizionario fisso 2024 del Conto Annuale RGS; una riga per anno e chiave naturale indicata sotto. anagrafica qualifiche (`anagrafica/_data/ContrattoMacroCCategQualif.CSV`): una riga per anno × contratto × categoria × qualifica, con macrocategoria/descrizioni; dizionario di supporto 2024.

## Struttura

- Clean: 1465 righe su 1 partizioni annuali, 8 colonne (`anno`, `codi_contratto`, `codi_macrocategoria`, `desc_macrocategoria`, `codi_categoria`, `desc_categoria`, `codi_qualifica`, `desc_qualifica`).
- Mart: `ca_anag_qualifiche_seed` (1465 righe, 8 colonne).

## Grano e chiave

- Clean: chiave `[anno, codi_contratto, codi_categoria, codi_qualifica]` unica; `not_null`: `[anno, codi_contratto, codi_categoria]`; `min_rows`: 5.
  - `ca_anag_qualifiche_seed`: chiave `[anno, codi_contratto, codi_categoria, codi_qualifica]`, `not_null`: `[anno, codi_contratto, codi_categoria]`, `min_rows`: 5.

## Qualità

- Null nel clean: `desc_qualifica` 2, `codi_qualifica` 2.
- Null in `ca_anag_qualifiche_seed`: `desc_qualifica` 2, `codi_qualifica` 2.

## Cautele

- La qualifica è specifica del contratto: la chiave include `codi_contratto`, `codi_categoria`, `codi_qualifica`.
- Componenti nullable della chiave: clean: `codi_qualifica` 2; `ca_anag_qualifiche_seed`: `codi_qualifica` 2. L'unicità resta verificata (DuckDB raggruppa i NULL), ma `not_null` copre solo le colonne sempre valorizzate: i consumer che assumono una PK tutta non-null devono gestire questi NULL.
