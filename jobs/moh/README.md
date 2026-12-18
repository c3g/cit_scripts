# MoH jobs

The MoH scripts are not in this repo. The dispatcher pulls their repo, then runs them:

| Repo | Commands |
|---|---|
| `moh_automation` | `MoH_GenPipes`, `MoH_wrapper`, `MoH_check_GenPipes` |
| `MoH_Phase2_Automation` | `MoH_arrival_and_launch`, `MoH_freezeman_data_validation`, `MoH_client_notifications` |

Each repo must be cloned in the robot account's home folder on the cluster. The jobs pull `main`
before each run, so a merge to `main` in those repos deploys.

Jobs, clusters and team: see [docs/jobs.md](../../docs/jobs.md).
