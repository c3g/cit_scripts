# shellcheck shell=bash
# The list of GenPipes CIT tests, sourced by genpipes_cit.sh (tests/cit_tests_test.sh tests it).
#
# GenPipes owns the list: each pipeline has genpipes/pipelines/<pipeline>/cit_tests.txt, and
# `genpipes tools cit_tests` prints "<pipeline> <test name> <arguments>" for every test.

# Used when the GenPipes branch under test has no `genpipes tools cit_tests` (main and tags before it).
# Placeholders: {testdata} = $MUGQIC_INSTALL_HOME/testdata, {pipelines} = the GenPipes pipelines folder.
# shortcut: duplicates the GenPipes files; remove it once GenPipes main has them.
BUILTIN_CIT_TESTS='
ampliconseq ampliconseq -r {testdata}/ampliconseq/readset.ampliconseq.txt -d {testdata}/ampliconseq/design.ampliconseq.txt
chipseq chipseq_chipseq -r {testdata}/chipseq/readset.chipseq.txt -d {testdata}/chipseq/design.chipseq.txt -t chipseq
chipseq chipseq_atacseq -r {testdata}/chipseq/readset.atacseq.txt -d {testdata}/chipseq/design.atacseq.txt -t atacseq
covseq covseq -r {testdata}/covseq/readset.covseq.txt
dnaseq dnaseq_germline_snv -r {testdata}/dnaseq/readset.dnaseq.txt -t germline_snv --json-pt
dnaseq dnaseq_germline_snv_exome {pipelines}/dnaseq/dnaseq.exome.ini {pipelines}/dnaseq/cit.ini -r {testdata}/dnaseq/readset.dnaseq.txt -t germline_snv --json-pt
dnaseq dnaseq_somatic_tumor_only -r {testdata}/dnaseq/readset.somatic_tumor_only.txt -t somatic_tumor_only --json-pt
dnaseq dnaseq_germline_sv {pipelines}/dnaseq/dnaseq.sv.ini -r {testdata}/dnaseq/readset.dnaseq.txt -t germline_sv
dnaseq dnaseq_somatic_fastpass {pipelines}/dnaseq/dnaseq.cancer.ini {pipelines}/dnaseq/cit.ini -r {testdata}/dnaseq/readset.somatic_fastpass.txt -p {testdata}/dnaseq/pairs.somatic_fastpass.csv -t somatic_fastpass --json-pt
dnaseq dnaseq_somatic_ensemble {pipelines}/dnaseq/dnaseq.cancer.ini {pipelines}/dnaseq/cit.ini -r {testdata}/dnaseq/readset.somatic_ensemble.txt -p {testdata}/dnaseq/pairs.somatic_ensemble.csv -t somatic_ensemble --json-pt
dnaseq dnaseq_somatic_ensemble_exome {pipelines}/dnaseq/dnaseq.cancer.ini {pipelines}/dnaseq/dnaseq.exome.ini {pipelines}/dnaseq/cit.ini -r {testdata}/dnaseq/readset.somatic_ensemble.exome.b38.txt -p {testdata}/dnaseq/pairs.somatic_ensemble.csv -t somatic_ensemble --json-pt
dnaseq dnaseq_somatic_sv {pipelines}/dnaseq/dnaseq.cancer.ini {pipelines}/dnaseq/cit.ini -r {testdata}/dnaseq/readset.somatic_sv.txt -p {testdata}/dnaseq/pairs.somatic_sv.csv -t somatic_sv --json-pt
dnaseq dnaseq_somatic_ensemble_sv {pipelines}/dnaseq/dnaseq.cancer.ini {pipelines}/dnaseq/cit.ini -r {testdata}/dnaseq/readset.somatic_ensemble_sv.txt -p {testdata}/dnaseq/pairs.somatic_ensemble_sv.csv -t somatic_ensemble_sv --json-pt
dnaseq dnaseq_germline_high_cov {pipelines}/dnaseq/dnaseq.high_cov.ini {pipelines}/dnaseq/cit.ini -r {testdata}/dnaseq/readset.dnaseq.txt -t germline_high_cov --json-pt
methylseq methylseq_bismark -r {testdata}/methylseq/readset.methylseq.txt -d {testdata}/methylseq/design.methylseq.txt
methylseq methylseq_gembs -r {testdata}/methylseq/readset.methylseq.txt -d {testdata}/methylseq/design.methylseq.txt -t gembs
longread_dnaseq longread_dnaseq_nanopore -r {testdata}/longread_dnaseq/readset.nanopore.txt -t nanopore
longread_dnaseq longread_dnaseq_nanopore_paired_somatic {pipelines}/longread_dnaseq/longread_dnaseq.cancer.ini {pipelines}/longread_dnaseq/cit.ini -r {testdata}/longread_dnaseq/readset.nanopore_paired_somatic.txt -p {testdata}/longread_dnaseq/pairs.nanopore_paired_somatic.csv -t nanopore_paired_somatic
longread_dnaseq longread_dnaseq_revio -r {testdata}/longread_dnaseq/readset.revio.txt -t revio
nanopore_covseq nanopore_covseq_default -r {testdata}/nanopore_covseq/readset.default.nanopore_covseq.txt
nanopore_covseq nanopore_covseq_basecalling -r {testdata}/nanopore_covseq/readset.basecalling.nanopore_covseq.txt -t basecalling
rnaseq rnaseq_stringtie -r {testdata}/rnaseq/readset.rnaseq.txt -d {testdata}/rnaseq/design.rnaseq.txt -t stringtie -b {testdata}/rnaseq/batch.rnaseq.txt
rnaseq rnaseq_variants -r {testdata}/rnaseq/readset.rnaseq.txt -t variants
rnaseq rnaseq_cancer -r {testdata}/rnaseq/readset.rnaseq.cancer.txt -t cancer
rnaseq_light rnaseq_light -r {testdata}/rnaseq_light/readset.rnaseq.txt -d {testdata}/rnaseq_light/design.rnaseq.txt
rnaseq_denovo_assembly rnaseq_denovo_assembly_trinity -r {testdata}/rnaseq/readset.rnaseq.txt -d {testdata}/rnaseq/design.rnaseq.txt -t trinity
rnaseq_denovo_assembly rnaseq_denovo_assembly_seq2fun -r {testdata}/rnaseq/readset.rnaseq.txt -d {testdata}/rnaseq/design.rnaseq.txt -t seq2fun
'

