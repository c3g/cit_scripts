#!/bin/bash
# Self-check of jobs/genpipes/cit_tests.sh. Run: bash tests/cit_tests_test.sh
# shellcheck source=jobs/genpipes/cit_tests.sh
source "$(dirname "$0")/../jobs/genpipes/cit_tests.sh"
rc=0
FAKE=$(mktemp -d); trap 'rm -rf "$FAKE"' EXIT
export MUGQIC_INSTALL_HOME=/M

# A GenPipes branch without `genpipes tools cit_tests`: the built-in list, placeholders filled.
printf '#!/bin/sh\nexit 2\n' > "$FAKE/old"; chmod +x "$FAKE/old"
out=$(list_cit_tests "$FAKE/old" /GP 2>/dev/null) || { echo "FAIL built-in list returned an error"; rc=1; }
n=$(grep -c . <<< "$out")
[[ $n == 27 ]] || { echo "FAIL built-in list: $n tests, want 27"; rc=1; }
[[ $out != *"{"* ]] || { echo "FAIL built-in list: placeholder left"; rc=1; }
grep -qx 'dnaseq dnaseq_germline_sv /GP/dnaseq/dnaseq.sv.ini -r /M/testdata/dnaseq/readset.dnaseq.txt -t germline_sv' <<< "$out" \
    || { echo "FAIL built-in list: dnaseq_germline_sv line"; rc=1; }

# A branch with the tool: its lines are used; unsafe or duplicate names are dropped and reported.
cat > "$FAKE/new" <<'EOF'
#!/bin/sh
[ "$3" = --help ] && exit 0
echo "rnaseq rnaseq_cancer -r x -t cancer"
echo "rnaseq ../evil -r x"
echo "rnaseq rnaseq_cancer -r y"
echo "dnaseq .hidden -r x"
exit ${EXIT:-0}
EOF
chmod +x "$FAKE/new"
out=$(list_cit_tests "$FAKE/new" /GP 2>/dev/null) && { echo "FAIL bad names: no error returned"; rc=1; }
[[ $out == "rnaseq rnaseq_cancer -r x -t cancer" ]] || { echo "FAIL bad names: got '$out'"; rc=1; }

# The tool reports a problem (exit 1) but still lists tests: run them, and report the error.
out=$(EXIT=1 list_cit_tests "$FAKE/new" /GP 2>/dev/null) && { echo "FAIL tool error: no error returned"; rc=1; }
[[ $out == rnaseq* ]] || { echo "FAIL tool error: tests lost"; rc=1; }

[[ $rc == 0 ]] && echo "cit_tests_test: all passed"
exit $rc
