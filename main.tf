#-------------------------------------
############ VPC Resource ############
#-------------------------------------
resource "aws_vpc" "vpc" {
  cidr_block           = var.cidr
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = "${var.prefix}-vpc"
  }
}

#----------------------------------------
############ Subnet Resource ############
#----------------------------------------
resource "aws_subnet" "subnet" {
  vpc_id                  = aws_vpc.vpc.id
  cidr_block              = var.cidr
  map_public_ip_on_launch = true
  availability_zone       = var.availability_zone

  tags = {
    Name = "${var.prefix}-subnet"
  }
}

#-----------------------------------------
############ Internet Gateway ############
#-----------------------------------------
resource "aws_internet_gateway" "gateway" {
  vpc_id = aws_vpc.vpc.id

  tags = {
    Name = "${var.prefix}-gateway"
  }
}

#---------------------------------------------
############ Route Table Resource ############
#---------------------------------------------
resource "aws_route_table" "route_table" {
  vpc_id = aws_vpc.vpc.id

  tags = {
    Name = "${var.prefix}-route_table"
  }
}

#---------------------------------------
############ Route Resource ############
#---------------------------------------
resource "aws_route" "route" {
  route_table_id         = aws_route_table.route_table.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.gateway.id
}

#------------------------------------------------
############ Route Table Association ############
#------------------------------------------------
resource "aws_route_table_association" "rta" {
  subnet_id      = aws_subnet.subnet.id
  route_table_id = aws_route_table.route_table.id
}

#---------------------------------------
############ Security Group ############
#---------------------------------------
resource "aws_security_group" "sg" {
  name   = "${var.prefix}-security_group"
  vpc_id = aws_vpc.vpc.id

  ingress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = var.local_ip
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.prefix}-security_group"
  }
}

#------------------------------------------
############ Key Pair Resource ############
#------------------------------------------
resource "aws_key_pair" "ssh_key" {
  key_name   = "${var.prefix}-key"
  public_key = file("${path.module}/.ssh/${var.prefix}-key.pub")
}

#-------------------------------------
############ EC2 Resource ############
#-------------------------------------
resource "aws_instance" "ec2" {
  ami                    = var.ami
  instance_type          = var.instance_type
  key_name               = aws_key_pair.ssh_key.key_name
  vpc_security_group_ids = [aws_security_group.sg.id]
  subnet_id              = aws_subnet.subnet.id
  user_data              = file("${path.module}/update.sh")

  tags = {
    Name = "${var.prefix}-instance"
  }
}