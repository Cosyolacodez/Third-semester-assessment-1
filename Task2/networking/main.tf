##create a vpc


data "aws_availability_zones" "available" {}
resource "aws_vpc" "my_vpc" {
  cidr_block = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true  
    tags = {
        Name = "my_vpc"
    }
}

##create an internet gateway
resource "aws_internet_gateway" "my_igw" {
  vpc_id = aws_vpc.my_vpc.id
    tags = {
        Name = "my_igw"
    }
}

##create a public subnet
resource "aws_subnet" "my_public_subnet" {
    count = length(var.public_subnet_cidrs)
  vpc_id            = aws_vpc.my_vpc.id
  cidr_block        = var.public_subnet_cidrs[count.index]
  availability_zone = data.aws_availability_zones.available.names[count.index]
  map_public_ip_on_launch = true
    tags =  {
        Name = "my_public_subnet"
    }
    
  }

##create a private  subnet
resource "aws_subnet" "my_private_subnet" {
  count = length(var.private_cidrs)
  vpc_id            = aws_vpc.my_vpc.id
  cidr_block        = var.private_cidrs[count.index]
  availability_zone = data.aws_availability_zones.available.names[count.index]
  map_public_ip_on_launch = true
    tags =  {
        Name = "my_private_subnet"
    }
    
  }

##create a route table
resource "aws_route_table" "my_route_table" {
  vpc_id = aws_vpc.my_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.my_igw.id
  }

  ## associate the route table with the public subnet
    tags = {
        Name = "my_route_table"
    }
}

resource "aws_route_table_association" "a" {
  count          = length(var.public_subnet_cidrs)
  subnet_id      = aws_subnet.my_public_subnet[count.index].id
  route_table_id = aws_route_table.my_route_table.id
}

##eip
resource "aws_eip" "my_eip" {
  count      = length(var.private_cidrs)
    tags = {
        Name = "my_eip"
    }
}

##nat gateway
resource "aws_nat_gateway" "my_nat_gw" {
  count         = length(var.private_cidrs)
  allocation_id = aws_eip.my_eip[count.index].id
  subnet_id     = aws_subnet.my_public_subnet[count.index].id
    tags = {
        Name = "my_nat_gw"
    }
  depends_on = [aws_internet_gateway.my_igw]
}  

##private route table
resource "aws_route_table" "my_private_route_table" {
    count = length(var.private_cidrs)
  vpc_id = aws_vpc.my_vpc.id    
    tags = {
        Name = "my_private_route_table"
    }   
}

##create a subnet for our database
resource "aws_subnet" "my_db_subnet" {
    count = length(var.database_cidrs)
  cidr_block        = var.database_cidrs[count.index]
  availability_zone = data.aws_availability_zones.available.names[count.index]
  map_public_ip_on_launch = false
    tags =  {
        Name = "my_db_subnet"
    }
  vpc_id            = aws_vpc.my_vpc.id
  
  
}

##create a route table for our database_subnet
resource "aws_route_table" "my_db_route_table" {
    count = length(var.database_cidrs)
  vpc_id = aws_vpc.my_vpc.id    
    tags = {
        Name = "my_db_route_table"
    }   
}