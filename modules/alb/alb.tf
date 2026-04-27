resource "aws_lb" "main_alb" {
  name                       = var.alb_name
  internal                   = false
  load_balancer_type         = "application"
  subnets                    = var.public_subnets_ids
  enable_deletion_protection = false
  security_groups            = [var.alb_sg_id]
  tags = {
    Name = "${var.alb_name}"
  }
}

resource "aws_lb_target_group" "test_tg" {
  name        = var.target_group_name
  port        = 80
  protocol    = "HTTP"
  vpc_id      = var.vpc_id
  target_type = "instance"

  health_check {
    path                = "/"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 2
    matcher             = "200"
  }
}
