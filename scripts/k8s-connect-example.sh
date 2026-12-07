#!/bin/bash

exec bash "$(dirname -- "${BASH_SOURCE[0]}")/doctl_setup.sh" test-k8s-treetracker
