
# 1. Fetch existing default VPC
data "aws_vpc" "default" {
  default = true
}


data "aws_subnets" "public" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }

  filter {
    name   = "map-public-ip-on-launch"
    values = ["true"]
  }
}


# 4. Security group for EC2 instances
resource "aws_security_group" "ec2-sg" {
  name        = "-ec2-sg"
  description = "Security group for Terraform drift lab"
  vpc_id      = data.aws_vpc.default.id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(
    var.common_tags,
    {
      Name = "${var.instance_name}-ec2-sg"
    }
  )

}

# 5. IAM Role for EC2 instance
resource "aws_iam_role" "ec2_role" {
  name = "ec2-admin-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })

  tags = var.common_tags
}


resource "aws_iam_role_policy_attachment" "admin" {
  role = aws_iam_role.ec2_role.name

  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}


resource "aws_iam_instance_profile" "ec2_profile" {
  name = "ec2-instance-profile"
  role = aws_iam_role.ec2_role.name
}


resource "aws_instance" "ec2" {
  ami                         = "ami-000d209a4fc9822c4"
  instance_type               = var.instance_type
  associate_public_ip_address = true
  subnet_id                   = data.aws_subnets.public.ids[0]


  vpc_security_group_ids = [
    aws_security_group.ec2-sg.id
  ]

  iam_instance_profile = aws_iam_instance_profile.ec2_profile.name

  root_block_device {
    volume_size           = 20
    volume_type           = "gp3"
    encrypted             = true
    delete_on_termination = true
  }

  user_data = <<-EOF
    #!/bin/bash
    set -e


    # Install kOps
    KOPS_VERSION=$(curl -s https://api.github.com/repos/kubernetes/kops/releases/latest | grep tag_name | cut -d '"' -f 4)

    curl -Lo /tmp/kops https://github.com/kubernetes/kops/releases/download/$${KOPS_VERSION}/kops-linux-amd64

    chmod +x /tmp/kops
    mv /tmp/kops /usr/local/bin/kops

    # Install kubectl
    KUBECTL_VERSION=$(curl -L -s https://dl.k8s.io/release/stable.txt)

    curl -LO https://dl.k8s.io/release/$${KUBECTL_VERSION}/bin/linux/amd64/kubectl

    chmod +x kubectl
    mv kubectl /usr/local/bin/kubectl
    
    export KOPS_STATE_STORE=s3://venkatesh_dem1
    
    # Verify installations
    kops version
    kubectl version --client
  EOF



  depends_on = [
    aws_iam_role_policy_attachment.admin
  ]

  tags = merge(
    var.common_tags,
    {
      Name = var.instance_name
    }
  )
}
