resource "aws_vpc" "main" {
  #checkov:skip=CKV2_AWS_11:Flow logs payants (CloudWatch), evalues en semaine 6
  cidr_block           = "10.0.0.0/16"
  enable_dns_hostnames = true
  tags                 = { Name = "juice-vpc" }
}

# CORRECTION 7 : le pare-feu par defaut du VPC ne laisse rien passer
resource "aws_default_security_group" "default" {
  vpc_id = aws_vpc.main.id
}

resource "aws_subnet" "public" {
  #checkov:skip=CKV_AWS_130:Sous-reseau public necessaire pour tester l'application (load balancer payant)
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.1.0/24"
  map_public_ip_on_launch = true
  tags                    = { Name = "juice-public" }
}

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.main.id
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }
}

resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}
