# shellcheck shell=bash
# Cluster table shared by jenkins_allowed_commands.sh, integration_tests.sh and the disk monitor.
# Source it, then call `cluster_setup <name>` (name from Jenkins, or from `detect_cluster`).
# Paths checked on the clusters on 2026-12-07; /project/6007512 = /project/rrg-bourqueg-ad on Alliance.

# Print the cluster name of this host, or nothing if unknown.
function detect_cluster() {
    local host dns
    host=$(hostname)
    dns=$(dnsdomainname 2>/dev/null)
    case "$host $dns" in
        abacus*|*ferrier.genome.mcgill.ca*) echo abacus ;;
        *cardinal*) echo cardinal ;;
        *fir.alliancecan.ca*) echo fir ;;
        *narval*) echo narval ;;
        *rorqual*) echo rorqual ;;
    esac
}

# Set, for the given cluster:
#   server     GenPipes common_ini name (genpipes/pipelines/common_ini/<server>.ini)
#   scheduler  slurm or pbs
#   TEST_DIR   where the GenPipes CIT runs go (empty: no CIT on this cluster)
#   MOH_DIR    MoH processing MAIN folder (empty: no MoH on this cluster)
#   WRAP_CONFIG  config of the GenPipes container wrapper, only used with integration_tests.sh -w
#                (cache folder + bind list; values copied from the old script, not checked since)
# Returns 1 for an unknown cluster.
function cluster_setup() {
    server=$1
    scheduler=slurm
    TEST_DIR=
    MOH_DIR=
    # GenPipes itself always reads /cvmfs/soft.mugqic; these two only feed the container wrapper
    local container_cache bind="/tmp/,/home/,/project,/scratch,/localscratch"
    case "$1" in
        abacus)
            scheduler=pbs
            TEST_DIR=/lb/project/mugqic/projects/jenkins_tests
            MOH_DIR=/lb/project/mugqic/projects/MOH/MAIN
            container_cache=/lb/project/mugqic/cvmfs-container
            bind="/tmp/,/home/,/lb"
            ;;
        cardinal)
            MOH_DIR=/project/def-c3g/MOH/MAIN
            ;;
        fir)
            TEST_DIR=/project/6007512/C3G/projects/jenkins_tests
            MOH_DIR=/project/6007512/C3G/projects/MOH/MAIN
            ;;
        narval)
            TEST_DIR=/project/6007512/C3G/projects/jenkins_tests
            MOH_DIR=/lustre06/project/6084703/C3G/projects/MOH/MAIN
            ;;
        rorqual)
            TEST_DIR=/project/6007512/C3G/projects/jenkins_tests
            MOH_DIR=/project/6007512/shared/C3G/projects/MOH_PROCESSING/MAIN
            ;;
        *)
            server=
            return 1
            ;;
    esac
    WRAP_CONFIG="export GEN_SHARED_CVMFS=${container_cache:-$TEST_DIR}
BIND_LIST=$bind"
    export server scheduler TEST_DIR MOH_DIR WRAP_CONFIG
}
