provider "aws" {
  region = "us-east-1"
}

# ==========================================
# SECURITY GROUP
# ==========================================
resource "aws_security_group" "mi-sg-rds" {
  name        = "mi-security-group-rds"
  description = "Security Group PostgreSQL"
  vpc_id      = "vpc-086f0051e99707f6f"
  tags = {
    Name = "SG-RDS"
  }
}

# Permitir conexiones PostgreSQL desde la VPC
resource "aws_vpc_security_group_ingress_rule" "postgresql" {
  security_group_id = aws_security_group.mi-sg-rds.id
  cidr_ipv4         = "172.31.0.0/16"
  from_port         = 5432
  to_port           = 5432
  ip_protocol       = "tcp"
}

# ==========================================
# DB SUBNET GROUP
# ==========================================
resource "aws_db_subnet_group" "mi-subnet-group" {
  name = "mi-subnet-group-rds"
  subnet_ids = [
    "subnet-099a8be9337e3a4c6",
    "subnet-02c3ba239e5f8f3fc",
    "subnet-05d075f22b44c328c"
  ]
  tags = {
    Name = "Mi-Subnet-Group-RDS"
  }
}

# ==========================================
# RDS POSTGRESQL INSTANCE
# ==========================================
resource "aws_db_instance" "mi-rds" {
  identifier     = "mi-db-postgresql"
  engine         = "postgres"
  engine_version = "16"
  instance_class = "db.t3.micro"

  # Almacenamiento
  allocated_storage = 20
  storage_type      = "gp3"

  # Base de datos
  db_name  = "midatabase"
  username = "postgres"
  password = "MiClave123456"
  port     = 5432

  # Configuracion de red
  db_subnet_group_name = aws_db_subnet_group.mi-subnet-group.name
  vpc_security_group_ids = [
    aws_security_group.mi-sg-rds.id
  ]
  publicly_accessible = false

  # Backups y seguridad
  backup_retention_period = 1
  storage_encrypted       = true

  # Facilitar la eliminacion en el taller
  skip_final_snapshot = true
  deletion_protection = false

  tags = {
    Name = "Mi-DB-PostgreSQL"
  }
}