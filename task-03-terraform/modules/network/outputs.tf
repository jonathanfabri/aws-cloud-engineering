output "vpc_id" {
  description = "Identificador de la VPC"
  value       = aws_vpc.this.id
}

output "private_subnet_ids" {
  description = "Identificadores de las subnets privadas"
  value       = aws_subnet.private[*].id
}

output "application_security_group_id" {
  description = "Identificador del Security Group de aplicaciones"
  value       = aws_security_group.application.id
}

output "database_security_group_id" {
  description = "Identificador del Security Group de base de datos"
  value       = aws_security_group.database.id
}