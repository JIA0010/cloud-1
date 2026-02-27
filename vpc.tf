# VPC Configuration
resource "aws_vpc" "vpc_cloud1" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = "cloud1_vpc"
  }
}

# Public Subnet 1
resource "aws_subnet" "public_subnet_1a" {
  vpc_id                  = aws_vpc.vpc_cloud1.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "ap-northeast-1a"
  map_public_ip_on_launch = true

  tags = {
    Name = "cloud1_public_subnet_1a"
  }
}

# Public Subnet 2
resource "aws_subnet" "public_subnet_1c" {
  vpc_id                  = aws_vpc.vpc_cloud1.id
  cidr_block              = "10.0.2.0/24"
  availability_zone       = "ap-northeast-1c"
  map_public_ip_on_launch = true

  tags = {
    Name = "cloud1_public_subnet_1c"
  }
}

# Private Subnet for Database
resource "aws_subnet" "private_subnet_1a" {
  vpc_id            = aws_vpc.vpc_cloud1.id
  cidr_block        = "10.0.10.0/24"
  availability_zone = "ap-northeast-1a"

  tags = {
    Name = "cloud1_private_subnet_1a"
  }
}

# Internet Gateway
resource "aws_internet_gateway" "igw_cloud1" {
  vpc_id = aws_vpc.vpc_cloud1.id

  tags = {
    Name = "cloud1_igw"
  }
}

# Public Route Table
resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.vpc_cloud1.id

  route {
    destination_cidr_block = "0.0.0.0/0"
    gateway_id             = aws_internet_gateway.igw_cloud1.id
  }

  tags = {
    Name = "cloud1_public_rt"
  }
}

# Attach public subnets to public route table
resource "aws_route_table_association" "public_1a" {
  subnet_id      = aws_subnet.public_subnet_1a.id
  route_table_id = aws_route_table.public_rt.id
}

resource "aws_route_table_association" "public_1c" {
  subnet_id      = aws_subnet.public_subnet_1c.id
  route_table_id = aws_route_table.public_rt.id
}