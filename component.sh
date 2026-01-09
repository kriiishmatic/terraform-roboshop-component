#!/bin/bash
component=$1
environment=$2
dnf install -y ansible
repo_url=https://github.com/kriiishmatic/Roles-Ansible-terraform.git
repo_dir=/opt/ansible/
ansible_dir=Roles-Ansible-terraform

mkdir -p /opt/ansible/
mkdir -p /var/log/dynamic/
touch ansible.log
cd $repo_dir
chown ec2-user:ec2-user -R $repo_dir
if [ ! -d $ansible_dir ]; then
  git clone $repo_url
  cd $ansible_dir
  else
  cd $ansible_dir
  git pull
fi

ansible-playbook -i inventory.ini -e "component=${component}" -e "env=${environment}" main.yaml