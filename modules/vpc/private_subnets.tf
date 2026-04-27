resource "aws_subnet" "private-subnets" {

  count             = length(var.private_cidr_block)
  vpc_id            = aws_vpc.main.id
  cidr_block        = element(var.private_cidr_block, count.index)
  availability_zone = element(var.private_availability_zones, count.index)

  tags = {
    Name = "${var.vpc_name}_Private_Subnet_${count.index + 1}"
  }
}
