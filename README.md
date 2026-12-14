# practiquescloud

Repositori de pràctiques de cloud computing. Cada exercici viu en una carpeta pròpia i
inclou la documentació, els diagrames de topologia i, quan escau, el codi Terraform.

## Exercicis

| Pràctica | Tema | Enllaç |
|---|---|---|
| pt1-4-ex1 | Primeres instàncies EC2 amb Terraform (2 × `t3.micro`, Amazon Linux 2023) | [`pt1-4-ex1/`](pt1-4-ex1/README.md) |
| pt1-4-ex2 | VPC `10.0.0.0/16` amb 3 subxarxes i 6 × `t3.micro`: disseny, desplegament per consola i amb Terraform | [`pt1-4-ex2/`](pt1-4-ex2/README.md) |
| pt2-2 | Infraestructura bàsica a AWS amb Terraform: VPC `VPC-03` (`10.0.0.0/16`), 2 subxarxes públiques, IGW, taula de rutes, SG i 2 × `t3.micro` | [`pt2-2/`](pt2-2/README.md) |
| pt-1-5 | Infraestructura parametrizada amb Terraform: VPC, subnets públiques/privades, SG, EC2 i bucket S3 condicional | [`pt-1-5/`](pt-1-5/README.md) |
| pt-1-6 | Arquitectura de xarxa segura amb Bastion Host i ProxyJump: VPC, subnets públiques/privades, NAT, SG, claus SSH i bucket S3 | [`pt-1-6/`](pt-1-6/README.md) |

## Estructura

```
practiquescloud/
├── pt1-4-ex1/
│   ├── assets/
│   │   └── topologia.png
│   ├── README.md
│   └── main.tf
├── pt1-4-ex2/
│   ├── assets/
│   │   ├── VPC.png
│   │   ├── subredesvpc.png
│   │   ├── Instancias.png
│   │   └── topologia.png
│   ├── README.md
│   └── main.tf
├── pt2-2/
│   ├── assets/
│   │   ├── ec2_instances.png
│   │   ├── route_tables.png
│   │   ├── security_group_entrada.png
│   │   ├── security_group_salida.png
│   │   ├── subnets.png
│   │   └── vpc.png
│   ├── README.md
│   ├── providers.tf
│   ├── main.tf
│   ├── security.tf
│   └── ec2.tf
├── pt-1-5/
│   ├── assets/
│   │   ├── ec2_instances.png
│   │   ├── outputs.png
│   │   ├── route_table.png
│   │   ├── s3_bucket.png
│   │   ├── security_group_inbound.png
│   │   ├── security_group_outbound.png
│   │   ├── subnets.png
│   │   └── vpc.png
│   ├── README.md
│   ├── main.tf
│   ├── variables.tf
│   ├── outputs.tf
│   └── provider.tf
└── pt-1-6/
    ├── assets/
    │   ├── config_ssh.png
    │   ├── conexion_bastion.png
    │   ├── conexion_private_1.png
    │   ├── conexion_private_2.png
    │   ├── ec2_instances.png
    │   ├── elastic_ips.png
    │   ├── key_pairs.png
    │   ├── nat_gateway.png
    │   ├── route_tables_private.png
    │   ├── route_tables_public.png
    │   ├── s3_buckets.png
    │   ├── security_group_bastion_inbound.png
    │   ├── security_group_bastion_outbound.png
    │   ├── security_group_private.png
    │   ├── subnets.png
    │   └── vpc.png
    ├── README.md
    ├── main.tf
    ├── variables.tf
    ├── outputs.tf
    ├── provider.tf
    ├── ssh_config.tpl
    └── setup_ssh.sh
```

## Requisits

- [Terraform](https://developer.hashicorp.com/terraform/install) >= 1.5
- Credencials d'AWS actives (perfil `default` a `~/.aws/credentials`)

Cada exercici s'executa de manera independent:

```bash
cd pt1-4-ex1   # o pt1-4-ex2, pt2-2, pt-1-5, pt-1-6
terraform init
terraform plan
terraform apply
terraform destroy   # sempre al final
```

## Llicència

[MIT](LICENSE)
