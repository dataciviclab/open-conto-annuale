# ca_anag_titoli_studio_seed — note

## Fonte

- Anagrafica di supporto `../../anagrafica/_data/Titoli_Studio.CSV` (CSV locale, delimitatore `;`), dizionario fisso 2024 del Conto Annuale RGS; una riga per anno e chiave naturale indicata sotto. anagrafica titoli di studio (`anagrafica/_data/Titoli_Studio.CSV`): una riga per anno × codice titolo; dizionario di supporto 2024.

## Struttura

- Clean: 6 righe su 1 partizioni annuali, 3 colonne (`anno`, `codi_titolo`, `desc_titolo`).
- Mart: `ca_anag_titoli_studio_seed` (6 righe, 3 colonne).

## Grano e chiave

- Clean: chiave `[anno, codi_titolo]` unica; `not_null`: `[anno, codi_titolo]`; `min_rows`: 5.
  - `ca_anag_titoli_studio_seed`: chiave `[anno, codi_titolo]`, `not_null`: `[anno, codi_titolo]`, `min_rows`: 5.

## Qualità

- Null nel clean: nessuno.
- Nessun NULL in clean e mart nello snapshot.

## Cautele

