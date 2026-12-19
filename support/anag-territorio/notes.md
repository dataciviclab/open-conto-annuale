# ca_anag_territorio_seed — note

## Fonte

- Anagrafica di supporto `../../anagrafica/_data/RegioneProvinciaCatasto.CSV` (CSV locale, delimitatore `;`), dizionario fisso 2024 del Conto Annuale RGS; una riga per anno e chiave naturale indicata sotto. anagrafica territorio (`anagrafica/_data/RegioneProvinciaCatasto.CSV`): una riga per anno × codice catastale; mapping esplicito dei 21 codici regione BDAP (`Rxxxxx`) al codice ISTAT a 2 cifre (`codice_regione_istat`).

## Struttura

- Clean: 7892 righe su 1 partizioni annuali, 8 colonne (`anno`, `codi_catastale`, `desc_codice_catastale`, `codi_provincia`, `desc_provincia`, `codi_regione`, `desc_regione`, `codice_regione_istat`).
- Mart: `ca_anag_territorio_seed` (7892 righe, 8 colonne).

## Grano e chiave

- Clean: chiave `[anno, codi_catastale]` unica; `not_null`: `[anno, codi_catastale]`; `min_rows`: 5.
  - `ca_anag_territorio_seed`: chiave `[anno, codi_catastale]`, `not_null`: `[anno, codi_catastale]`, `min_rows`: 5.

## Qualità

- Null nel clean: nessuno.
- Nessun NULL in clean e mart nello snapshot.

## Cautele

- Il clean usa `SELECT DISTINCT`: 9 righe duplicate identiche (7.901 → 7.892) sono state rimosse; PA Bolzano e PA Trento mappano entrambe su `04` Trentino-Alto Adige.
