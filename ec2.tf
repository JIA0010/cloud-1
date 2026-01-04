resource "aws_security_group" "ec2_42" {
  name        = "42_ec2"
  description = "allow http and https inbound traffic"
  vpc_id      = aws_vpc.vpc_42.id
}

resource "aws_security_group_rule" "ssh" {
  security_group_id = aws_security_group.ec2_42.id
  type              = "ingress"
  from_port         = 22
  to_port           = 22
  protocol          = "tcp"
  cidr_blocks       = ["10.197.171.20/32"]
}

resource "aws_security_group_rule" "http" {
  security_group_id = aws_security_group.ec2_42.id
  type              = "ingress"
  from_port         = 80
  to_port           = 80
  protocol          = "tcp"
  cidr_blocks       = ["10.197.171.20/32"]
}

resource "aws_security_group_rule" "https" {
  security_group_id = aws_security_group.ec2_42.id
  type              = "ingress"
  from_port         = 443
  to_port           = 443
  protocol          = "tcp"
  cidr_blocks       = ["10.197.171.20/32"]
}

resource "aws_security_group_rule" "outbound" {
  security_group_id = aws_security_group.ec2_42.id
  type              = "egress"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  cidr_blocks       = ["0.0.0.0/0"]
}

locals {
  public_key_file  = "./.key/42_ec2_iac_key.id_rsa.pub"
  private_key_file = "./.key/42_ec2_iac_key.id_rsa"
}

resource "tls_private_key" "keygen" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "local_file" "private_key_pem" {
  filename = local.private_key_file
  content  = tls_private_key.keygen.private_key_pem
  provisioner "local-exec" {
    command = "chmod 600 ${local.private_key_file}"
  }
}

resource "local_file" "public_key_pem" {
  filename = local.public_key_file
  content  = tls_private_key.keygen.public_key_openssh
  provisioner "local-exec" {
    command = "chmod 600 ${local.public_key_file}"
  }
}

resource "aws_key_pair" "keypair_42" {
  key_name   = "ec2-keypair-42"
  public_key = tls_private_key.keygen.public_key_openssh
}


# # 1. Ubuntu 20.04の最新AMI情報を自動取得する設定
# data "aws_ami" "ubuntu" {
#   most_recent = true
#   owners      = ["099720109477"] # Canonical (Ubuntuの発行元ID)

#   filter {
#     name   = "name"
#     values = ["ubuntu/images/hvm-ssd/ubuntu-focal-20.04-amd64-server-*"]
#   }

#   filter {
#     name   = "virtualization-type"
#     values = ["hvm"]
#   }
# }

# 2. EC2インスタンスの定義
resource "aws_instance" "instance_42" {
  # ここを変更: 上記で取得したAMIのIDを自動参照させる
  ami = "ami-0836e97b3d843dd82"

  instance_type               = "t3.micro"
  subnet_id                   = aws_subnet.subnet-1a_42.id
  vpc_security_group_ids      = [aws_security_group.ec2_42.id]
  key_name                    = aws_key_pair.keypair_42.key_name
  associate_public_ip_address = true

  tags = {
    Name = "ec2_instance_42"
  }
}

resource "aws_eip" "eip_42" {
  instance = aws_instance.instance_42.id
  domain   = "vpc"

  tags = {
    Name = "42_ec2_eip"
  }

}