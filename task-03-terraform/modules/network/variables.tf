variable "project_name" {
  description = "Nombre del proyecto"
  type        = string
}

variable "environment" {
  description = "Ambiente de despliegue"
  type        = string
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

  validation {
    condition     = length(var.private_subnet_cidrs) == 2
    error_message = "Se requieren dos subnets privadas."
  }
}