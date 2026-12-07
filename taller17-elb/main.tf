provider "aws" {
    region = "us-east-1"
  
}

//crear el security group EC2
resource "aws_security_group" "mi_sg_ec2" {
  name        = "mi-security-group-terraform-ec2"
  description = "Security group para mis instancias EC2"
  vpc_id      = "vpc-086f0051e99707f6f"
}

//crear el security group ELB
resource "aws_security_group" "mi_sg_elb" {
  name        = "mi-security-group-terraform-elb"
  description = "Security group para mi Load Balancer"
  vpc_id      = "vpc-086f0051e99707f6f"
}

//------------reglas de entrada para los EC2----------
//los EC2 deben poder tener conexion via SSH puerto 22
resource "aws_vpc_security_group_ingress_rule" "entrada_ssh_instancias" {
  security_group_id = aws_security_group.mi_sg_ec2.id
  ip_protocol = "tcp"
  from_port = 22
  to_port = 22
  cidr_ipv4 = "0.0.0.0/0"
  
}

//los EC2 deben poder ser accesibles por el balanceador de carga
resource "aws_vpc_security_group_ingress_rule" "entrada_balanceador" {
  security_group_id = aws_security_group.mi_sg_ec2.id
  ip_protocol = "tcp"
  from_port = 80
  to_port = 80
  referenced_security_group_id = aws_security_group.mi_sg_elb.id
}
//--------------reglas de salida para los EC2-------------
//finalmente los ec2 necesitan conectarse a internet para descargar cosas como actualizaciones
//eso seria una regla de salida
resource "aws_vpc_security_group_egress_rule" "salida_internet" {
  security_group_id = aws_security_group.mi_sg_ec2.id
  ip_protocol = "-1"
  cidr_ipv4 = "0.0.0.0/0"
  
}
//-------------------reglas de esntrada para el elb------
//creo que cualquiera podria acceder a el entonces -1?
//para que se pueda usar el servicio
//osea si pero por http
resource "aws_vpc_security_group_ingress_rule" "entrada_elb" {
  security_group_id = aws_security_group.mi_sg_elb.id
  ip_protocol = "tcp"
  from_port = 80
  to_port = 80
  cidr_ipv4 = "0.0.0.0/0"
  
  
  
}

//-------------reglas de salida para el elb
//si tiene que contacra a las instacias
resource "aws_vpc_security_group_egress_rule" "salida_elb" {
  security_group_id = aws_security_group.mi_sg_elb.id
  ip_protocol = "tcp"
  from_port = 80
  to_port = 80
  referenced_security_group_id = aws_security_group.mi_sg_ec2.id


  
}

//finalmente aprovisionamos las 3 instancias y les asociamos su sg
resource "aws_instance" "instancias_ec2" {
  ami = "ami-03131b864b200af53"
  instance_type = "t3.medium"
  key_name = "mi-primera-llaves-js"
  count = 3
  //asignamos el sg
  vpc_security_group_ids = [aws_security_group.mi_sg_ec2.id]
  tags = {
    Name = "instancia-elb${count.index+1}"
  }

  
}