#!/bin/bash
# Self-check of jenkins_allowed_commands.sh and lib/dispatch.sh. Run: bash tests/dispatcher_test.sh
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
# Keep test runs out of syslog.
STUB=$(mktemp -d); trap 'rm -rf "$STUB"' EXIT
printf '#!/bin/sh\n' > "$STUB/logger"; chmod +x "$STUB/logger"
export PATH="$STUB:$PATH"
# shellcheck source=lib/dispatch.sh
source "$ROOT/lib/dispatch.sh"
rc=0

# fail() exits, so each check runs in a subshell.
accepts() { "$1" "$2" 2>/dev/null || { echo "FAIL $1 rejected '$2'"; rc=1; }; }
rejects() { ("$1" "$2") 2>/dev/null && { echo "FAIL $1 accepted '$2'"; rc=1; }; }

for b in dev main feature/my-fix release-6.0.1 v6.0; do accepts check_branch "$b"; done
for b in "" .. ../etc a..b -x "dev;id" "dev id" '$(id)' "dev|id"; do rejects check_branch "$b"; done
for o in "" -l -ls -u -sl; do accepts check_options "$o"; done
for o in -f -lf -d -p -S -c -- "-l -f" ";id" "-l;id" l; do rejects check_options "$o"; done

# An unknown command is rejected with exit 1 (Jenkins shows the build as failed).
out=$(SSH_ORIGINAL_COMMAND='rm -rf /' bash "$ROOT/jenkins_allowed_commands.sh" 2>&1)
code=$?
[[ $code == 1 && $out == *"Command rejected"* ]] || { echo "FAIL unknown command: exit $code, '$out'"; rc=1; }

# Every command the dispatcher accepts has a row in docs/jobs.md.
while read -r cmd; do
    grep -q "\`$cmd" "$ROOT/docs/jobs.md" || { echo "FAIL $cmd missing from docs/jobs.md"; rc=1; }
done < <(sed -n '/^case /,/^esac/p' "$ROOT/jenkins_allowed_commands.sh" | grep -E '^ +[A-Za-z_]+\*?\)$' | tr -d ' *)')

[[ $rc == 0 ]] && echo "dispatcher_test: all passed"
exit $rc
