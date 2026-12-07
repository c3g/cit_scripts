#!/bin/bash
# Self-check of lib/clusters.sh. Run: bash tests/clusters_test.sh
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
# detect_cluster from real host names
hostname() { echo "$H"; }; dnsdomainname() { echo "$D"; }
H=login8 D=int.fir.alliancecan.ca; check detect-fir "$(detect_cluster)" fir
H=rorqual2 D=rorqual.calcul.quebec; check detect-rorqual "$(detect_cluster)" rorqual
H=narval2 D=narval.calcul.quebec; check detect-narval "$(detect_cluster)" narval
H=cardinal-1.int.cardinal.sd4h.ca D=int.cardinal.sd4h.ca; check detect-cardinal "$(detect_cluster)" cardinal
H=abacus1 D=ferrier.genome.mcgill.ca; check detect-abacus "$(detect_cluster)" abacus
H=mylaptop D=local; check detect-unknown "$(detect_cluster)" ""
[[ $rc == 0 ]] && echo "clusters_test: all passed"
exit $rc
