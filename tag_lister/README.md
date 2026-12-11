## What is this?

A simple script to list out the contents of each cluster

## How does it work?

1. Get access to a cluster through doctl/ kubectl (e.g. `./scripts/doctl_setup.sh dev-k8s-treetracker`)
1. Either install the kubectl python client in a virtualenv or just install it on your machine `pip3 install -r requirements.txt`
1. Run this script to dump the deployments and various metadata about them `python3 list_tags_for_deployments.py`

Pass `--context <name>` to query a specific kubeconfig context. For example,
run `python3 tag_lister/list_tags_for_deployments.py --context do-sfo2-dev-k8s-treetracker`
from the repository root. A dash in the last state change column means
Kubernetes has yet to report a condition timestamp.

Run `bash tag_lister/compare.sh` from the repository root to compare dev and
test in Vim. The script queries both contexts directly and writes `dev.out`
and `test.out` in the current directory after both reports succeed.
