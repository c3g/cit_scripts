# Clusters

The cluster table is `lib/clusters.sh`. It is the only place with per-cluster paths;
`tests/clusters_test.sh` checks it on every PR.

| Cluster | Scheduler | GenPipes CIT (`TEST_DIR`) | MoH (`MOH_DIR`) | Dispatcher checkout updated by |
|---|---|---|---|---|
| abacus | pbs | `/lb/project/mugqic/projects/jenkins_tests` | yes | **hand only** |
| cardinal | slurm | - | yes | **hand only** |
| fir | slurm | `/project/6007512/C3G/projects/jenkins_tests` | yes | GenPipes and monitor jobs |
| narval | slurm | `/project/6007512/C3G/projects/jenkins_tests` | yes | **hand only** |
| rorqual | slurm | `/project/6007512/C3G/projects/jenkins_tests` | yes | GenPipes and monitor jobs |

Retired: beluga, graham, cedar. Not set up: nibi (add it only with paths checked on the cluster).

## How a cluster is detected

Jenkins sends the cluster name, so the dispatcher does not guess. When you run
`jobs/genpipes/genpipes_cit.sh` by hand, `detect_cluster` reads `hostname` and `dnsdomainname`.
Robot nodes do not always have the cluster in their host name (fir's is `login8`), so the
domain is matched too. On an unknown host, pass `-f <config>` (see `jobs/genpipes/example.cfg`).

## After a merge to `main`

Jobs pull `main` before they run, but only for the repo they use (MoH jobs pull only the MoH repos).
Pull the dispatcher checkout by hand on the clusters marked **hand only** above, as the robot account:

```bash
cd ~/cit_scripts && git checkout main && git pull
```

On Abacus, git is old: use `cd`, not `git -C`.

## Add a cluster

1. Check the paths on the cluster, as the robot account.
2. Add a `case` entry to `cluster_setup`, and a `detect_cluster` pattern.
3. Add the cluster to `tests/clusters_test.sh` (setup loop and the detection table).
4. GenPipes needs `genpipes/pipelines/common_ini/<cluster>.ini` on the branch you test.
