# ─────────────────────────────────────────────
# Root Module — wires together all child modules
# ─────────────────────────────────────────────

module "vpc" {
  source = "./modules/vpc"

  project_name       = var.project_name
  environment        = var.environment
  vpc_cidr           = var.vpc_cidr
  public_subnet_cidr = var.public_subnet_cidr
  aws_region         = var.aws_region
}

module "ec2" {
  source = "./modules/ec2"

  project_name     = var.project_name
  environment      = var.environment
  subnet_id        = module.vpc.public_subnet_id
  vpc_id           = module.vpc.vpc_id
  instance_type    = var.instance_type
  key_pair_name    = var.key_pair_name
  ssh_allowed_cidr = var.ssh_allowed_cidr
}

module "s3" {
  source = "./modules/s3"

  project_name       = var.project_name
  environment        = var.environment
  s3_app_bucket_suffix = var.s3_app_bucket_suffix
}
