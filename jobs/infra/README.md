# infra

Checks of C3G's own infrastructure (the webapp VM and its backups). Unlike the other areas, these
jobs don't go through the dispatcher: Jenkins runs them **inside its own container**, with no SSH,
from the checkout at `/home/jenkssh/cit_scripts`. They need `boto3` for the S3 scripts, which the
Jenkins container has.

| Script | Jenkins job | What it does |
|---|---|---|
| `restic_freshness_check.py` | `Backups_Restic_Freshness_Webapp_VM` (daily ~10:00) | Fails if the webapp VM's nightly restic backup hasn't succeeded within 12 h (reads the `status/last_success` marker in the restic bucket). |
| `backups_cleanups.py` | `Backups_Cleanups` | Deletes old dated dumps from the `DB_backups` bucket. Also holds `get_config`, which reads S3 keys from an rclone config (used by the freshness check). |
| `opa_bundle_check.py` | `OPA_Bundle_Check_Webapp_VM` (hourly) | Fails if an app's OPA sidecar on the webapp VM doesn't serve its pinned policy bundle, is unhealthy, keeps failing to download, or if the status file is stale. |
| `opa_bundle_status.py` | none: runs **on the webapp VM** | Writes the status file the check reads. Installed as `/home/genome/opa-bundle-check/opa-bundle-status.py` and run as genome every 15 min by the user units `opa-bundle-status.{service,timer}`. Copy it there by hand after a change; the VM's `python3` is 3.6. |

Each script's docstring says what it reads and when it fails. The pure check functions have
`assert`-based self-tests that run before `main()`; `tests/infra_test.sh` runs what CI can run
without S3 access.

To add a check of this kind: put the script here, add a row above and in `../../docs/jobs.md`
(second table), and create the Jenkins job disabled first, as in `../../docs/adding-a-job.md`
(skip the dispatcher steps).
