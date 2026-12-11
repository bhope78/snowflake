#!/bin/bash
# Used as $BROWSER: opens the URL in a Chromium browser started with
# --remote-debugging-port (default 9222), so the Snowflake login reuses
# a session that is already signed in.
u=$(python3 -c 'import sys,urllib.parse;print(urllib.parse.quote(sys.argv[1],safe=""))' "$1")
curl -s -X PUT "http://127.0.0.1:${CDP_PORT:-9222}/json/new?$u" >/dev/null
