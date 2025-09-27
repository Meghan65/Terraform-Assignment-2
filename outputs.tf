output "vpc_id" {
    description = "This is VPC ID"
    value = aws_vpc.vpc_block.id
}
output "public_subnet_id" {
    description = "This is public subnet id"
    value = aws_subnet.public_subnet_block.id
}
output "private_subnet_id" {
    description = "This is private subnet id"
    value = aws_subnet.private_subnet_block.id
}
output "internet_gateway_id" {
    description = "This is internet gateway id"
    value = aws_internet_gateway.igw.id
}
output "nat_gateway_id" {
    description = "This is nat gateway id"
    value = aws_nat_gateway.ngw.id
}
output "bastion_server" {
    description = "This is bastion server IP "
    value = aws_instance.Bastion_server_Block.public_ip
}
output "private_server" {
    description = "This is private server IP"
    value = aws_instance.Private_server_Block.private_ip
}

