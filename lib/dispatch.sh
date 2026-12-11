# shellcheck shell=bash
# Helpers for jenkins_allowed_commands.sh (sourced; tests/dispatcher_test.sh tests them).
# THIS_SCRIPT and SSH_ORIGINAL_COMMAND come from the dispatcher.

function reject_command() {
    echo "Command rejected by $THIS_SCRIPT: $SSH_ORIGINAL_COMMAND" >&2
    logger -t automation -p local0.info "Command rejected by $THIS_SCRIPT for user $USER: $SSH_ORIGINAL_COMMAND"
    exit 1
}

function fail() {
    echo "ERROR ($THIS_SCRIPT): $*" >&2
    logger -t automation -p local0.info "Command failed in $THIS_SCRIPT for user $USER: $*"
    exit 1
}

# Arguments come from Jenkins (some from webhooks): accept only what the jobs really send.
function check_branch() {
    [[ $1 =~ ^[A-Za-z0-9][A-Za-z0-9._/-]*$ && $1 != *..* ]] || fail "invalid branch name: '$1'"
}

# Only genpipes_cit.sh flags that take no value (e.g. -ls); -f/-d/-c/-p/-S stay off-limits.
function check_options() {
    [[ -z $1 || $1 =~ ^-[ahlsuv]+$ ]] || fail "option not allowed: '$1'"
}

# Set cluster and TEST_DIR from the cluster name Jenkins sends, or stop.
function cit_cluster() {
    cluster=$1
    cluster_setup "$cluster" && [[ -n $TEST_DIR ]] || fail "no CIT setup for cluster: '$cluster'"
}

function pull_repo() {
    # Stop instead of running whatever is in the current folder with stale code.
    cd "$1" && git checkout "$2" && git pull || fail "could not update repo $1 on branch $2"
    echo "Pulled repo $1 on branch $2"
}
