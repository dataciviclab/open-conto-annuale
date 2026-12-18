# ca_anag_comparti_seed — note

## Fonte

- Anagrafica di supporto `../../anagrafica/_data/CompartoContratto.CSV` (CSV locale, delimitatore `;`), dizionario fisso 2024 del Conto Annuale RGS; una riga per anno e chiave naturale indicata sotto. anagrafica comparti e contratti (`anagrafica/_data/CompartoContratto.CSV`): una riga per anno × contratto; dizionario di supporto 2024.

## Struttura

- Clean: 47 righe su 1 partizioni annuali, 7 colonne (`anno`, `codi_comparto`, `desc_comparto`, `codi_aggregato`, `desc_aggregato`, `codi_contratto`, `desc_contratto`).
- Mart: `ca_anag_comparti_seed` (47 righe, 7 colonne).

## Grano e chiave

- Clean: chiave `[anno, codi_contratto]` unica; `not_null`: `[anno, codi_contratto]`; `min_rows`: 5.
  - `ca_anag_comparti_seed`: chiave `[anno, codi_contratto]`, `not_null`: `[anno, codi_contratto]`, `min_rows`: 5.

## Qualità

- Null nel clean: nessuno.
- Nessun NULL in clean e mart nello snapshot.

## Cautele

- `codi_comparto` raggruppa più contratti: la chiave è `codi_contratto`; usare `codi_comparto`/`desc_comparto` per aggregare.
