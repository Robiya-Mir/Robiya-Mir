#!/usr/bin/env bash
# Only probe the local lab, with no proxy or redirects.
set -u
if ! command -v curl >/dev/null; then
  echo 'ERROR  Install curl to run this check.' >&2
  exit 2
fi
if ! code=$(curl -q --noproxy '*' --silent --max-time 3 --output /dev/null --write-out '%{http_code}' http://127.0.0.1:8765/); then
  echo 'DOWN  No complete HTTP response'
  exit 1
fi
if [[ $code == 200 ]]; then
  echo 'OK  HTTP 200'
  exit 0
fi
echo "UNHEALTHY  HTTP $code"
exit 1
