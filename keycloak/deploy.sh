#!/bin/bash
set -e

cd -- "$(dirname -- "${BASH_SOURCE[0]}")"

echo "Please choose the environment to deploy Keycloak"
echo "1. dev"
echo "2. test"
echo "3. prod"
if ! read -r -p "Enter your choice: " choice; then
    echo "No environment selected. Deployment cancelled." >&2
    exit 1
fi

case "$choice" in
    1) deploy_env=dev ;;
    2) deploy_env=test ;;
    3) deploy_env=prod ;;
    *)
        echo "Choose 1 (dev), 2 (test), or 3 (prod)." >&2
        exit 2
        ;;
esac

echo "The environment to deploy is: $deploy_env"
if ! read -r -p "Press Enter to continue: "; then
    echo "No confirmation received. Deployment cancelled." >&2
    exit 1
fi

echo "Checking the Kubernetes context"
current_k8s_cluster=$(kubectl config current-context)
echo "The current Kubernetes context is: $current_k8s_cluster"
is_cluster_ok=$(node ./lib/js/checkK8sClusterNameByEnv.js "$deploy_env" "$current_k8s_cluster")
if [ "$is_cluster_ok" != "true" ]; then
    echo "Switch to the Kubernetes context for $deploy_env before deploying." >&2
    exit 1
fi

exec ansible-playbook lib/playbook.yml --extra-vars "deploy_env=$deploy_env"
