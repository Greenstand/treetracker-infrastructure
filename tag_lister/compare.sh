#!/bin/bash
set -eu

report="$(dirname -- "$0")/list_tags_for_deployments.py"

dev_report=$(python3 "$report" --context do-sfo2-dev-k8s-treetracker)
test_report=$(python3 "$report" --context do-sfo2-test-k8s-treetracker)

printf '%s\n' "$dev_report" | awk '/treetracker/' > dev.out
printf '%s\n' "$test_report" | awk '/treetracker/' > test.out
exec vimdiff dev.out test.out
