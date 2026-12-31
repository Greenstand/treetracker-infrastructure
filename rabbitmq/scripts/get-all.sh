#!/bin/sh

exec kubectl --namespace rabbitmq-cluster get all \
  --selector app.kubernetes.io/name=rabbitmqcluster-main "$@"
