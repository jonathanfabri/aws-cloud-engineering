variable "project_name" {
  description = "Nombre del proyecto"
  type        = string
}

variable "environment" {
  description = "Ambiente de despliegue"
  type        = string
}

variable "key_admin_arn" {
  description = "ARN del rol IAM autorizado para administrar la llave KMS"
  type        = string
}

variable "key_user_arns" {
  description = "ARN de los roles IAM autorizados para utilizar la llave"
  type        = list(string)
}