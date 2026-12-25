output "cluster_id" {
  description = "Identificador del cluster Aurora"
  value       = aws_rds_cluster.this.id
}

output "cluster_arn" {
  description = "ARN del cluster Aurora"
  value       = aws_rds_cluster.this.arn
}

output "cluster_endpoint" {
  description = "Endpoint de lectura y escritura"
  value       = aws_rds_cluster.this.endpoint
}

output "reader_endpoint" {
  description = "Endpoint de lectura"
  value       = aws_rds_cluster.this.reader_endpoint
}

output "master_user_secret_arn" {
  description = "ARN del secreto administrado por RDS"
  value       = aws_rds_cluster.this.master_user_secret[0].secret_arn
}

output "database_name" {
  description = "Nombre de la base de datos"
  value       = aws_rds_cluster.this.database_name
}

output "port" {
  description = "Puerto de PostgreSQL"
  value       = aws_rds_cluster.this.port
}