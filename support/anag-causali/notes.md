# ca_anag_causali_seed — note

## Fonte

- Anagrafica di supporto `../../anagrafica/_data/Causali.CSV` (CSV locale, delimitatore `;`), dizionario fisso 2024 del Conto Annuale RGS; una riga per anno e chiave naturale indicata sotto. anagrafica causali di assenza (`anagrafica/_data/Causali.CSV`): una riga per anno × tipo causale × codice causale; dizionario di supporto 2024.

## Struttura

- Clean: 29 righe su 1 partizioni annuali, 5 colonne (`anno`, `codice_tipo_causale`, `tipo_causale`, `codice_causale`, `descrizione_causale`).
- Mart: `ca_anag_causali_seed` (29 righe, 5 colonne).

## Grano e chiave

- Clean: chiave `[anno, codice_tipo_causale, codice_causale]` unica; `not_null`: `[anno, codice_tipo_causale, codice_causale]`; `min_rows`: 5.
  - `ca_anag_causali_seed`: chiave `[anno, codice_tipo_causale, codice_causale]`, `not_null`: `[anno, codice_tipo_causale, codice_causale]`, `min_rows`: 5.

## Qualità

- Null nel clean: nessuno.
- Nessun NULL in clean e mart nello snapshot.

## Cautele

- `codice_causale` non è unico da solo: la stessa causale (es. 28) esiste per più tipi (`codice_tipo_causale`); la chiave include il tipo.
