# Security Group

resource "aws_security_group" "ssh" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "ssh-security-group"
  }
}

resource "aws_vpc_security_group_ingress_rule" "ssh" {
  security_group_id = aws_security_group.ssh.id
  ip_protocol       = "tcp"
  from_port         = 22
  to_port           = 22
  cidr_ipv4         = "0.0.0.0/0"

  tags = {
    Name = "ssh-ingress-rule"
  }
}

resource "aws_vpc_security_group_egress_rule" "output_all" {
  security_group_id = aws_security_group.ssh.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = -1

  tags = {
    Name = "ssh-egress-rule"
  }
}

resource "aws_security_group" "frontend" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "frontend-security-group"
  }
}

resource "aws_vpc_security_group_ingress_rule" "frontend_http" {
  security_group_id = aws_security_group.frontend.id
  ip_protocol       = "tcp"
  from_port         = 80
  to_port           = 80
  cidr_ipv4         = "0.0.0.0/0"

  tags = {
    Name = "frontend-http-ingress-rule"
  }
}

resource "aws_security_group" "alb" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "alb-security-group"
  }
}

resource "aws_vpc_security_group_ingress_rule" "alb_http" {
  security_group_id = aws_security_group.alb.id
  ip_protocol       = "tcp"
  from_port         = 80
  to_port           = 80
  cidr_ipv4         = "0.0.0.0/0"

  tags = {
    Name = "alb-http-ingress-rule"
  }
}

resource "aws_security_group" "backend" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "backend-security-group"
  }
}

resource "aws_vpc_security_group_ingress_rule" "backend_app" {
  security_group_id            = aws_security_group.backend.id
  referenced_security_group_id = aws_security_group.alb.id
  ip_protocol                  = "tcp"
  from_port                    = 8080
  to_port                      = 8080

  tags = {
    Name = "backend-app-ingress-rule"
  }
}

resource "aws_vpc_security_group_egress_rule" "alb_to_backend" {
  security_group_id            = aws_security_group.alb.id
  referenced_security_group_id = aws_security_group.backend.id
  ip_protocol                  = "tcp"
  from_port                    = 8080
  to_port                      = 8080

  tags = {
    Name = "alb-to-backend-egress-rule"
  }
}

# Key Pair
resource "tls_private_key" "main" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "aws_key_pair" "main" {
  public_key = tls_private_key.main.public_key_openssh

  tags = {
    Name = "main-key-pair"
  }
}

resource "local_sensitive_file" "aws_key" {
  filename        = "${path.module}/aws-key.pem"
  content         = tls_private_key.main.private_key_pem
  file_permission = "0400"
}

resource "aws_ssm_parameter" "ansible_ssh_private_key" {
  name  = "/terraform-aws-ansible-project/ansible/ssh-private-key"
  type  = "SecureString"
  value = tls_private_key.main.private_key_pem
}
