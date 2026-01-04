resource "aws_vpc" "vpc_42" {
  cidr_block = "10.0.0.0/16"
  tags = {
    Name = "42_vpc"
  }
}

resource "aws_subnet" "subnet-1a_42" {
  vpc_id                  = aws_vpc.vpc_42.id
  cidr_block              = "10.0.0.0/24"
  availability_zone       = "ap-northeast-1a"
  map_public_ip_on_launch = true
  tags = {
    Name = "42_subnet_1a"
  }
}

resource "aws_subnet" "subnet-1c_42" {
  vpc_id                  = aws_vpc.vpc_42.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "ap-northeast-1c"
  map_public_ip_on_launch = true
  tags = {
    Name = "42_subnet_1c"
  }
}

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.vpc_42.id

  tags = {
    Name = "42_internet_gateway"
  }
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.vpc_42.id
  tags = {
    Name = "42_public_route_table"
  }
}

resource "aws_route" "default_route" {
  route_table_id         = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.igw.id
}

resource "aws_route_table_association" "public-1a" {
  subnet_id      = aws_subnet.subnet-1a_42.id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table_association" "public-1c" {
  subnet_id      = aws_subnet.subnet-1c_42.id
  route_table_id = aws_route_table.public.id
}