# Print "<pipeline> <name> <arguments>" for every test.
# $1: the genpipes command of the branch under test, $2: its pipelines folder (for the built-in list).
# A bad test name is reported on stderr and skipped. Returns 1 if anything went wrong.
function list_cit_tests() {
    local genpipes=$1 dir=$2
    {
        if "$genpipes" tools cit_tests --help > /dev/null 2>&1; then
            "$genpipes" tools cit_tests
        else
            echo "No 'genpipes tools cit_tests' on this branch: using the built-in test list" >&2
            local tests=${BUILTIN_CIT_TESTS//\{testdata\}/$MUGQIC_INSTALL_HOME/testdata}
            echo "${tests//\{pipelines\}/$dir}"
        fi
    } | {
        local rc=0 pipeline name args
        local -A seen=()
        while read -r pipeline name args; do
            [[ -z $name ]] && continue
            # The name becomes a folder that is deleted and recreated: keep it a plain name.
            if [[ ! $name =~ ^[A-Za-z0-9][A-Za-z0-9_.-]*$ || -n ${seen[$name]} ]]; then
                echo "ERROR: bad or duplicate CIT test name '$name' ($pipeline), skipped" >&2
                rc=1; continue
            fi
            seen[$name]=1
            echo "$pipeline $name $args"
        done
        return $rc
    }
    local status=("${PIPESTATUS[@]}")
    (( status[0] == 0 && status[1] == 0 ))
}
