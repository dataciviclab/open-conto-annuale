# ca_anag_fondi_seed — note

## Fonte

- Anagrafica di supporto `../../anagrafica/_data/Natura_Fondo.CSV` (CSV locale, delimitatore `;`), dizionario fisso 2024 del Conto Annuale RGS; una riga per anno e chiave naturale indicata sotto. anagrafica fondi di contrattazione (`anagrafica/_data/Natura_Fondo.CSV`): una riga per anno × contratto × macrocategoria × fondo × natura × tipo voce spesa; dizionario di supporto 2024.

## Struttura

- Clean: 304 righe su 1 partizioni annuali, 9 colonne (`anno`, `codi_contratto`, `codi_macrocategoria`, `codi_fondo`, `desc_fondo`, `codi_natura`, `desc_natura`, `codi_tipo_voce_spesa`, `tipo_voce_spesa`).
- Mart: `ca_anag_fondi_seed` (304 righe, 9 colonne).

## Grano e chiave

- Clean: chiave `[anno, codi_contratto, codi_macrocategoria, codi_fondo, codi_natura, codi_tipo_voce_spesa]` unica; `not_null`: `[anno, codi_contratto, codi_macrocategoria, codi_fondo, codi_natura, codi_tipo_voce_spesa]`; `min_rows`: 5.
  - `ca_anag_fondi_seed`: chiave `[anno, codi_contratto, codi_macrocategoria, codi_fondo, codi_natura, codi_tipo_voce_spesa]`, `not_null`: `[anno, codi_contratto, codi_macrocategoria, codi_fondo, codi_natura, codi_tipo_voce_spesa]`, `min_rows`: 5.

## Qualità

- Null nel clean: nessuno.
- Nessun NULL in clean e mart nello snapshot.

## Cautele

- La chiave include `codi_macrocategoria` e `codi_tipo_voce_spesa`: senza di essi la stessa combinazione contratto/fondo/natura si ripete.
