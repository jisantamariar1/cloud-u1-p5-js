# Configuracion del provedor de AWS
provider "aws" {
    region = var.region
}

# 1. Security Group para las Instancias EC2
resource "aws_security_group" "mi-sg-efs-instancias-14" {
  name        = "mi-security-group-terraform-efs-instancias"
  description = "Security group para mis instancias"
  vpc_id      = "vpc-086f0051e99707f6f"
}

# 2. Security Group para el EFS
resource "aws_security_group" "mi-sg-efs-14" {
  name        = "mi-security-group-terraform-efs"
  description = "Security group para el sistema de archivos EFS"
  vpc_id      = "vpc-086f0051e99707f6f"
}

# Reglas SG Instancias

# Entrada
# Entrada SSH
resource "aws_vpc_security_group_ingress_rule" "entrada_ssh_instancias" {
  security_group_id = aws_security_group.mi-sg-efs-instancias-14.id
  ip_protocol       = "tcp"
  from_port         = 22
  to_port           = 22
  cidr_ipv4         = "0.0.0.0/0"
}

# Salida
# Salida a EFS 2049
resource "aws_vpc_security_group_egress_rule" "salida_efs" {
  security_group_id            = aws_security_group.mi-sg-efs-instancias-14.id
  ip_protocol                  = "tcp"
  from_port                    = 2049
  to_port                      = 2049
  # Destino
  referenced_security_group_id = aws_security_group.mi-sg-efs-14.id
}

# Salida a Internet all traffic
resource "aws_vpc_security_group_egress_rule" "salida_internet" {
  security_group_id = aws_security_group.mi-sg-efs-instancias-14.id
  ip_protocol       = "-1"
  # Destino
  cidr_ipv4         = "0.0.0.0/0"
}

# Reglas SG EFS
# Entrada
# Regla entrada EFS 2049
resource "aws_vpc_security_group_ingress_rule" "entrada_efs" {
  security_group_id            = aws_security_group.mi-sg-efs-14.id
  ip_protocol                  = "tcp"
  from_port                    = 2049
  to_port                      = 2049
  # Origen
  referenced_security_group_id = aws_security_group.mi-sg-efs-instancias-14.id
}

# 3. Declaracion de las Instancias EC2 asociadas a su Security Group correcto
resource "aws_instance" "mi_instancia_efs" {
  ami                    = var.ami_id
  instance_type          = var.tipo_instancia
  key_name               = var.nombre_llave
  count                  = var.cantidad_instancias

  # Asignamos el SG de las instancias definido en la configuración anterior
  vpc_security_group_ids = [aws_security_group.mi-sg-efs-instancias-14.id]

  tags = {
    Name = "Mi instancia EFS - ${count.index + 1}"
  }
}

# 4. Sistema de archivos EFS
resource "aws_efs_file_system" "mi_efs" {
  creation_token = "mi-efs-14"
  encrypted      = true

  tags = {
    Name = "mi-efs-14"
  }
}
# Obtener subredes de la VPC para crear los Mount Targets del EFS fácilmente
data "aws_subnets" "vpc_subnets" {
  filter {
    name   = "vpc-id"
    values = ["vpc-086f0051e99707f6f"]
  }
}

# 5. Mount Targets del EFS (uno por subred de la VPC)
resource "aws_efs_mount_target" "mount_efs" {
  count           = length(data.aws_subnets.vpc_subnets.ids)
  file_system_id  = aws_efs_file_system.mi_efs.id
  subnet_id       = data.aws_subnets.vpc_subnets.ids[count.index]
  security_groups = [aws_security_group.mi-sg-efs-14.id]
}
