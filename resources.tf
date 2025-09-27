#Create VPC
resource "aws_vpc" "vpc_block" {
    cidr_block = "10.10.0.0/16"
    instance_tenancy = "default"
    tags = {
      "Name" = "vpc_name"
    }
  
}

#Create public and private subnet
resource "aws_subnet" "public_subnet_block" {
  vpc_id = aws_vpc.vpc_block.id
  tags = {
    "Name" = "Subnet1-public"
  }
  map_public_ip_on_launch = true
  cidr_block = "10.10.2.0/24"
  availability_zone = "ap-southeast-1a"
  
}

resource "aws_subnet" "private_subnet_block" {
  vpc_id = aws_vpc.vpc_block.id
  tags = {
    "Name" = "Subnet2-private"
  }
  map_public_ip_on_launch = false
  cidr_block = "10.10.1.0/25"
  availability_zone = "ap-southeast-1b"
  
}

#Create internet gateway
resource "aws_internet_gateway" "igw" {
  tags = {
    "Name" = "Internet-gateway"
  }
  vpc_id = aws_vpc.vpc_block.id
  
}

#Create EIP
resource "aws_eip" "Elastic_IP_Name" {        #Here,EIP will be use for NAT gateway
   domain = "vpc"                             #domain - tells AWS where the Elastic IP (EIP) will be used
}                                             #EIP is allocated the VPC,It can be attached to resources in the VPC, like NAT Gateway    

#Create nat gateway
resource "aws_nat_gateway" "ngw" {
  tags = {
    "Name" = "NAT-gateway"
  }
  subnet_id = aws_subnet.public_subnet_block.id
  allocation_id = aws_eip.Elastic_IP_Name.id
  
}

#Create security group
resource "aws_security_group" "SG_Block" {
  tags = {
    "Name" = "Security_Name"
  }
  description = "Allow SSH and HTTP"
  vpc_id = aws_vpc.vpc_block.id
  ingress  {                               #Inbound
    from_port  = 22
    to_port    = 22
    protocol   = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  ingress  {                               #Inbound
    from_port  = 80
    to_port    = 80
    protocol   = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  egress  {                                #Outbound
    from_port = 0
    to_port = 0 
    cidr_blocks = ["0.0.0.0/0"]
    protocol = "-1"
  }
  
}

#Create bastion server and private server
resource "aws_instance" "Bastion_server_Block" {
  ami = "ami-05fd46f12b86c4a6c"
  instance_type = "t2.micro"
  subnet_id = aws_subnet.public_subnet_block.id
  vpc_security_group_ids = [aws_security_group.SG_Block.id]
  key_name = "linux-server"
  tags = {
    "Name" = "Bastion_Server"
  }

}
resource "aws_instance" "Private_server_Block" {
  ami = "ami-05fd46f12b86c4a6c"
  instance_type = "t2.micro"
  subnet_id = aws_subnet.private_subnet_block.id
  vpc_security_group_ids = [aws_security_group.SG_Block.id]
  key_name = "linux-server"
  tags = {
    "Name" = "Private_Server"
  }

}

#Create public and private route table
resource "aws_route_table" "public_rt" {            #every VPC gets a default route table when it’s created
  vpc_id = aws_vpc.vpc_block.id                     #So why do we explicitly create a public route table
  tags = {                                          #But in real-world practice, people avoid changing the default route table because
    "Name" = "PUBLIC_RT"                            #It’s not always clear which subnets are associated by default.
  }
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }

}
resource "aws_route_table" "private_rt" {
  vpc_id = aws_vpc.vpc_block.id
  tags = {
    "Name" = "PRIVATE_RT"
  }
  route {
    cidr_block = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.ngw.id
  }
}

#Route table associate to subnet accordingly
#It ensures that the public subnet is only using the public route table
resource "aws_route_table_association" "public_association" {
  subnet_id = aws_subnet.public_subnet_block.id
  route_table_id = aws_route_table.public_rt.id
  
}

resource "aws_route_table_association" "private_associaton" {
  subnet_id = aws_subnet.private_subnet_block.id
  route_table_id = aws_route_table.private_rt.id
  
}