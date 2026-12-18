# GenPipes CIT

`genpipes_cit.sh` clones a GenPipes branch, generates the scripts of every pipeline test and submits them.
`genpipes_cit_report.sh` then submits a job that waits for them, writes
`scriptTestOutputs/cit_out/digest.log` and, for the robot account on rorqual and narval, sends it to the
`Report_on_Full_run` Jenkins job.

Jenkins runs it through the dispatcher (`GenPipes_Full`, `GenPipes_dev_update`; see [docs/jobs.md](../../docs/jobs.md)).

## Run it by hand (on a cluster)

```bash
./genpipes_cit.sh -a                          # list the pipeline test names
./genpipes_cit.sh -b dev -p rnaseq_stringtie  # one pipeline, full run + submit
./genpipes_cit.sh -b dev -s -l                # generate the scripts only, in /tmp
./genpipes_cit.sh -u -d <path>/genpipes <path>/scriptTestOutputs  # reuse a clone, keep previous outputs
./genpipes_cit_report.sh -p <GenPipesFull_dir> -S slurm            # rebuild the report
```

The cluster comes from `lib/clusters.sh`. On another host, pass `-f <config>` (see `example.cfg`).
`-h` lists all options.

Output: `<TEST_DIR>/GenPipesFull_<branch>_<timestamp>/{genpipes, scriptTestOutputs/<pipeline>_<protocol>/}`.

## Add a pipeline test

Copy a block in `genpipes_cit.sh` and put it above the `# Add new test above ^^` line:

```bash
pipeline=<name>
protocol=<protocol or ''>
check_run "${pipeline}_${protocol}"
if [[ ${run_pipeline} == 'true' ]] ; then
    prologue "${pipeline}_${protocol}"
    generate_script ${pipeline}_${protocol}_commands.sh \
      -r $MUGQIC_INSTALL_HOME/testdata/${pipeline}/readset.${pipeline}.txt \
      -t ${protocol}
    submit
fi
```

- `check_run` skips the block when `-p` names other tests.
- `prologue` makes the test folder.
- `generate_script` runs `genpipes <pipeline>` with `<pipeline>.base.ini`, `common_ini/<server>.ini`,
  the pipeline's `cit.ini` and the options you give (usually the readset).
- `submit` submits the generated script.

GenPipes needs `genpipes/pipelines/<pipeline>/cit.ini` on the branch you test.
