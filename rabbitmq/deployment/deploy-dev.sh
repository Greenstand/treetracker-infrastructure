#!/usr/bin/env bash
set -euo pipefail

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
context=do-sfo2-dev-k8s-treetracker
namespace=rabbitmq-cluster

manifest=$(kustomize build "$script_dir/overlays/dev")
kubectl --context "$context" apply -f "$script_dir/base/namespace.yaml"
printf '%s\n' "$manifest" |
  kubectl --context "$context" apply --namespace "$namespace" --wait -f -
