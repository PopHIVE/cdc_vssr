# cdc_vssr

Ingests the CDC NCHS **VSRR Provisional Maternal Death Counts and Rates** dataset ([data.cdc.gov/d/e2d5-ggg7](https://data.cdc.gov/d/e2d5-ggg7)) into the [PopHIVE](https://github.com/PopHIVE) standard wide format.

This is a [Data Collection Framework](https://github.com/PopHIVE/dcf) (`dcf`) data source project, initialized with `dcf::dcf_add_source()`. It is maintained as a standalone repository rather than directly inside [PopHIVE/Ingest](https://github.com/PopHIVE/Ingest); its `standard/` output is intended to be pulled into `Ingest/data/cdc_vssr` from here.

## Contents

- `ingest.R` — downloads the raw CDC Socrata dataset (`e2d5-ggg7`) and transforms it into the standard wide format
- `measure_info.json` — metadata for each output variable
- `raw/` — downloaded source files
- `standard/data.csv.gz` — standardized output (`geography`, `time`, `age`, `race_ethnicity`, and `vssr_*` value columns)

## Usage

```R
dcf::dcf_check()
dcf::dcf_process()
```
