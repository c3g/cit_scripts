# cit_scripts

Scripts that Jenkins runs on the HPC clusters over SSH: the GenPipes continuous integration tests (CIT),
disk monitoring, and the MoH automation entry points. Other projects can add their jobs here.
A few infrastructure checks ([jobs/infra](jobs/infra/README.md)) run in the Jenkins container instead, without SSH.

## How it works

```
Jenkins job ──ssh robot-<cluster> <Command> [args]──> jenkins_allowed_commands.sh ──> jobs/<area>/<script>
```

The SSH key on each cluster forces `jenkins_allowed_commands.sh` (the dispatcher): it accepts only
the commands in its `case`, checks their arguments, pulls `main`, and runs the script.
A merge to `main` deploys.

## Layout

| Path | What |
|---|---|
| `jenkins_allowed_commands.sh` | The dispatcher. Its path is registered on the clusters: do not move or rename it. |
| `lib/clusters.sh` | Cluster table: paths, scheduler, detection. |
| `lib/dispatch.sh` | Dispatcher helpers (argument checks, `pull_repo`). |
| `jobs/genpipes/` | GenPipes CIT: `genpipes_cit.sh` and its report. See its [README](jobs/genpipes/README.md). |
| `jobs/monitoring/` | Disk and quota monitor. |
| `jobs/moh/` | Pointers to the MoH repos (the scripts live there). |
| `jobs/infra/` | Checks of the webapp VM and its backups, run in the Jenkins container (no dispatcher). |
| `tests/` | Self-checks, run on every PR with shellcheck and a secret scan (`.github/workflows/checks.yml`). |
| `docs/` | [Add a job](docs/adding-a-job.md), [jobs and teams](docs/jobs.md), [clusters](docs/clusters.md). |

## Before you push

```bash
for t in tests/*_test.sh; do bash "$t"; done
shellcheck -x jenkins_allowed_commands.sh lib/*.sh jobs/*/*.sh tests/*.sh
```

This repo is public: no tokens, host access details, or personal names and emails.
