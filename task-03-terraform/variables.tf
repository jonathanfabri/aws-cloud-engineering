variable "aws_region" {
  description = "Region de AWS donde se desplegara la infraestructura"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Nombre del proyecto"
  type        = string
  default     = "deuna"
}

variable "environment" {
  description = "Ambiente de despliegue"
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "El ambiente debe ser dev, staging o prod."
  }
}
variable "key_admin_arn" {
  description = "ARN del rol IAM administrador de la llave KMS"
  type        = string
}

variable "key_user_arns" {
  description = "ARN de los roles IAM autorizados para utilizar la llave KMS"
  type        = list(string)
}
variable "bucket_name" {
  description = "Nombre globalmente unico del bucket de datos financieros"
  type        = string
}

variable "noncurrent_version_retention_days" {
  description = "Dias de retencion de versiones anteriores"
  type        = number
  default     = 365
}

variable "vpc_cidr" {
  description = "Bloque CIDR de la VPC"
  type        = string
  default     = "10.100.0.0/16"
}

variable "private_subnet_cidrs" {
  description = "Bloques CIDR de las subnets privadas"
  type        = list(string)

  default = [
    "10.100.1.0/24",
    "10.100.2.0/24"
  ]
}

variable "database_name" {
  description = "Nombre de la base de datos"
  type        = string
  default     = "financialdb"
}

variable "master_username" {
  description = "Usuario administrador de PostgreSQL"
  type        = string
  default     = "pgadmin"
}

variable "instance_class" {
  description = "Clase de instancia Aurora"
  type        = string
  default     = "db.r6g.large"
}

variable "instance_count" {
  description = "Numero de instancias Aurora"
  type        = number
  default     = 2
}

variable "backup_retention_period" {
  description = "Dias de retencion de backups"
  type        = number
  default     = 7
}

variable "deletion_protection" {
  description = "Proteccion contra eliminacion accidental"
  type        = bool
  default     = true
}

variable "allowed_principal_arns" {
  description = "ARNs de los roles IAM autorizados a consultar el secreto"
  type        = list(string)

  validation {
    condition     = length(var.allowed_principal_arns) > 0
    error_message = "Debe existir al menos un rol IAM autorizado."
  }
}