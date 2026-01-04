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