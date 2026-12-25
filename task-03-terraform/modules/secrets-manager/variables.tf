variable "secret_arn" {
  description = "ARN del secreto administrado por Aurora PostgreSQL"
  type        = string
}

variable "allowed_principal_arns" {
  description = "ARNs de los roles IAM autorizados a consultar el secreto"
  type        = list(string)

  validation {
    condition     = length(var.allowed_principal_arns) > 0
    error_message = "Debe existir al menos un principal IAM autorizado."
  }
}