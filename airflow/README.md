### How install Airflow into Kubernetes cluster
Greenstand uses Airflow as its main workflow orchestration tool. The main Airflow repo is here:

https://github.com/Greenstand/treetracker-airflow-dags

Greenstand has a dev and prod Kubernetes cluster running on DigitalOcean. dev / prod Airflow is installed on these Kubernetes clusters using a Helm Chart and configured using Ansible. You can read up on these technologies here:
- https://www.digitalocean.com/
- https://kubernetes.io/
- https://helm.sh/
- https://www.ansible.com/

The main Ansible playbook to configure Airflow is here:

https://github.com/Greenstand/treetracker-infrastructure/blob/master/airflow/roles/airflow/tasks/main.yml

To modify the Airflow installation, please see the steps below.

#### Install tools
The below instructions are for macOS:
1. Install doctl https://docs.digitalocean.com/reference/doctl/how-to/install/
- `brew install doctl`
2. Install helm 3
- `brew install helm`
3. Install ansible
- `sudo pip install --user ansible`
- `ansible-galaxy collection install community.kubernetes`

#### Access Kubernetes cluster UI
To access the dev Kubernetes cluster UI, first get an access token to the dev Kubernetes cluster by asking in the Greenstand automations-working-group Slack channel. Then:
- `doctl auth init --context dev-k8s-treetracker`
- `doctl auth list`
- `doctl auth switch --context dev-k8s-treetracker`
- `doctl auth list`

To access the dev Kubernetes cluster UI:
https://kubernetes.io/docs/tasks/access-application-cluster/web-ui-dashboard/
- `kubectl apply -f https://raw.githubusercontent.com/kubernetes/dashboard/v2.7.0/aio/deploy/recommended.yaml`
- `kubectl proxy`

You can now go to
http://localhost:8001/api/v1/namespaces/kubernetes-dashboard/services/https:kubernetes-dashboard:/proxy/#/login
- input the access token to log in
- Don't forget to change the namespace to airflow in the UI

#### Connect and install helm chart using ansible
1. Use `doctl auth init` and pass your access token if you haven't already
2. Save the kubeconfig relevant to the cluster:
- `doctl kubernetes cluster kubeconfig save dev-k8s-treetracker`
3. Switch to the context if not already switched:
- `kubectl config set-context do-sfo2-dev-k8s-treetracker --namespace=airflow` 
3. Run ansible to install helm chart and updated configurations:
- Fork this repo.
- Clone the fork to your local system.
  - `cd ~/Greenstand/git/`
  - `git clone git@github.com:{your github profile name}/treetracker-infrastructure.git`
- `cd ~/Greenstand/git/treetracker-infrastructure/airflow`
- `ansible-playbook airflow-playbook.yml -i environments/development`

Note the specific environment you are running against. In this particular command, you are running against the **development** environment. This instruction deploys any changes the airflow-web, airflow-worker, airflow-sync-user, etc. pods on the (dev) k8s cluster.

#### Notes
1. You can view the relevant contexts using kubectl config view | grep treetracker 2-4 can be done using ./monitoring/doctl_setup.sh CLUSTER_NAME, e.g. ./monitoring/doctl_setup.sh do-sfo2-dev-k8s-treetracker
2. To add new users & passwords to the Airflow installations, please see:
https://github.com/Greenstand/treetracker-airflow-dags/issues/92
This is a good introduction to Secrets & SealedSecrets on Kubernetes and how to deploy them to Kubernetes using Ansible playbooks and Helm charts.


#### Troubleshoot missing task logs

In the Airflow UI, record the DAG ID, task ID, run ID, attempt number, task
hostname, and exact log error. Use the worker for that attempt, since a retry
may have run on a different pod. Start in dev where possible.

```bash
context=do-sfo2-dev-k8s-treetracker
kubectl --context "$context" -n airflow get pods -o wide
kubectl --context "$context" -n airflow get events --sort-by=.lastTimestamp
```

Set `worker_pod` to the pod that ran the attempt, if it still exists.
`kubectl logs` shows container output, which can explain a restart or eviction
even when the individual Airflow task log is missing.

```bash
kubectl --context "$context" -n airflow describe pod "$worker_pod"
kubectl --context "$context" -n airflow logs "$worker_pod" -c airflow-worker --timestamps
# Run this if the worker container restarted and the pod still exists.
kubectl --context "$context" -n airflow logs "$worker_pod" -c airflow-worker --previous --timestamps
```

- If the worker restarted or was evicted, look for `OOMKilled`, eviction, or
  node-pressure events around the failure time. Capture the termination reason
  before Kubernetes rotates the evidence.
- If the worker is running and the UI reports a served-log timeout or hostname
  error, check whether that hostname still resolves from the Airflow web pod
  and whether the worker log server is reachable.
- If logs disappear after a worker pod is replaced, check the effective log
  settings. This repository does not set up remote logging or override
  `logs.persistence.enabled`, which defaults to `false` in chart 8.5.2.
  A live Helm override may differ. The chart requires a `ReadWriteMany` volume
  for shared persistence, so verify the storage class before enabling it.
  [Chart 8.5.2 values](https://github.com/airflow-helm/charts/blob/airflow-8.5.2/charts/airflow/values.yaml)

Set `web_pod` to a running Airflow web pod and check the effective Airflow
configuration without dumping credentials:

```bash
kubectl --context "$context" -n airflow exec "$web_pod" -c airflow-web -- \
  airflow config get-value logging remote_logging
kubectl --context "$context" -n airflow exec "$web_pod" -c airflow-web -- \
  airflow config get-value logging base_log_folder
kubectl --context "$context" -n airflow get pvc
```

If changing log storage in dev, verify that the UI displays a known task
attempt's log before and after the worker pod is replaced.
