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

//los EC2 deben poder ser accesibles por el balanceador de carga(http)
resource "aws_vpc_security_group_ingress_rule" "http_entrada_balanceador" {
  security_group_id = aws_security_group.mi_sg_ec2.id
  ip_protocol = "tcp"
  from_port = 80
  to_port = 80
  referenced_security_group_id = aws_security_group.mi_sg_elb.id
}
//.adicional

//--------------reglas de salida para los EC2-------------
//finalmente los ec2 necesitan conectarse a internet para descargar cosas como actualizaciones
//eso seria una regla de salida
resource "aws_vpc_security_group_egress_rule" "salida_internet_ec2" {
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
//si tiene que contacra a las instacias (http)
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
  instance_type = "t2.micro"
  key_name = "mi-primera-llaves-js"
  count = 3
  //asignamos el sg
  vpc_security_group_ids = [aws_security_group.mi_sg_ec2.id]
  tags = {
    Name = "instancia-elb${count.index+1}"
  }

user_data = <<-USERDATA
#!/bin/bash
 
dnf update -y
dnf install -y httpd
systemctl enable --now httpd
 
# Declarar las variables
IP=$(hostname -I)
USUARIO=$(whoami)
HOSTNAME=$(hostname)
FECHA=$(date)
 
# Pagina HTML (quitamos las comillas simples de EOF)
cat > /var/www/html/index.html <<EOF
<!DOCTYPE html>
<html lang="es">
<head>
<meta charset="UTF-8">
<title>Mi primera instancia EC2</title>
</head>
<body>
<h1>Bienvenidos a AWS</h1>
<h1>IP: $IP</h1>
<h1>Usuario: $USUARIO</h1>
<h1>Hostname: $HOSTNAME</h1>
<h1>Fecha: $FECHA</h1>
</body>
</html>
EOF
USERDATA

}

//crear el ALB
resource "aws_lb" "mi_alb" {
  name = "mi-alb-terraform"
  //false: balanceador publico, true: balanceador interno (privado)
  internal = false
  load_balancer_type = "application"
  ip_address_type = "ipv4"
  security_groups = [aws_security_group.mi_sg_elb.id]
  //subnets = ["subnet-0asdasda","subnet-0asdasda"]
  //pusimos solo 1? debe ser public? (teniamos varias opciones?)
  subnets = [
    "subnet-099a8be9337e3a4c6",
    "subnet-02c3ba239e5f8f3fc",
    "subnet-05d075f22b44c328c",
    "subnet-06cfbfee958fec771",
    "subnet-03af8e0e7f31cc10f",
    "subnet-05372cce05fe1c078"
    ]
  tags = {
    Name = "mi-lb-balanceador"
  }
  
}

//crear el target group
resource "aws_lb_target_group" "mi_target_group" {
  name = "mi-target-group-terraform"
  port = 80 //protocolo con el que se comunica con las instancias
  protocol = "HTTP"
  protocol_version = "HTTP1"
  target_type = "instance" //tipo de target, puede ser instance, ip o lambda
  vpc_id = "vpc-086f0051e99707f6f" //vpc donde se encuentran las instancias
  load_balancing_algorithm_type = "round_robin"
  //health_check
  health_check {
    //habilitar heath check
    enabled = true
    //protocolo de health check
    protocol = "HTTP"
    port = 80
    path = "/"
    interval = 30
    timeout = 5//tiempo maximo de espera

    healthy_threshold = 2 //numero de respuestas exitosas para considerar saludable
    unhealthy_threshold = 2 // (2-10)
    //codigo que espero que me responda como valido
    matcher = "200"
    
  }
  tags = {
    Name = "mi-target-group-terraform"
  }
}

//asociar las instancias EC2 al target group
resource "aws_lb_target_group_attachment" "mi_target_group_attachment" {
  count = 3 //de momento quemado
  //arn similar al id
  //identificador ARN del target group
  target_group_arn = aws_lb_target_group.mi_target_group.arn

  //identificador de la instancia ec2 que se asociara al target group
  target_id = aws_instance.instancias_ec2[count.index].id
  //puerto donde estan escuchando las instancias
  port = 80
  
}

//creacion del listener(donde va a estar eschucnado el balanceador) del ALB
resource "aws_lb_listener" "mi_listener" {
  //identificador ARN del ALB que se asociara el listener
  load_balancer_arn = aws_lb.mi_alb.arn
  //puerto donde esta escuchando el listener
  port = 80
  protocol = "HTTP"
  default_action {
    type = "forward"
    target_group_arn = aws_lb_target_group.mi_target_group.arn
  }
  
}