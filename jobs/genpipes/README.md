# GenPipes CIT

`genpipes_cit.sh` clones a [GenPipes](https://github.com/c3g/GenPipes) branch, generates the scripts of every pipeline test and submits them.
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

The list of tests lives in [GenPipes](https://github.com/c3g/GenPipes), not here. Add a line to [`genpipes/pipelines/<pipeline>/cit_tests.txt`](https://github.com/c3g/GenPipes/tree/dev/genpipes/pipelines)
on your GenPipes branch:

```
<test name> <arguments for `genpipes <pipeline>`, after the -c ini files>
```

`{testdata}` stands for `$MUGQIC_INSTALL_HOME/testdata` and `{pipelines}` for the `genpipes/pipelines` folder, e.g.

```
dnaseq_germline_sv {pipelines}/dnaseq/dnaseq.sv.ini -r {testdata}/dnaseq/readset.dnaseq.txt -t germline_sv
```

The test name is also its output folder. `genpipes tools cit_tests` prints the full list, and
`genpipes tools cit_tests --check` (run by GenPipes CI) checks it. Each test runs
`genpipes <pipeline> -c <pipeline>.base.ini common_ini/<cluster>.ini <pipeline>/cit.ini <arguments>`.
A new pipeline also needs its `cit.ini`, and its test data in `$MUGQIC_INSTALL_HOME/testdata`.

A GenPipes branch without `genpipes tools cit_tests` (older than this change) runs the built-in list in
`cit_tests.sh`.
