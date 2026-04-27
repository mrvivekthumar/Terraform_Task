variable "vpc_id" {
  description = "ID of the VPC where security groups will be created"
  type        = string
}

variable "vpc_name" {
  description = "Name of the VPC (used for naming security groups)"
  type        = string
}