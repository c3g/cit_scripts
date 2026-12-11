# Jobs

The Jenkins jobs that call this repo, and what they run. One row per dispatcher command.
`tests/dispatcher_test.sh` fails if a command in `jenkins_allowed_commands.sh` has no row here.

Named contacts are in each Jenkins job description, not here (this repo is public).

| Command (`ssh robot-<cluster> ...`) | Jenkins jobs | Script | Clusters | Team |
|---|---|---|---|---|
| `GenPipes_Full <cluster> <branch> [-opts]` | `GenPipes_Full_<Cluster>` | `jobs/genpipes/genpipes_cit.sh` | fir, rorqual | GenPipes |
| `GenPipes_dev_update <cluster> <branch> [-opts]` | `GenPipes_dev_update_<Cluster>` | `jobs/genpipes/genpipes_cit.sh -u -d ...` | fir, rorqual | GenPipes |
| `GenPipes_Command` | none yet (`GenPipes_Command_Abacus` still uses a `.ksh` wrapper) | `jobs/genpipes/genpipes_cit.sh -s -l -b dev` | abacus | GenPipes |
| `Disk_Space_Monitor` | none yet (`Disk_Space_Monitor_Abacus` still uses a `.ksh` wrapper) | `jobs/monitoring/disk_space_monitor.sh --full` | abacus | to confirm |
| `Disk_Space_Monitor_Mini` | `Disk_Space_Monitor_Mini_<Cluster>` | `jobs/monitoring/disk_space_monitor.sh` | fir, rorqual | to confirm |
| `cvmfs_cache_update <cluster>` | `cvmfs_cache_update` | `update_cache.sh` on the cluster (not in this repo) | narval, rorqual | to confirm |
| `MoH_GenPipes <args>` | none yet (`MoH_GenPipes` is disabled and uses a `.ksh` wrapper) | `jenkins_genpipes.sh` in `moh_automation` | abacus | MoH |
| `MoH_wrapper` | none (`MoH_wrapper` is disabled, beluga is retired) | `jenkins_wrapper.sh` in `moh_automation` | - | MoH |
| `MoH_check_GenPipes <cluster>` | `MoH_check_GenPipes_<cluster>` | `check_GenPipes.sh` in `moh_automation` | abacus, cardinal, fir, narval, rorqual | MoH |
| `MoH_arrival_and_launch <readset>` | `MoH_arrival_and_launch` | `analysis/oncoanalyser_launch.sh` in `MoH_Phase2_Automation` | cardinal | MoH |
| `MoH_freezeman_data_validation <run> <lane>` | `MoH_freezeman_data_validation` | `run_processing/ingest_transfer_raw_data.sh` in `MoH_Phase2_Automation` | abacus | MoH |
| `MoH_client_notifications` | `MoH_client_notifications` | `delivery/send_delivery_digest.sh` in `MoH_Phase2_Automation` | cardinal | MoH |

`Report_on_Full_run` does not call the clusters: `jobs/genpipes/genpipes_cit_report.sh` triggers it at the end of a
`GenPipes_Full` run on rorqual and narval, and posts the digest.

## Jobs that run in the Jenkins container

These check C3G's own infrastructure and don't call the clusters, so they have no dispatcher command.
Jenkins runs them from its checkout at `/home/jenkssh/cit_scripts`. See [jobs/infra](../jobs/infra/README.md).

| Jenkins job | Script | Checks | Team |
|---|---|---|---|
| `Backups_Restic_Freshness_Webapp_VM` | `jobs/infra/restic_freshness_check.py` | webapp VM nightly restic backup | infra |
| `Backups_Cleanups` | `jobs/infra/backups_cleanups.py` | old dumps in the `DB_backups` bucket | infra |
| `OPA_Bundle_Check_Webapp_VM` | `jobs/infra/opa_bundle_check.py` | the webapp VM's OPA policy bundles | infra |

Jobs that still call old `.ksh` wrappers on the Jenkins host (not this dispatcher) are being moved to it,
one job at a time, with the recipe in [adding-a-job.md](adding-a-job.md).
