# Add a Jenkins job

A job runs `ssh robot-<cluster> <Command> [args]` from Jenkins. On the cluster, the SSH key forces
`jenkins_allowed_commands.sh` (the dispatcher), which accepts only the commands in its `case`.
A job that runs on a cluster always goes through the dispatcher: no new `.ksh` wrappers on the
Jenkins host, and no new SSH keys.

A job that runs in the Jenkins container instead (no cluster) goes in `jobs/infra/`: see its
[README](../jobs/infra/README.md).

Do the steps in this order. A merge to `main` deploys, so the job stays disabled until the end.

## 1. Create the job in Jenkins, disabled

- Copy an existing job of the same kind (for example `Disk_Space_Monitor_Mini_Fir`).
- Tick **Disable this project**.
- The build step is `ssh -F /home/jenkssh/.ssh/config robot-<cluster> <Command> [args]`.
- In the description, write the team and the person to contact (names go in Jenkins, not in this repo).
- Set build retention, and a Slack alert on failure.
- Exit code 2 from the script marks the build UNSTABLE (set **Exit code to set build unstable** to 2);
  any other non-zero code marks it FAILED.

## 2. Write the script in `jobs/<area>/`

- Use an existing area (`genpipes`, `monitoring`) or make a new folder for your project.
- Get cluster paths from `lib/clusters.sh` (`source` it, then `cluster_setup <name>`). Do not hardcode them.
- If the script lives in another repo (as for MoH), add only a line to that area's `README.md`.

## 3. Add the command to the dispatcher

In `jenkins_allowed_commands.sh`, in your area's section:

```bash
function my_job() {
    pull_repo cit_scripts main                      # or the repo your script lives in
    args="${SSH_ORIGINAL_COMMAND#*My_Job }"
    cluster_setup "$(echo "$args" | cut -d " " -f 1)" || fail "unknown cluster"
    bash "$SCRIPT_DIR"/jobs/<area>/my_job.sh
}
```

and one line in the `case` at the end:

```bash
    My_Job*)
        my_job
    ;;
```

Rules:
- Arguments come from Jenkins, some from webhooks: check every one (`check_branch`, `check_options`,
  or your own pattern in `lib/dispatch.sh`). Never pass them to `eval`, `bash -c` or an unquoted command.
- Add your checks to `tests/dispatcher_test.sh`, and a row to [jobs.md](jobs.md) (the test fails without it).

## 4. Test

Locally: `for t in tests/*_test.sh; do bash "$t"; done` and `shellcheck -x <your files>`.

On the cluster, as the robot account, from a temporary copy of your branch (the real checkout is
updated by the jobs, do not change it). Start in the home folder, as the jobs do:

```bash
cd ~ && git clone -b <your-branch> https://github.com/c3g/cit_scripts.git /tmp/$USER-cit
SSH_ORIGINAL_COMMAND='My_Job fir' bash /tmp/$USER-cit/jenkins_allowed_commands.sh
rm -rf /tmp/$USER-cit
```

`pull_repo` still pulls `main` in `~/cit_scripts`; this is harmless.

## 5. Pull request

Open a PR to `main`. The `checks` workflow runs the tests, shellcheck and a secret scan.
After the merge, pull by hand on the clusters that need it (see [clusters.md](clusters.md)).

## 6. Enable the job

Enable it in Jenkins, run it once with **Build Now**, and read the console output.
