resource "aws_iam_user" "terraform-project" {
  name          = "terraform-project"
  path          = "/system/"
  force_destroy = true
}

data "aws_iam_policy_document" "ec2_assume_role" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }

    actions = ["sts:AssumeRole"]
  }
}

resource "aws_iam_role" "ecr_repository" {
  path               = "/"
  assume_role_policy = data.aws_iam_policy_document.ec2_assume_role.json
}

resource "aws_iam_role" "ansible_controller" {
  path               = "/"
  assume_role_policy = data.aws_iam_policy_document.ec2_assume_role.json
}

resource "aws_iam_role_policy_attachment" "ecr_pull" {
  role       = aws_iam_role.ecr_repository.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
}

resource "aws_iam_role_policy" "ansible_controller" {
  name = "ansible-controller"
  role = aws_iam_role.ansible_controller.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      { Effect = "Allow", Action = ["ec2:DescribeInstances"], Resource = "*" },
      { Effect = "Allow", Action = ["elasticloadbalancing:DescribeLoadBalancers"], Resource = "*" },
      { Effect = "Allow", Action = ["ssm:GetParameter"], Resource = aws_ssm_parameter.ansible_ssh_private_key.arn }
    ]
  })
}

resource "aws_iam_instance_profile" "ecr_profile" {
  role = aws_iam_role.ecr_repository.name
}

resource "aws_iam_instance_profile" "ansible_controller" {
  role = aws_iam_role.ansible_controller.name
}
