#!/bin/bash
set -euo pipefail

sudo dnf update -y
sudo dnf install -y ansible-core git python3-boto3

aws --version

sudo install -d -m 700 -o ec2-user -g ec2-user /home/ec2-user/.ssh
aws ssm get-parameter \
    --name "/terraform-aws-ansible-project/ansible/ssh-private-key" \
    --with-decryption \
    --query "Parameter.Value" | tee ~/.ssh/aws-key.pem >/dev/null
sudo chown ec2-user:ec2-user /home/ec2-user/.ssh/aws-key.pem
sed -i 's/^"//; s/"$//; s/\\n/\n/g; s/\r$//' ~/.ssh/aws-key.pem
sudo chmod 600 /home/ec2-user/.ssh/aws-key.pem


ansible-galaxy collection install community.docker amazon.aws

git clone https://github.com/AvivAbachi/terraform-aws-ansible-project.git
cd terraform-aws-ansible-project/ansible

ansible-inventory -i inventory_aws_ec2.yml --graph

ansible-playbook -i inventory_aws_ec2.yml playbooks/install.yml

API_BASE_URL=http://$(aws elbv2 describe-load-balancers --names backend-alb --query "LoadBalancers[0].DNSName" --output text --region us-east-1) \ 
  ansible-playbook -i inventory_aws_ec2.yml playbooks/deploy.yml
