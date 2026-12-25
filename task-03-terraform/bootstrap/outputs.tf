output "state_bucket_name" {
  description = "Nombre del bucket para el estado remoto"
  value       = aws_s3_bucket.terraform_state.id
}

output "state_bucket_arn" {
  description = "ARN del bucket de estado remoto"
  value       = aws_s3_bucket.terraform_state.arn
}

output "aws_region" {
  description = "Region del backend remoto"
  value       = var.aws_region
}