# ID de les instancies amb la seva IP publica i privada.
output "instances" {
  value = concat(
    [
      for instance in aws_instance.public : {
        name       = instance.tags["Name"]
        id         = instance.id
        public_ip  = instance.public_ip
        private_ip = instance.private_ip
      }
    ],
    [
      for instance in aws_instance.private : {
        name       = instance.tags["Name"]
        id         = instance.id
        public_ip  = instance.public_ip
        private_ip = instance.private_ip
      }
    ]
  )
}

# Nom del bucket S3 creat, o null si la variable create_s3_bucket es false.
output "s3_bucket_name" {
  value = var.create_s3_bucket ? aws_s3_bucket.this[0].bucket : null
}
