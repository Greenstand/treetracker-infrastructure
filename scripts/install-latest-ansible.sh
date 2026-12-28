#!/bin/bash
set -e

sudo add-apt-repository universe
sudo apt-get update
sudo apt-get install libffi-dev libssl-dev software-properties-common --yes
sudo apt-get install node-gyp npm --yes
helm_installer=$(mktemp)
trap 'rm -f "$helm_installer"' EXIT
curl -fsSL -o "$helm_installer" https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3
bash "$helm_installer"

sudo apt-get install python3-dev python3-pip python3-docker --yes
pip3 install ansible docker --upgrade
ansible-galaxy collection install community.kubernetes
pip3 install --upgrade --user openshift
