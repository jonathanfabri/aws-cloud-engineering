output "key_id" {
  description = "Identificador de la llave KMS"
  value       = aws_kms_key.this.key_id
}

output "key_arn" {
  description = "ARN de la llave KMS"
  value       = aws_kms_key.this.arn
}

output "key_alias" {
  description = "Alias de la llave KMS"
  value       = aws_kms_alias.this.name
}