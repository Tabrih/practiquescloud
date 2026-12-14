# IP publica del bastio (EIP fixa).
output "bastion_public_ip" {
  value = aws_eip.bastion.public_ip
}

# IPs privades de cadascun dels servidors privats.
output "private_ips" {
  value = {
    for i in range(var.private_instance_count) :
    "private-${i + 1}" => aws_instance.private[i].private_ip
  }
}

# Nom del bucket S3 amb les claus publiques.
output "s3_bucket" {
  value = aws_s3_bucket.keys.bucket
}
