# The script to deploy Keycloak on Greenstand Kubernetes cluster

## Prerequisites

- Node.js
- kubectl ? 

### To install prerequisites 

```bash
# install ansible
pip3 install ansible

# install k8s plugin
ansible-galaxy collection install community.kubernetes
```

## Usage

Run this from the repository root.

```bash
./keycloak/deploy.sh
```

Choose an environment and press Enter at the confirmation prompt. The script
checks that the active Kubernetes context matches the environment before it
runs Ansible.


# Troubleshooting

## Error: "changesets check sum: Validation Failed"

This is because of the table: `databasechangelog` in the database, can be solved by cleaning up the whole schema tables.;
