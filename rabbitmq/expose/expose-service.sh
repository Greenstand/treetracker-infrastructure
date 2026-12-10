#!/bin/sh
set -eu

manifest="$(dirname -- "$0")/expose-service.yaml"
exec kubectl --context do-sfo2-dev-k8s-treetracker --namespace rabbitmq-cluster apply -f "$manifest"
