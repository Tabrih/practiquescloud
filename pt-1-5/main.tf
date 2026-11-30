# Zones de disponibilitat disponibles a la regio, per distribuir les subnets.
data "aws_availability_zones" "available" {
  state = "available"
}

# Identitat d'AWS, utilitzada per donar un nom unic al bucket S3 condicional.
data "aws_caller_identity" "current" {}

# Tags comuns: el nom del projecte s'aplica a tots els recursos que admeten tags.
locals {
  common_tags = {
    Project = var.project_name
  }
}

# VPC principal amb el CIDR indicat a la variable vpc_cidr.
resource "aws_vpc" "main" {
  cidr_block = var.vpc_cidr

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-vpc"
  })
}

# Subnets publiques: una IP publica automatica i sortida a Internet via IGW.
resource "aws_subnet" "public" {
  count                   = var.subnet_count
  vpc_id                  = aws_vpc.main.id
  cidr_block              = cidrsubnet(var.vpc_cidr, 8, count.index)
  availability_zone       = data.aws_availability_zones.available.names[count.index]
  map_public_ip_on_launch = true

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-public-${count.index + 1}"
  })
}

# Subnets privades: sense IP publica automatica ni ruta directa a Internet.
resource "aws_subnet" "private" {
  count             = var.subnet_count
  vpc_id            = aws_vpc.main.id
  cidr_block        = cidrsubnet(var.vpc_cidr, 8, count.index + var.subnet_count)
  availability_zone = data.aws_availability_zones.available.names[count.index]

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-private-${count.index + 1}"
  })
}

# Internet Gateway associat a la VPC.
resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-igw"
  })
}

# Taula de rutes publica amb la ruta per defecte cap a l'Internet Gateway.
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main.id
  }

  depends_on = [aws_internet_gateway.main]

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-rt-public"
  })
}

# Associacio de la taula publica amb totes les subnets publiques.
resource "aws_route_table_association" "public" {
  count          = var.subnet_count
  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public.id

  depends_on = [aws_route_table.public]
}

# Grup de seguretat: HTTP des de qualsevol lloc, SSH nomes des de my_ip,
# ICMP nomes des de la VPC i tot el trafic sortint.
resource "aws_security_group" "main" {
  name        = "${var.project_name}-sg"
  description = "Security group for project"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "HTTP from any IP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "SSH from allowed network"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.my_ip]
  }

  ingress {
    description = "ICMP only inside VPC"
    from_port   = -1
    to_port     = -1
    protocol    = "icmp"
    cidr_blocks = [var.vpc_cidr]
  }

  egress {
    description = "All outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-sg"
  })
}

# Instancies publiques: tantes com instance_count per cada subnet publica.
resource "aws_instance" "public" {
  count                       = var.subnet_count * var.instance_count
  ami                         = var.instance_ami
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.public[floor(count.index / var.instance_count)].id
  vpc_security_group_ids      = [aws_security_group.main.id]
  associate_public_ip_address = true

  depends_on = [aws_route_table_association.public]

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-public-${floor(count.index / var.instance_count) + 1}-${(count.index % var.instance_count) + 1}"
  })
}

# Instancies privades: tantes com instance_count per cada subnet privada.
resource "aws_instance" "private" {
  count                  = var.subnet_count * var.instance_count
  ami                    = var.instance_ami
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.private[floor(count.index / var.instance_count)].id
  vpc_security_group_ids = [aws_security_group.main.id]

  depends_on = [aws_route_table_association.public]

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-private-${floor(count.index / var.instance_count) + 1}-${(count.index % var.instance_count) + 1}"
  })
}

# Bucket S3 condicional: nomes es crea quan create_s3_bucket es true.
resource "aws_s3_bucket" "this" {
  count  = var.create_s3_bucket ? 1 : 0
  bucket = "${var.project_name}-${data.aws_caller_identity.current.account_id}"

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-bucket"
  })
}
