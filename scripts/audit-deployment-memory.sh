#!/usr/bin/env bash
set -euo pipefail

if (( $# != 1 )) || [[ -z $1 ]]; then
  printf 'Usage: %s <kube-context>\n' "${0##*/}" >&2
  exit 2
fi

kubectl --context "$1" get deployments --all-namespaces -o json |
  jq -r '
    [.items[] as $deployment
      | $deployment.spec.template.spec
      | (.containers[], .initContainers[]?) as $container
      | $container.resources.requests.memory as $request
      | $container.resources.limits.memory as $limit
      | select($request == null or $request == "0" or $limit == null or $limit == "0")
      | [$deployment.metadata.namespace, $deployment.metadata.name,
         $container.name, ($request // "-"), ($limit // "-")]]
    | ["NAMESPACE", "DEPLOYMENT", "CONTAINER", "MEMORY_REQUEST", "MEMORY_LIMIT"],
      sort_by(.[0], .[1], .[2])[]
    | @tsv
  '
