import argparse
from typing import List

from kubernetes import client, config
from kubernetes.config.config_exception import ConfigException


def _format_print(name: str, namespace: str, latest_state_change_str: str, images: List[str]):
    print(f"{name[:40]:<40}\t{namespace:<25}\t{latest_state_change_str}\t{images}\t")


def main():
    parser = argparse.ArgumentParser(description="List deployments and their images.")
    parser.add_argument("--context", help="Kubeconfig context to query")
    args = parser.parse_args()

    try:
        config.load_kube_config(context=args.context)
    except ConfigException as error:
        if args.context is not None:
            parser.error(str(error))
        config.load_incluster_config()

    v1 = client.AppsV1Api()
    ret = v1.list_deployment_for_all_namespaces()
    images = 'Image List'
    name = 'Deployment Name'
    namespace = 'Namespace'
    latest_state_change_str = 'Latest state change'
    _format_print(name, namespace, latest_state_change_str, images)
    _format_print('-' * 40, '-' * 25, '-' * len('2022-03-09 00:53'), '-' * 40)
    for deployment in ret.items:
        images = [
            container.image for container in deployment.spec.template.spec.containers]
        conditions = deployment.status.conditions if deployment.status is not None else None
        timestamps = (
            condition.last_update_time
            for condition in conditions or []
            if condition.last_update_time is not None
        )
        latest_state_change = max(timestamps, default=None)
        name = deployment.metadata.name
        namespace = deployment.metadata.namespace
        latest_state_change_str = (
            latest_state_change.strftime("%Y-%m-%d %H:%M")
            if latest_state_change is not None else "-"
        )
        _format_print(name, namespace, latest_state_change_str, images)


if __name__ == '__main__':
    main()
