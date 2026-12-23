# CLAUDE.md

Guidance for Claude Code in this repo. Read `README.md` and `docs/` first; this file adds only what an agent needs.

## Facts that are easy to get wrong

- `jenkins_allowed_commands.sh` is the SSH forced command on the clusters: keep its name and place.
  Every argument in `$SSH_ORIGINAL_COMMAND` is untrusted (some come from webhooks): validate it in
  `lib/dispatch.sh`, never `eval` it or run it unquoted.
- A merge to `main` deploys: jobs `git pull` `main` before each run. abacus, cardinal and narval are
  not pulled by any job: pull them by hand after a merge (`docs/clusters.md`).
- Active clusters: abacus (pbs), cardinal (MoH only), fir, narval, rorqual (slurm). beluga, graham and
  cedar are retired; nibi is not set up. Per-cluster paths live only in `lib/clusters.sh`.
- `jobs/infra/` is the exception to the dispatcher: Jenkins runs those Python checks in its own
  container, and `opa_bundle_status.py` runs on the webapp VM (python 3.6), copied there by hand.
- Exit code 2 from a job script = Jenkins UNSTABLE; other non-zero = FAILED.
- The repo is public: no tokens, host access details, key fingerprints, or personal names/emails.
  Named contacts go in the Jenkins job descriptions; `docs/jobs.md` lists teams only.
- The scripts only run for real on the clusters (`module`, `/cvmfs/soft.mugqic`, slurm/pbs).

## Checks (same as CI, `.github/workflows/checks.yml`)

```bash
for t in tests/*_test.sh; do bash "$t"; done
shellcheck -x jenkins_allowed_commands.sh lib/*.sh jobs/monitoring/*.sh tests/*.sh
shellcheck -x -S error jobs/genpipes/*.sh    # legacy scripts: errors only for now
```

When you add or rename a dispatcher command, update `docs/jobs.md` (`tests/dispatcher_test.sh` checks it).
To add a job, follow `docs/adding-a-job.md`.

## GenPipes CIT

`jobs/genpipes/genpipes_cit.sh` is the test driver; `genpipes_cit_report.sh` builds the report. Its slurm and
pbs report scripts are two separate heredocs: change both. The test list comes from the tested GenPipes branch
(`genpipes tools cit_tests`, files `pipelines/<pipeline>/cit_tests.txt`); `cit_tests.sh` only holds the fallback.
See `jobs/genpipes/README.md`.
