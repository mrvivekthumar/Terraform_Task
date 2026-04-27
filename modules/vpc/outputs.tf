# Outputs for VPC module
output "vpc_id" {
  value       = aws_vpc.main.id
}

# Outputs for public subnets
output "public_subnets_ids" {
  value       = "${aws_subnet.public-subnets.*.id}"
}

# Outputs for private subnets
output "private_subnets_ids" {
  value       = "${aws_subnet.private-subnets.*.id}"
}

# Outputs for IGW Gateway
output "igw_id" {
  value       = aws_internet_gateway.igw.id
}

# Outputs for NAT Gateway
output "natgw_id" {
  value       = aws_nat_gateway.natgw.id
}