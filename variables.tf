variable "vpc_name" {
  description = "Name for the VPC"
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
}

variable "public_cidr_block" {
  description = "List of CIDR blocks for public subnets"
  type        = list(string)
}

variable "private_cidr_block" {
  description = "List of CIDR blocks for private subnets"
  type        = list(string)
}

variable "public_availability_zones" {
  description = "List of availability zones for the public subnets"
  type        = list(string)

  validation {
    condition     = length(var.public_availability_zones) == length(var.public_cidr_block)
    error_message = "Number of public AZs must match number of public CIDR blocks."
  }
}

variable "private_availability_zones" {
  description = "List of availability zones for the private subnets"
  type        = list(string)

  validation {
    condition     = length(var.private_availability_zones) == length(var.private_cidr_block)
    error_message = "Number of private AZs must match number of private CIDR blocks."
  }
}

variable "alb_name" {
  description = "Name for the Application Load Balancer"
  type        = string
}

variable "target_group_name" {
  description = "Name of the target group"
  type        = string
}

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

  validation {
    condition     = var.desired_capacity >= var.min_size && var.desired_capacity <= var.max_size
    error_message = "Desired capacity must be between min_size and max_size."
  }
}

variable "max_size" {
  description = "Maximum size for the Auto Scaling Group"
  type        = number
}

variable "min_size" {
  description = "Minimum size for the Auto Scaling Group"
  type        = number
}

variable "domain_name" {
  description = "Domain name for the ALB listener"
  type        = string
}

variable "certificate_arn" {
  description = "ARN of the SSL certificate for HTTPS listener"
  type        = string
}