variable "aws_region" {
  description = "Region de AWS para el backend remoto"
  type        = string
  default     = "us-east-1"
}

variable "state_bucket_name" {
  description = "Nombre globalmente unico del bucket de estado remoto"
  type        = string
}