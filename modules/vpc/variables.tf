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
}

variable "private_availability_zones" {
  description = "List of availability zones for the private subnets"
  type        = list(string)
}