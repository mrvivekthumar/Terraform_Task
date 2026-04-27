output "alb_arn" {
  value = aws_lb.main_alb.arn
}

output "target_group_arn" {
  value = aws_lb_target_group.test_tg.arn
}

output "alb_dns_name" {
  value       = aws_lb.main_alb.dns_name
}