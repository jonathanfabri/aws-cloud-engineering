output "secret_arn" {
  description = "ARN del secreto administrado por RDS"
  value       = var.secret_arn
}

output "secret_policy_id" {
  description = "Identificador de la politica de acceso al secreto"
  value       = aws_secretsmanager_secret_policy.this.id
}