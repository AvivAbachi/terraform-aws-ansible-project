#!/bin/bash
set -euo pipefail

dnf update -y
dnf install -y ansible-core awscli2 git python3-boto3

install -d -m 700 /root/.ssh
aws ssm get-parameter \
  --name "${ssh_key_parameter}" \
  --with-decryption \
  --query 'Parameter.Value' \
  --output text > /root/.ssh/aws-key.pem
chmod 600 /root/.ssh/aws-key.pem

ansible-galaxy collection install community.docker amazon.aws

git clone https://github.com/AvivAbachi/terraform-aws-ansible-project.git
cd terraform-aws-ansible-project/ansible

ansible-inventory -i inventory_aws_ec2.yml --graph

ansible-playbook -i inventory_aws_ec2.yml playbooks/install.yml

API_BASE_URL=http://$(aws elbv2 describe-load-balancers --names backend-alb --query "LoadBalancers[0].DNSName" --output text --region us-east-1) \ 
  ansible-playbook -i inventory_aws_ec2.yml playbooks/deploy.yml
