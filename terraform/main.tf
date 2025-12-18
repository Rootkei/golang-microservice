# VPC Module
module "vpc" {
  source = "./modules/vpc"

  project_name         = var.project_name
  environment          = var.environment
  vpc_cidr             = var.vpc_cidr
  availability_zones   = var.availability_zones
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
}

# ECR Module
module "ecr" {
  source = "./modules/ecr"

  project_name = var.project_name
  environment  = var.environment
}

# ECS Module
module "ecs" {
  source = "./modules/ecs"

  project_name      = var.project_name
  environment       = var.environment
  vpc_id            = module.vpc.vpc_id
  public_subnet_ids = module.vpc.public_subnet_ids
  private_subnet_ids = module.vpc.private_subnet_ids
  container_image   = var.container_image
  container_port    = var.container_port
  desired_count     = var.desired_count
  cpu               = var.cpu
  memory            = var.memory
  db_host           = module.rds.endpoint
  db_name           = var.db_name
  db_username       = var.db_username
  db_password       = var.db_password
}

# RDS Module
module "rds" {
  source = "./modules/rds"

  project_name       = var.project_name
  environment        = var.environment
  vpc_id             = module.vpc.vpc_id
  private_subnet_ids = module.vpc.private_subnet_ids
  db_instance_class  = var.db_instance_class
  db_name            = var.db_name
  db_username        = var.db_username
  db_password        = var.db_password
  allowed_security_group_id = module.ecs.ecs_security_group_id
}

# S3 Module for application storage
module "s3" {
  source = "./modules/s3"

  project_name = var.project_name
  environment  = var.environment
}

# EKS Module (Optional)
module "eks" {
  count  = var.enable_eks ? 1 : 0
  source = "./modules/eks"

  project_name         = var.project_name
  environment          = var.environment
  vpc_id               = module.vpc.vpc_id
  private_subnet_ids   = module.vpc.private_subnet_ids
  cluster_version      = var.eks_cluster_version
  node_instance_types  = var.eks_node_instance_types
  desired_size         = var.eks_desired_size
  min_size             = var.eks_min_size
  max_size             = var.eks_max_size
}
