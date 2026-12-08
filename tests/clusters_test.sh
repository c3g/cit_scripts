#!/bin/bash
# Self-check of lib/clusters.sh. Run: bash tests/clusters_test.sh
# shellcheck source=lib/clusters.sh
source "$(dirname "$0")/../lib/clusters.sh"
rc=0
check() { [[ "$2" == "$3" ]] || { echo "FAIL $1: got '$2' want '$3'"; rc=1; }; }

for c in abacus fir narval nibi rorqual; do
    cluster_setup $c || { echo "FAIL $c: setup"; rc=1; }
    check "$c server" "$server" "$c"
    [[ -n $TEST_DIR ]] || { echo "FAIL $c: no TEST_DIR"; rc=1; }
done
cluster_setup abacus; check "abacus scheduler" "$scheduler" pbs
check "abacus wrap" "$WRAP_CONFIG" $'export GEN_SHARED_CVMFS=/lb/project/mugqic/cvmfs-container\nBIND_LIST=/tmp/,/home/,/lb'
cluster_setup cardinal; check "cardinal TEST_DIR" "$TEST_DIR" ""; check "cardinal MOH_DIR" "$MOH_DIR" /project/def-c3g/MOH/MAIN
for c in beluga graham cedar "" "fir;id"; do
    cluster_setup "$c" && { echo "FAIL '$c' accepted"; rc=1; }
done
# detect_cluster reads `hostname` and `dnsdomainname`. To test it off-cluster, replace those two
# commands with functions that print $H and $D, then try the names recorded on each cluster.
hostname() {
    echo "$H"
}
dnsdomainname() {
    echo "$D"
}
#      hostname                        dnsdomainname             expected cluster
while read -r H D want; do
    [[ $want == - ]] && want=""
    check "detect $H" "$(detect_cluster)" "$want"
done <<'TABLE'
login8                          int.fir.alliancecan.ca    fir
rorqual2                        rorqual.calcul.quebec     rorqual
narval2                         narval.calcul.quebec      narval
cardinal-1.int.cardinal.sd4h.ca int.cardinal.sd4h.ca      cardinal
abacus1                         ferrier.genome.mcgill.ca  abacus
mylaptop                        local                     -
TABLE
[[ $rc == 0 ]] && echo "clusters_test: all passed"
exit $rc
