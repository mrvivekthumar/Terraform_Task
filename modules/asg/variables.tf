variable "launch_template_name" {
  description = "The name of the launch template, used for naming resources."
  type        = string
}

variable "ami_id" {
  description = "AMI ID for the EC2 instances in the Auto Scaling Group"
  type        = string
}

variable "instance_type" {
  description = "Instance type for the EC2 instances in the Auto Scaling Group"
  type        = string
}

variable "ec2_sg_id" {
  description = "Security Group ID for the EC2 instances in the Auto Scaling Group"
  type        = string
}

variable "user_data" {
  description = "User data for the EC2 instances in the Auto Scaling Group"
  type        = string
}

variable "autoscaling_group_name" {
  description = "The name of the auto scaling group, used for naming resources."
  type        = string
}

variable "desired_capacity" {
  description = "Desired capacity for the Auto Scaling Group"
  type        = number
}

variable "max_size" {
  description = "Maximum size for the Auto Scaling Group"
  type        = number
}

variable "min_size" {
  description = "Minimum size for the Auto Scaling Group"
  type        = number
}

variable "private_subnets_ids" {
  description = "List of private subnet IDs where the Auto Scaling Group will launch instances"
  type        = list(string)
}

variable "target_group_arn" {
    description = "ARN of the ALB Target Group to attach the Auto Scaling Group to"
    type        = string
}
