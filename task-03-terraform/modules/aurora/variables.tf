variable "project_name" {
  description = "Nombre del proyecto"
  type        = string
}

variable "environment" {
  description = "Ambiente de despliegue"
  type        = string
}

variable "kms_key_arn" {
  description = "ARN de la llave KMS para cifrado"
  type        = string
}

variable "private_subnet_ids" {
  description = "Identificadores de las subnets privadas"
  type        = list(string)
}

variable "database_security_group_id" {
  description = "Security Group de la base de datos"
  type        = string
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
  description = "Tipo de instancia de Aurora"
  type        = string
  default     = "db.r6g.large"
}

variable "instance_count" {
  description = "Numero de instancias del cluster"
  type        = number
  default     = 2
}

variable "backup_retention_period" {
  description = "Periodo de retencion de backups"
  type        = number
  default     = 7
}

variable "deletion_protection" {
  description = "Proteccion contra eliminacion accidental"
  type        = bool
  default     = true
}