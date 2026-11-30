# pt-1-5 — Infraestructura parametrizada amb Terraform

Exercici de creació d'una VPC amb subnets públiques i privades, instàncies EC2,
un grup de seguretat i un bucket S3 opcional. Tota la configuració està guiada per
variables.

## Estructura

```
pt-1-5/
├── assets/
├── README.md
├── main.tf
├── variables.tf
├── outputs.tf
└── provider.tf
```

## Variables

| Variable | Descripció | Valor per defecte |
|---|---|---|
| `region` | Regió d'AWS | `us-east-1` |
| `project_name` | Nom del projecte, afegit com a tag `Project` | `pt-1-5` |
| `instance_count` | Instàncies per subnet | `1` |
| `subnet_count` | Subnets de cada tipus (públiques i privades) | `2` |
| `instance_type` | Tipus d'instància EC2 | `t3.micro` |
| `instance_ami` | ID de la imatge d'AWS | `ami-07c1b6f58fb89ce9f` |
| `create_s3_bucket` | Crea el bucket S3 quan és `true` | `false` |
| `vpc_cidr` | CIDR de la VPC | `10.0.0.0/16` |
| `my_ip` | Xarxa CIDR autoritzada a SSH | `0.0.0.0/0` |

El CIDR de les subnets es calcula amb `cidrsubnet`:

- Públiques: `10.0.0.0/24`, `10.0.1.0/24`, ...
- Privades: `10.0.2.0/24`, `10.0.3.0/24`, ...

## Recursos

1. **Xarxa**: VPC, subnets públiques i privades amb `count`, Internet Gateway i
   taula de rutes pública amb `0.0.0.0/0 → igw`.
2. **Seguretat**: HTTP (`80`) des de qualsevol IP, SSH (`22`) des de `my_ip`,
   ICMP només des de `vpc_cidr` i tot el tràfic sortint.
3. **Instàncies**: `instance_count` instàncies a cada subnet, pública o privada,
   amb el tipus i la AMI de les variables.
4. **S3**: bucket creat només si `create_s3_bucket = true`, amb `count`.
5. **Outputs**: ID, IP pública i IP privada de cada instància, i el nom del bucket
   si s'ha creat.

Tots els recursos que admeten tags porten `Project = var.project_name`. Les
associacions de taula de rutes no admeten tags al provider d'AWS.

## Captures

![VPC](assets/vpc.png)

![Subxarxes](assets/subnets.png)

![Taula de rutes](assets/route_table.png)

![Security Group — regles d'entrada](assets/security_group_inbound.png)

![Security Group — regles de sortida](assets/security_group_outbound.png)

![Instàncies EC2](assets/ec2_instances.png)

![Bucket S3](assets/s3_bucket.png)

![Sortida de terraform output](assets/outputs.png)

## Execució

```bash
cd pt-1-5
terraform init
terraform fmt
terraform validate
terraform plan
terraform apply
```

Per canviar els valors sense editar els fitxers:

```bash
terraform apply \
  -var='project_name=el-meu-projecte' \
  -var='instance_count=2' \
  -var='create_s3_bucket=true' \
  -var='my_ip=203.0.113.0/24'
```

## Outputs

```bash
terraform output instances
terraform output s3_bucket_name
```

## Destrucció

```bash
terraform destroy
```
