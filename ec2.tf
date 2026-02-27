# Security Group for EC2 (Allow SSH, HTTP, HTTPS)
resource "aws_security_group" "cloud1_sg" {
  name        = "cloud1_security_group"
  description = "Security group for Cloud-1 WordPress deployment"
  vpc_id      = aws_vpc.vpc_cloud1.id

  # SSH access
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # HTTP
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # HTTPS
  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Docker communication (internal container to container)
  ingress {
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [aws_security_group.cloud1_sg.id]
  }

  # Outbound traffic
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "cloud1_sg"
  }
}

# Ubuntu 20.04 LTS AMI in Tokyo region
data "aws_ami" "ubuntu_20_04" {
  most_recent = true
  owners      = ["099720109477"] # Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-focal-20.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# EC2 Instances
resource "aws_instance" "cloud1" {
  count                = var.instance_count
  ami                  = data.aws_ami.ubuntu_20_04.id
  instance_type        = var.instance_type
  subnet_id            = aws_subnet.public_subnet_1a.id
  iam_instance_profile = aws_iam_instance_profile.cloud1_profile.name
  security_groups      = [aws_security_group.cloud1_sg.id]

  # User data script to run initial setup
  user_data = base64encode(file("${path.module}/scripts/init.sh"))

  tags = {
    Name = "cloud1_wordpress_${count.index + 1}"
  }

  root_block_device {
    volume_type = "gp3"
    volume_size = 20
    encrypted   = false
  }
}

# IAM Role for EC2 (for accessing S3, CloudWatch, etc.)
resource "aws_iam_role" "cloud1_role" {
  name = "cloud1_ec2_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })
}

# IAM Instance Profile
resource "aws_iam_instance_profile" "cloud1_profile" {
  name = "cloud1_instance_profile"
  role = aws_iam_role.cloud1_role.name
}
