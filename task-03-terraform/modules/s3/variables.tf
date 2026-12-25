variable "project_name" {
  description = "Nombre del proyecto"
  type        = string
}

variable "environment" {
  description = "Ambiente de despliegue"
  type        = string
}

variable "bucket_name" {
  description = "Nombre globalmente unico del bucket S3"
  type        = string
}

variable "kms_key_arn" {
  description = "ARN de la llave KMS utilizada para cifrar los objetos"
  type        = string
}

variable "noncurrent_version_retention_days" {
  description = "Dias de retencion de versiones anteriores"
  type        = number
  default     = 365

  validation {
    condition     = var.noncurrent_version_retention_days >= 1
    error_message = "La retencion debe ser de al menos un dia."
  }
}