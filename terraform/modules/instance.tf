data "aws_ami" "amazon_linux_2023" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-*-kernel-6.1-x86_64"]
  }
}

resource "aws_instance" "ansible" {
  ami                    = data.aws_ami.amazon_linux_2023.id
  instance_type          = "t3.micro"
  vpc_security_group_ids = [aws_security_group.ssh.id]
  subnet_id              = aws_subnet.public_1.id
  key_name               = aws_key_pair.main.key_name
  iam_instance_profile   = aws_iam_instance_profile.ansible_controller.name
  user_data = templatefile("${path.module}/ansible-init.sh", {
    ssh_key_parameter    = aws_ssm_parameter.ansible_ssh_private_key.name
    backend_alb_dns_name = aws_lb.backend.dns_name
  })

  tags = {
    Name = "ansible"
    Role = "ansible"
  }
}

resource "aws_instance" "backend_1" {
  ami                    = data.aws_ami.amazon_linux_2023.id
  instance_type          = "t3.micro"
  vpc_security_group_ids = [aws_security_group.ssh.id, aws_security_group.backend.id]
  subnet_id              = aws_subnet.private_1.id
  key_name               = aws_key_pair.main.key_name
  iam_instance_profile   = aws_iam_instance_profile.ecr_profile.name

  tags = {
    Name            = "backend-1"
    Role            = "backend"
    EfsFileSystemId = aws_efs_file_system.backend_data.id
  }
}

resource "aws_instance" "backend_2" {
  ami                    = data.aws_ami.amazon_linux_2023.id
  instance_type          = "t3.micro"
  vpc_security_group_ids = [aws_security_group.ssh.id, aws_security_group.backend.id]
  subnet_id              = aws_subnet.private_2.id
  key_name               = aws_key_pair.main.key_name
  iam_instance_profile   = aws_iam_instance_profile.ecr_profile.name

  tags = {
    Name            = "backend-2"
    Role            = "backend"
    EfsFileSystemId = aws_efs_file_system.backend_data.id
  }
}

resource "aws_instance" "frontend" {
  ami                         = data.aws_ami.amazon_linux_2023.id
  instance_type               = "t3.micro"
  vpc_security_group_ids      = [aws_security_group.ssh.id, aws_security_group.frontend.id]
  subnet_id                   = aws_subnet.public_2.id
  key_name                    = aws_key_pair.main.key_name
  iam_instance_profile        = aws_iam_instance_profile.ecr_profile.name
  associate_public_ip_address = true

  tags = {
    Name = "frontend"
    Role = "frontend"
  }
}
