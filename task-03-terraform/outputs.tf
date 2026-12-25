output "kms_key_arn" {
  description = "ARN de la llave KMS creada"
  value       = module.kms.key_arn
}

output "kms_key_id" {
  description = "Identificador de la llave KMS"
  value       = module.kms.key_id
}

output "kms_key_alias" {
  description = "Alias de la llave KMS"
  value       = module.kms.key_alias
}
output "s3_bucket_name" {
  description = "Nombre del bucket de datos financieros"
  value       = module.s3.bucket_name
}

output "s3_bucket_arn" {
  description = "ARN del bucket de datos financieros"
  value       = module.s3.bucket_arn
}
output "vpc_id" {
  description = "Identificador de la VPC"
  value       = module.network.vpc_id
}

output "private_subnet_ids" {
  description = "Identificadores de las subnets privadas"
  value       = module.network.private_subnet_ids
}

output "application_security_group_id" {
  description = "Security Group de aplicaciones"
  value       = module.network.application_security_group_id
}

output "database_security_group_id" {
  description = "Security Group de Aurora PostgreSQL"
  value       = module.network.database_security_group_id
}
output "aurora_cluster_id" {
  description = "Identificador del cluster Aurora"
  value       = module.aurora.cluster_id
}

output "aurora_cluster_endpoint" {
  description = "Endpoint de lectura y escritura"
  value       = module.aurora.cluster_endpoint
}

output "aurora_reader_endpoint" {
  description = "Endpoint de lectura"
  value       = module.aurora.reader_endpoint
}

output "aurora_master_secret_arn" {
  description = "ARN del secreto administrado por RDS"
  value       = module.aurora.master_user_secret_arn
}

output "aurora_database_name" {
  description = "Nombre de la base de datos"
  value       = module.aurora.database_name
}