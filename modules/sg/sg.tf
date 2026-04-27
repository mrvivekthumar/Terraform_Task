resource "aws_security_group" "alb_sg" {
  name   = "${var.vpc_name}-alb-sg"
  vpc_id = var.vpc_id
}

resource "aws_security_group" "ec2_sg" {
  name   = "${var.vpc_name}-ec2-sg"
  vpc_id = var.vpc_id
}

locals {
  alb_ports = [80, 443]
}

resource "aws_vpc_security_group_ingress_rule" "alb_http" {
  for_each          = toset([for p in local.alb_ports : tostring(p)])
  security_group_id = aws_security_group.alb_sg.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = each.value
  to_port           = each.value
  ip_protocol       = "tcp"

  tags = {
    Name = "allow-http"
  }
}

resource "aws_vpc_security_group_egress_rule" "alb_to_ec2" {
  security_group_id            = aws_security_group.alb_sg.id
  description                  = "Allow traffic to EC2 instances"
  from_port                    = 80
  to_port                      = 80
  ip_protocol                  = "tcp"
  referenced_security_group_id = aws_security_group.ec2_sg.id

  tags = {
    Name = "allow-to-ec2"
  }
}

resource "aws_vpc_security_group_ingress_rule" "ec2_from_alb" {
  security_group_id            = aws_security_group.ec2_sg.id
  description                  = "Allow HTTP from ALB"
  from_port                    = 80
  to_port                      = 80
  ip_protocol                  = "tcp"
  referenced_security_group_id = aws_security_group.alb_sg.id

  tags = {
    Name = "allow-from-alb"
  }
}

resource "aws_vpc_security_group_egress_rule" "allow_all_out" {
  for_each = {
    alb = aws_security_group.alb_sg.id
    ec2 = aws_security_group.ec2_sg.id
  }
  security_group_id = each.value
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1" # All protocols

  tags = {
    Name = "allow-all-outbound"
  }
}

