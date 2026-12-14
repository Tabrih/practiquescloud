# Zones de disponibilitat disponibles, per distribuir (rotar) les subnets.
data "aws_availability_zones" "available" {
  state = "available"
}

# Identitat d'AWS, per generar un nom unic per al bucket S3.
data "aws_caller_identity" "current" {}

# Darrera AMI d'Amazon Linux 2023 (x86_64).
data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# Blocs de configuracio SSH dels servidors privats, generats dinamicament.
locals {
  private_hosts = join("\n\n", [
    for i in range(var.private_instance_count) : join("\n", [
      "Host private-${i + 1}",
      "    HostName ${aws_instance.private[i].private_ip}",
      "    User ec2-user",
      "    IdentityFile ~/.ssh/private-${i + 1}.pem",
      "    ProxyJump bastion",
      "    StrictHostKeyChecking no",
    ])
  ])
}

###############################################################################
# Xarxa (VPC, subnets, IGW, NAT)
###############################################################################

resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"

  tags = {
    Name = "pt-1-6-vpc"
  }
}

resource "aws_subnet" "public" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = cidrsubnet(aws_vpc.main.cidr_block, 8, 1)
  availability_zone = data.aws_availability_zones.available.names[0]

  tags = {
    Name = "pt-1-6-public"
  }
}

resource "aws_subnet" "private" {
  count             = var.private_instance_count
  vpc_id            = aws_vpc.main.id
  cidr_block        = cidrsubnet(aws_vpc.main.cidr_block, 8, count.index + 2)
  availability_zone = element(data.aws_availability_zones.available.names, count.index)

  tags = {
    Name = "pt-1-6-private-${count.index + 1}"
  }
}

resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "pt-1-6-igw"
  }
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main.id
  }

  tags = {
    Name = "pt-1-6-rt-public"
  }
}

resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}

resource "aws_eip" "nat" {
  domain = "vpc"
}

resource "aws_nat_gateway" "main" {
  allocation_id = aws_eip.nat.id
  subnet_id     = aws_subnet.public.id

  tags = {
    Name = "pt-1-6-nat"
  }
}

resource "aws_route_table" "private" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.main.id
  }

  tags = {
    Name = "pt-1-6-rt-private"
  }
}

resource "aws_route_table_association" "private" {
  count          = var.private_instance_count
  subnet_id      = aws_subnet.private[count.index].id
  route_table_id = aws_route_table.private.id
}

###############################################################################
# Seguretat (Security Groups)
###############################################################################

resource "aws_security_group" "bastion" {
  name        = "pt-1-6-bastion-sg"
  description = "Bastion host security group"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "SSH from allowed IP"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.allowed_ip]
  }

  egress {
    description = "SSH to private subnets"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = aws_subnet.private[*].cidr_block
  }

  tags = {
    Name = "pt-1-6-bastion-sg"
  }
}

resource "aws_security_group" "private" {
  name        = "pt-1-6-private-sg"
  description = "Private servers security group"
  vpc_id      = aws_vpc.main.id

  ingress {
    description     = "SSH from bastion"
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [aws_security_group.bastion.id]
  }

  ingress {
    description = "SSH between private servers"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    self        = true
  }

  tags = {
    Name = "pt-1-6-private-sg"
  }
}

###############################################################################
# Claus SSH (1 + N parells)
###############################################################################

resource "tls_private_key" "bastion" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "tls_private_key" "private" {
  count     = var.private_instance_count
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "aws_key_pair" "bastion" {
  key_name   = "bastion"
  public_key = tls_private_key.bastion.public_key_openssh
}

resource "aws_key_pair" "private" {
  count      = var.private_instance_count
  key_name   = "private-${count.index + 1}"
  public_key = tls_private_key.private[count.index].public_key_openssh
}

###############################################################################
# Instancies EC2
###############################################################################

resource "aws_eip" "bastion" {
  domain = "vpc"
}

resource "aws_instance" "bastion" {
  ami                    = data.aws_ami.amazon_linux.id
  instance_type          = "t3.micro"
  key_name               = aws_key_pair.bastion.key_name
  subnet_id              = aws_subnet.public.id
  vpc_security_group_ids = [aws_security_group.bastion.id]

  tags = {
    Name = "bastion"
  }
}

resource "aws_eip_association" "bastion" {
  instance_id   = aws_instance.bastion.id
  allocation_id = aws_eip.bastion.id
}

resource "aws_instance" "private" {
  count                  = var.private_instance_count
  ami                    = data.aws_ami.amazon_linux.id
  instance_type          = "t3.micro"
  key_name               = aws_key_pair.private[count.index].key_name
  subnet_id              = aws_subnet.private[count.index].id
  vpc_security_group_ids = [aws_security_group.private.id]

  tags = {
    Name = "private-${count.index + 1}"
  }
}

###############################################################################
# Bucket S3 privat amb les claus publiques
###############################################################################

resource "aws_s3_bucket" "keys" {
  bucket = "pt-1-6-keys-${data.aws_caller_identity.current.account_id}"

  tags = {
    Name = "pt-1-6-keys"
  }
}

resource "aws_s3_object" "bastion_key" {
  bucket  = aws_s3_bucket.keys.bucket
  key     = "bastion.pub"
  content = tls_private_key.bastion.public_key_openssh
}

resource "aws_s3_object" "private_key" {
  count   = var.private_instance_count
  bucket  = aws_s3_bucket.keys.bucket
  key     = "private-${count.index + 1}.pub"
  content = tls_private_key.private[count.index].public_key_openssh
}

###############################################################################
# Fitxers locals (claus privades i configuracio SSH)
###############################################################################

resource "local_sensitive_file" "bastion_pem" {
  filename        = "${path.module}/bastion.pem"
  content         = tls_private_key.bastion.private_key_pem
  file_permission = "0400"
}

resource "local_sensitive_file" "private_pem" {
  count           = var.private_instance_count
  filename        = "${path.module}/private-${count.index + 1}.pem"
  content         = tls_private_key.private[count.index].private_key_pem
  file_permission = "0400"
}

resource "local_file" "ssh_config" {
  filename = "${path.module}/ssh_config_per_connect.txt"
  content = templatefile("${path.module}/ssh_config.tpl", {
    bastion_ip    = aws_eip.bastion.public_ip
    private_hosts = local.private_hosts
  })
}
