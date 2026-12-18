# ca_anag_voci_fua_seed — note

## Fonte

- Anagrafica di supporto `../../anagrafica/_data/Voci_Spesa_FUA.CSV` (CSV locale, delimitatore `;`), dizionario fisso 2024 del Conto Annuale RGS; una riga per anno e chiave naturale indicata sotto. anagrafica voci di spesa FUA (`anagrafica/_data/Voci_Spesa_FUA.CSV`): una riga per anno × contratto × tipo voce spesa × codice voce spesa; dizionario di supporto 2024.

## Struttura

- Clean: 1485 righe su 1 partizioni annuali, 7 colonne (`anno`, `codi_contratto`, `codi_tipo_voce_spesa`, `tipo_voce_spesa`, `codi_voce_spesa`, `desc_voce_spesa`, `flag_segno`).
- Mart: `ca_anag_voci_fua_seed` (1485 righe, 7 colonne).

## Grano e chiave

- Clean: chiave `[anno, codi_contratto, codi_tipo_voce_spesa, codi_voce_spesa]` unica; `not_null`: `[anno, codi_contratto, codi_tipo_voce_spesa, codi_voce_spesa]`; `min_rows`: 5.
  - `ca_anag_voci_fua_seed`: chiave `[anno, codi_contratto, codi_tipo_voce_spesa, codi_voce_spesa]`, `not_null`: `[anno, codi_contratto, codi_tipo_voce_spesa, codi_voce_spesa]`, `min_rows`: 5.

## Qualità

- Null nel clean: nessuno.
- Nessun NULL in clean e mart nello snapshot.

## Cautele

- La stessa voce di spesa può esistere per tipo `F` (finanziaria) e `U` (utilizzo): la chiave include `codi_tipo_voce_spesa`.
