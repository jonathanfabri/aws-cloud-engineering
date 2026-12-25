module "kms" {
  source = "./modules/kms"

  project_name  = var.project_name
  environment   = var.environment
  key_admin_arn = var.key_admin_arn
  key_user_arns = var.key_user_arns
}
module "s3" {
  source = "./modules/s3"

  project_name                      = var.project_name
  environment                       = var.environment
  bucket_name                       = var.bucket_name
  kms_key_arn                       = module.kms.key_arn
  noncurrent_version_retention_days = var.noncurrent_version_retention_days
}
module "network" {
  source = "./modules/network"

  project_name         = var.project_name
  environment          = var.environment
  vpc_cidr             = var.vpc_cidr
  private_subnet_cidrs = var.private_subnet_cidrs
}
module "aurora" {
  source = "./modules/aurora"

  project_name               = var.project_name
  environment                = var.environment
  kms_key_arn                = module.kms.key_arn
  private_subnet_ids         = module.network.private_subnet_ids
  database_security_group_id = module.network.database_security_group_id

  database_name           = var.database_name
  master_username         = var.master_username
  instance_class          = var.instance_class
  instance_count          = var.instance_count
  backup_retention_period = var.backup_retention_period
  deletion_protection     = var.deletion_protection
}
module "secrets_manager" {
  source = "./modules/secrets-manager"

  secret_arn             = module.aurora.master_user_secret_arn
  allowed_principal_arns = var.allowed_principal_arns
}