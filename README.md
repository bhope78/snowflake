# Synthea patient data on Snowflake

Loads the [Synthea](https://synthetichealth.github.io/synthea/) synthetic patient population
published on Harvard Dataverse ([doi:10.7910/DVN/BWDKXS](https://dataverse.harvard.edu/dataset.xhtml?persistentId=doi:10.7910/DVN/BWDKXS))
into Snowflake with the Snowflake CLI. The data is synthetic: no real patients.

## Data
Two populations (`pop1`, `pop2`), 13 CSVs each, about 6.5 GB uncompressed.
`observations.csv` alone is about 2 GB per population.

| Table | Contents |
|---|---|
| PATIENTS | demographics, birth/death, address, income |
| ENCOUNTERS | visits: class, provider, payer, cost |
| CONDITIONS | diagnoses (SNOMED-CT) |
| MEDICATIONS | prescriptions (RxNorm), cost, payer coverage |
| PROCEDURES | procedures (SNOMED-CT) |
| OBSERVATIONS | vitals and labs (LOINC) |
| IMMUNIZATIONS, ALLERGIES, CAREPLANS, DEVICES | clinical detail |
| ORGANIZATIONS, PROVIDERS, PAYERS | reference data |

## What gets built
- database `SYNTHEA`
- schemas `POP1` and `POP2`, one table per CSV
- internal stage `SYNTHEA.PUBLIC.RAW` holding the gzipped CSVs
- file format `SYNTHEA.PUBLIC.CSV_HDR` (header-parsed CSV)

Table columns and types are created from the files with `INFER_SCHEMA`;
`COPY INTO ... MATCH_BY_COLUMN_NAME` loads them, aborting on any bad row.

## Why the CLI instead of the Snowsight upload page
Snowsight's web upload is capped at 250 MB per file, and seven of these files are larger.
`snow sql` with `PUT` compresses and uploads files in parallel with no size cap,
and the whole load is one repeatable SQL script.

## Run it
Requires [Snowflake CLI](https://docs.snowflake.com/developer-guide/snowflake-cli/index) (`snow`).

```bash
cp config/connections.example.toml config/connections.toml   # fill in account + user
DATA_DIR=/path/to/dataverse_files scripts/run-sql.sh sql/load_synthea.sql
```

`DATA_DIR` must contain `pop1/` and `pop2/`. Output goes to `logs/`.

### Login
The connection uses `oauth_authorization_code` (browser sign-in, no stored password) with
token caching off. `scripts/cdp-open.sh` is passed as `$BROWSER`, so the sign-in page opens
in a Chromium browser already running with `--remote-debugging-port=9222` and an active
Snowflake session; approving it there is one click. Without that browser, unset `BROWSER`
in `run-sql.sh` and the default browser is used.

## Files
- `sql/load_synthea.sql`: database, schemas, stage, upload, create and load all 26 tables
- `scripts/run-sql.sh`: runs a SQL file with the project connection and logs output
- `scripts/cdp-open.sh`: opens the login URL in the debugging-enabled browser
- `config/connections.example.toml`: connection template
