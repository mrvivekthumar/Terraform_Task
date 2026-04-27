resource "aws_subnet" "public-subnets" {

  count             = length(var.public_cidr_block)
  vpc_id            = aws_vpc.main.id
  cidr_block        = element(var.public_cidr_block, count.index)
  availability_zone = element(var.public_availability_zones, count.index)
  map_public_ip_on_launch = true
  
  tags = {
    Name        = "${var.vpc_name}_Public_Subnet_${count.index + 1}"
  }
}
