#!/bin/bash
set -euo pipefail

AWS_REGION="us-east-1"

sudo install -d -m 700 -o ec2-user -g ec2-user /home/ec2-user/.ssh
aws ssm get-parameter \
    --name "/terraform-aws-ansible-project/ansible/ssh-private-key" \
    --with-decryption \
    --query "Parameter.Value" \
    --region "$AWS_REGION" | tee ~/.ssh/aws-key.pem >/dev/null
sudo chown ec2-user:ec2-user /home/ec2-user/.ssh/aws-key.pem
sed -i 's/^"//; s/"$//; s/\\n/\n/g; s/\r$//' ~/.ssh/aws-key.pem
sudo chmod 600 /home/ec2-user/.ssh/aws-key.pem

ansible-galaxy collection install community.docker amazon.aws ansible.posix

cd ansible

ansible-inventory -i inventory_aws_ec2.yml --graph

ansible-playbook -i inventory_aws_ec2.yml playbooks/install.yml

ALB_ARN=$(aws elbv2 describe-target-groups \
  --region us-east-1 \
  --names backend-target-group \
  --query 'TargetGroups[0].LoadBalancerArns[0]' \
  --output text)

API_BASE_URL="http://$(aws elbv2 describe-load-balancers --load-balancer-arns "$ALB_ARN" --query 'LoadBalancers[0].DNSName' --output text --region "$AWS_REGION" )" \
  ansible-playbook -i inventory_aws_ec2.yml playbooks/deploy.yml

