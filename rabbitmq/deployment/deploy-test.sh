#!/usr/bin/env bash
set -euo pipefail

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
context=do-sfo2-test-k8s-treetracker

manifest=$(kustomize build "$script_dir/overlays/test")
printf '%s\n' "$manifest" |
  kubectl --context "$context" apply --namespace rabbitmq-cluster --wait -f -
