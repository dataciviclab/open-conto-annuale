# ca_anag_voci_spesa_seed — note

## Fonte

- Anagrafica di supporto `../../anagrafica/_data/VoceSpesa.CSV` (CSV locale, delimitatore `;`), dizionario fisso 2024 del Conto Annuale RGS; una riga per anno e chiave naturale indicata sotto. anagrafica voci di spesa (`anagrafica/_data/VoceSpesa.CSV`): una riga per anno × tipo voce spesa × codice voce spesa; `voce_spesa` è la chiave composita `tipo||LPAD(codice,3)` usata dai clean.

## Struttura

- Clean: 178 righe su 1 partizioni annuali, 6 colonne (`anno`, `codi_tipo_voce_spesa`, `codi_voce_spesa`, `desc_voce_spesa`, `flag_segno`, `voce_spesa`).
- Mart: `ca_anag_voci_spesa_seed` (178 righe, 6 colonne).

## Grano e chiave

- Clean: chiave `[anno, codi_tipo_voce_spesa, codi_voce_spesa]` unica; `not_null`: `[anno, codi_tipo_voce_spesa, codi_voce_spesa]`; `min_rows`: 5.
  - `ca_anag_voci_spesa_seed`: chiave `[anno, codi_tipo_voce_spesa, codi_voce_spesa]`, `not_null`: `[anno, codi_tipo_voce_spesa, codi_voce_spesa]`, `min_rows`: 5.

## Qualità

- Null nel clean: nessuno.
- Nessun NULL in clean e mart nello snapshot.

## Cautele

- `flag_segno` distingue segno; la chiave naturale è `[anno, codi_tipo_voce_spesa, codi_voce_spesa]`.
