#!/usr/bin/env bash
# Self-checks for jobs/infra (the Python checks Jenkins runs in its own container).
set -euo pipefail
cd "$(dirname "$0")/.."

python3 -m py_compile jobs/infra/*.py

# opa_bundle_check.py runs its asserts before main(). With a missing status file, main() must say
# so and exit 1; a failed assert would print a traceback instead.
out=$(python3 jobs/infra/opa_bundle_check.py --status /nonexistent 2>&1) && rc=0 || rc=$?
[[ $rc -eq 1 && $out == "FAIL: cannot read /nonexistent"* ]] || { echo "opa_bundle_check self-test failed (rc=$rc): $out"; exit 1; }

# A status file with one healthy OPA passes; a wrong revision fails.
tmp=$(mktemp); trap 'rm -f "$tmp"' EXIT
opa='"container":"a-opa","pod":"a","running":true,"bundle":"a","pinned":"1.0.0","health":200,"failures_1h":0'
echo "{\"generated_epoch\": $(date +%s), \"opas\": [{$opa, \"revision\":\"a-v1.0.0\"}]}" > "$tmp"
python3 jobs/infra/opa_bundle_check.py --status "$tmp" >/dev/null
echo "{\"generated_epoch\": $(date +%s), \"opas\": [{$opa, \"revision\":\"a-v0.9.0\"}]}" > "$tmp"
if python3 jobs/infra/opa_bundle_check.py --status "$tmp" >/dev/null; then echo "a wrong revision passed"; exit 1; fi

echo "infra_test: OK"
