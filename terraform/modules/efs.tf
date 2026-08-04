resource "aws_security_group" "efs" {
  name        = "efs-security-group"
  description = "Allow NFS access from backend instances"
  vpc_id      = aws_vpc.main.id

  tags = {
    Name = "efs-security-group"
  }
}

resource "aws_vpc_security_group_ingress_rule" "efs_nfs" {
  security_group_id            = aws_security_group.efs.id
  referenced_security_group_id = aws_security_group.backend.id
  ip_protocol                  = "tcp"
  from_port                    = 2049
  to_port                      = 2049

  tags = {
    Name = "efs-nfs-ingress-rule"
  }
}

resource "aws_efs_file_system" "backend_data" {
  encrypted = true

  tags = {
    Name = "backend-data"
  }
}

resource "aws_efs_mount_target" "backend_data_private_1" {
  file_system_id  = aws_efs_file_system.backend_data.id
  subnet_id       = aws_subnet.private_1.id
  security_groups = [aws_security_group.efs.id]
}

resource "aws_efs_mount_target" "backend_data_private_2" {
  file_system_id  = aws_efs_file_system.backend_data.id
  subnet_id       = aws_subnet.private_2.id
  security_groups = [aws_security_group.efs.id]
}

output "backend_efs_file_system_id" {
  description = "EFS file system shared by backend db.json files"
  value       = aws_efs_file_system.backend_data.id
}
