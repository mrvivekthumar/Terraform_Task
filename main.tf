module "vpc" {
  source                     = "./modules/vpc"
  vpc_name                   = var.vpc_name
  vpc_cidr                   = var.vpc_cidr
  public_cidr_block          = var.public_cidr_block
  private_cidr_block         = var.private_cidr_block
  public_availability_zones  = var.public_availability_zones
  private_availability_zones = var.private_availability_zones
}

module "sg" {
  source   = "./modules/sg"
  vpc_id   = module.vpc.vpc_id
  vpc_name = var.vpc_name
}

module "alb" {
  source             = "./modules/alb"
  alb_name           = var.alb_name
  public_subnets_ids = module.vpc.public_subnets_ids
  vpc_id             = module.vpc.vpc_id
  alb_sg_id          = module.sg.alb_sg_id
  target_group_name  = var.target_group_name
  domain_name        = var.domain_name
  certificate_arn    = var.certificate_arn
}



module "asg" {
  source                 = "./modules/asg"
  autoscaling_group_name = var.autoscaling_group_name
  launch_template_name   = var.launch_template_name
  ami_id                 = var.ami_id
  instance_type          = var.instance_type
  private_subnets_ids    = module.vpc.private_subnets_ids
  ec2_sg_id              = module.sg.ec2_sg_id
  target_group_arn       = module.alb.target_group_arn
  desired_capacity       = var.desired_capacity
  max_size               = var.max_size
  min_size               = var.min_size
  user_data              = var.user_data

  depends_on = [module.alb]
}
