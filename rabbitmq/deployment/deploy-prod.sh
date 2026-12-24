#!/usr/bin/env bash
set -euo pipefail

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
context=do-nyc1-treetracker-cluster-production

manifest=$(kustomize build "$script_dir/overlays/prod")
printf '%s\n' "$manifest" |
  kubectl --context "$context" apply --namespace rabbitmq-cluster --wait -f -
