# pt-1-6 — Arquitectura de xarxa segura amb Bastion Host i ProxyJump

Desplegament d'una arquitectura segura i escalable a AWS: una VPC amb una subxarxa
pública (bastió), N subxarxes privades i accés a les màquines privades mitjançant
un Bastion Host amb ProxyJump.

## Arquitectura

### 1. Xarxa (VPC)

Es crea una VPC amb el bloc `10.0.0.0/16`, una subxarxa pública (`10.0.1.0/24`)
amb Internet Gateway i `private_instance_count` subxarxes privades (`10.0.2.0/24`,
`10.0.3.0/24`, ...) calculades amb `cidrsubnet`. Les subxarxes es distribueixen
entre les zones de disponibilitat i totes les privades comparteixen un NAT Gateway
per a l'accés a Internet de sortida.

![VPC](assets/vpc.png)

![Subxarxes](assets/subnets.png)

![Taula de rutes pública](assets/route_tables_public.png)

![Taula de rutes privada](assets/route_tables_private.png)

![NAT Gateway](assets/nat_gateway.png)

![Elastic IPs](assets/elastic_ips.png)

### 2. Instàncies EC2

Un Bastion Host a la subxarxa pública amb una IP Elàstica (EIP) fixa i N servidors
privats, cadascun a una subxarxa privada diferent.

![Instàncies EC2](assets/ec2_instances.png)

### 3. Seguretat (Security Groups)

El SG del bastió permet SSH (`22`) des de `allowed_ip` i sortides SSH (`22`) cap a
les subxarxes privades. El SG privat només accepta SSH des del SG del bastió i des
de si mateix.

![Bastion SG — regles d'entrada](assets/security_group_bastion_inbound.png)

![Bastion SG — regles de sortida](assets/security_group_bastion_outbound.png)

![Private SG](assets/security_group_private.png)

### 4. Claus SSH i ProxyJump

Es generen 1 + N parells de claus SSH (bastió + N privades). Les claus privades
(`.pem`) es descarreguen a la màquina local i les públiques (`.pub`) es desen al
bucket S3. L'accés a les màquines privades es fa amb ProxyJump: el client local
obre un túnel cap al bastió i, a través d'ell, s'autentica contra les màquines
privades.

![Key pairs](assets/key_pairs.png)

![Configuració SSH](assets/config_ssh.png)

![Connexió al bastió](assets/conexion_bastion.png)

![Connexió a private-1](assets/conexion_private_1.png)

![Connexió a private-2](assets/conexion_private_2.png)

### 5. Bucket S3

Es crea un bucket S3 privat on s'emmagatzemen totes les claus públiques
(`bastion.pub`, `private-1.pub`, `private-2.pub`, ...) com a còpia de seguretat.

![Bucket S3](assets/s3_buckets.png)

## Estructura

```
pt-1-6/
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

## Variables

| Variable | Descripció | Valor per defecte |
|---|---|---|
| `region` | Regió d'AWS | `us-east-1` |
| `private_instance_count` | Nombre d'instàncies i subxarxes privades | `2` |
| `allowed_ip` | Xarxa CIDR autoritzada a SSH al bastió | `81.42.248.211/32` |

> **Nota:** `allowed_ip` conté la IP pública **actual** de la màquina
> (`81.42.248.211`), expressada com a `/32` (una sola adreça). Com que és una IP
> dinàmica, si canvia cal tornar a desplegar amb
> `terraform apply -var="allowed_ip=<nova_ip>/32"`.

## Desplegament

```bash
cd pt-1-6
terraform init
terraform fmt
terraform validate
terraform apply
```

Per escalar el nombre de servidors privats:

```bash
terraform apply -var="private_instance_count=3"
```

## Configuració local (post-apply)

En acabar `terraform apply`, es generen aquests fitxers al directori:

- `bastion.pem`
- `private-1.pem`, `private-2.pem`, ... `private-N.pem`
- `ssh_config_per_connect.txt`

Per automatitzar la configuració:

```bash
chmod +x setup_ssh.sh
./setup_ssh.sh
```

L'script mou les claus `.pem` a `~/.ssh/` amb permis `400` i afegeix la
configuració del ProxyJump a `~/.ssh/config` (sense duplicar-la).

## Connexió

```bash
ssh bastion      # bastió directament
ssh private-1    # servidor privat 1 (a través del bastió)
ssh private-2    # servidor privat 2 (a través del bastió)
# ...
ssh private-N
```

## Neteja

```bash
terraform destroy -var="private_instance_count=3"   # amb les mateixes variables de l'apply
```
