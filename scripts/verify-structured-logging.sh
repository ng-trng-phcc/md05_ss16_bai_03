#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
jar=target/logging-profile-demo.jar
[[ -f "$jar" && -f src/main/resources/logback-spring.xml ]] || { echo 'Missing application JAR or configuration' >&2; exit 1; }
mkdir -p logs docs/evidence
run=$(mktemp -d logs/json-verification-XXXXXX)
port=$(python3 -c 'import socket; s=socket.socket(); s.bind(("127.0.0.1",0)); print(s.getsockname()[1]); s.close()')
pid=''
cleanup() { if [[ -n "$pid" ]] && kill -0 "$pid" 2>/dev/null; then kill "$pid"; wait "$pid" || true; fi; pid=''; }
trap cleanup EXIT INT TERM
ready() {
 for ((i=0;i<100;i++)); do
  kill -0 "$pid" 2>/dev/null || return 1
  if python3 - "$port" <<'PY'
import socket,sys
try:
 s=socket.create_connection(('127.0.0.1',int(sys.argv[1])),timeout=.2); s.close()
except OSError: sys.exit(1)
PY
  then return 0; fi
  sleep .2
 done
 return 1
}
request() {
 local path=$1 expected=$2 label=$3 body code
 body=$(mktemp); code=$(curl -sS --max-time 10 -o "$body" -w '%{http_code}' "http://127.0.0.1:$port/api/logs/$path")
 printf '%s HTTP %s body: %s\n' "$label" "$code" "$(cat "$body")" >> docs/evidence/http-verification.txt
 [[ "$code" == "$expected" ]] || { rm -f "$body"; return 1; }
 if [[ "$path" == exception ]]; then
  python3 - "$body" <<'PY'
import json,sys
x=json.load(open(sys.argv[1])); assert x.get('status')=='error' and 'stack_trace' not in x and 'IllegalStateException' not in str(x) and 'JSON_CAUSE_PROBE' not in str(x)
PY
 fi
 rm -f "$body"
}
: > docs/evidence/http-verification.txt
for mode in plaintext json; do
 config=(); output=docs/evidence/structured-json.log
 if [[ "$mode" == plaintext ]]; then config=(--logging.config=file:./docs/legacy/logback-spring.xml); output=docs/evidence/plaintext-baseline.log; fi
 java -jar "$jar" --spring.profiles.active=prod --server.address=127.0.0.1 --server.port="$port" --demo.rotation.log-dir="$run" "${config[@]}" > "$output" 2> "docs/evidence/$mode-stderr.txt" & pid=$!
 ready || { echo "$mode application failed readiness" >&2; exit 1; }
 request info 200 "$mode INFO before"
 request exception 500 "$mode exception"
 request info 200 "$mode INFO after"
 cleanup
done
python3 - <<'PY'
from pathlib import Path
import re
p=Path('docs/evidence/plaintext-baseline.log'); lines=p.read_text().splitlines(); matches=[i for i,x in enumerate(lines) if 'JSON_EXCEPTION_PROBE: controlled exception occurred' in x]; assert len(matches)==1
start=matches[0]; end=next((i for i in range(start+1,len(lines)) if re.match(r'^\d\d:\d\d:\d\d\.\d{3} \[',lines[i])),len(lines)); event=lines[start:end]; text='\n'.join(event)
assert len(event)>3 and 'IllegalStateException' in text and 'Caused by: java.lang.IllegalArgumentException: JSON_CAUSE_PROBE' in text
Path('docs/evidence/plaintext-event-lines.txt').write_text(f'Plaintext exception physical lines: {len(event)}\n')
PY
python3 scripts/verify-json-logs.py docs/evidence/structured-json.log "$run/app.log"
printf 'Spring Boot application startup: PASS\nLogstashEncoder initialization: PASS\nINFO endpoint HTTP 200: PASS\nException endpoint HTTP 500: PASS\nApplication remains operational: PASS\nPlaintext exception multiline: PASS\nJSON parsing and one object per physical line: PASS\nERROR event and complete stack_trace: PASS\nNested exception cause: PASS\nConsole and rolling file JSON: PASS\nOverall verification: PASS\n' > docs/evidence/verification-summary.txt
cat docs/evidence/verification-summary.txt
printf 'Isolated port: %s\nJSON file: %s/app.log\n' "$port" "$run" > docs/evidence/run-details.txt
