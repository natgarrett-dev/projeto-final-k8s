variable "aws_region" {
  description = "Região AWS para provisionamento"
  type        = string
  default     = "us-east-1"
}

variable "instance_type" {
  description = "Tipo de instância EC2 para nós Kubernetes"
  type        = string
  default     = "t3.medium"
}

variable "public_key_path" {
  description = "Caminho para a chave pública SSH local"
  type        = string
  default     = "~/.ssh/deployer-key.pub"
}
