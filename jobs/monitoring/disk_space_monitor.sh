#!/bin/bash
# Disk and quota check on the CIT clusters, called by the dispatcher.
#   disk_space_monitor.sh          quick check (Disk_Space_Monitor_Mini)
#   disk_space_monitor.sh --full   also lists the size of each project folder (Disk_Space_Monitor, Abacus only)
# Exit 2 (Jenkins UNSTABLE, which sends the warning emails) when a disk or quota is at or over 95%.
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1 && pwd)"
# shellcheck source=lib/clusters.sh
source "$SCRIPT_DIR/../../lib/clusters.sh"
threshold=95

cluster=${CLUSTER:-$(detect_cluster)}
cluster_setup "$cluster" || { echo "ERROR: unknown cluster on $(hostname)" >&2; exit 1; }

echo "==== Disk usage on $cluster ($(hostname)), $(date)"
if [[ $cluster == abacus ]]; then
    df -h /lb /sb /nb
    df -hi /lb /sb /nb
    over=$( { df -P /lb /sb /nb; df -Pi /lb /sb /nb; } | awk -v t="$threshold" 'NR>1 && $5 ~ /%/ {sub("%","",$5); if ($5+0 >= t) print $6": "$5"%"}')
else
    report=$(diskusage_report 2>/dev/null) || { echo "ERROR: diskusage_report failed" >&2; exit 1; }
    echo "$report"
    # diskusage_report marks quotas at or over 95% with "->"
    over=$(grep -E '^ */.*->' <<< "$report")
fi

if [[ $1 == --full ]]; then
    if [[ $cluster == abacus ]]; then
        echo "==== Size of each folder in $(dirname "$TEST_DIR")"
        # shortcut: walks every file; only Abacus is small enough, add a folder per cluster if wanted elsewhere
        find "$(dirname "$TEST_DIR")" -mindepth 1 -maxdepth 1 -print0 | xargs -0 -P 10 -n 1 python3 "$SCRIPT_DIR/size.py" 2>/dev/null | sort -hr
    else
        echo "==== Folder listing is only enabled on Abacus"
    fi
fi

if [[ -n $over ]]; then
    echo "WARNING! At or over ${threshold}%:"
    echo "$over"
    exit 2
fi
echo "==== All below ${threshold}%"
