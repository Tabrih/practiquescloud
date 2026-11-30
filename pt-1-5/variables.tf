variable "region" {
  description = "Regio d'AWS on es desplega la infraestructura."
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Nom del projecte; s'afegeix com a tag a tots els recursos."
  type        = string
  default     = "pt-1-5"
}

variable "instance_count" {
  description = "Nombre d'instancies a crear per cada subnet."
  type        = number
  default     = 1
}

variable "subnet_count" {
  description = "Nombre de subnets de cada tipus: publiques i privades."
  type        = number
  default     = 2
}

variable "instance_type" {
  description = "Tipus d'instancia EC2."
  type        = string
  default     = "t3.micro"
}

variable "instance_ami" {
  description = "ID de la imatge d'AWS utilitzada per les instancies."
  type        = string
  default     = "ami-07c1b6f58fb89ce9f"
}

variable "create_s3_bucket" {
  description = "Si es true, es crea el bucket S3 condicional."
  type        = bool
  default     = false
}

variable "vpc_cidr" {
  description = "CIDR de la VPC, 10.0.0.0/16 (mascara 255.255.0.0)."
  type        = string
  default     = "10.0.0.0/16"
}

variable "my_ip" {
  description = "Xarxa CIDR autoritzada a connectar per SSH. Per defecte, totes."
  type        = string
  default     = "0.0.0.0/0"
}
