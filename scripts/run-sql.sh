#!/bin/bash
# Run a SQL file against Snowflake with this project's connection.
# Login opens a Snowflake "Allow" page in a browser you're already signed into
# (see scripts/cdp-open.sh); no token is cached, so each run asks once.
# Usage: scripts/run-sql.sh sql/load_synthea.sql
#   DATA_DIR  folder holding pop1/ and pop2/ CSVs (default ~/Downloads/dataverse_files)
set -e
P="$(cd "$(dirname "$0")/.." && pwd)"
mkdir -p "$P/logs"
log="$P/logs/$(basename "$1" .sql)_$(date +%Y%m%d_%H%M%S).log"
SNOWFLAKE_HOME="$P/config" BROWSER="$P/scripts/cdp-open.sh" \
  snow sql -c "${SF_CONNECTION:-portfolio}" -f "$1" \
  -D "data_dir=${DATA_DIR:-$HOME/Downloads/dataverse_files}" --format json > "$log" 2>&1
echo "exit $? -> $log"
