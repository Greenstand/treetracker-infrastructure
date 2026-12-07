#!/bin/bash
set -e

if (( $# > 1 )); then
    printf 'Usage: %s [cluster-name]\n' "${0##*/}" >&2
    exit 2
fi

doctl auth init
cluster=${1:-}
if [[ -z "$cluster" ]]; then
    echo "choose a cluster:"
    doctl kubernetes cluster list --format Name
    exit 2
fi

doctl kubernetes cluster kubeconfig save "$cluster"
