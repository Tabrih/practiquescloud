variable "region" {
  description = "Regio d'AWS on es desplega la infraestructura."
  type        = string
  default     = "us-east-1"
}

variable "private_instance_count" {
  description = "Nombre d'instancies i de subxarxes privades a crear."
  type        = number
  default     = 2
}

variable "allowed_ip" {
  description = "Xarxa CIDR autoritzada a connectar per SSH al bastio."
  type        = string
  default     = "81.42.248.211/32"
}
