provider "aws" {
    region = "us-east-1"
  
}

//crear el security group EC2
resource "aws_security_group" "mi-sg-ec2" {
  name        = "mi-security-group-terraform-ec2"
  description = "Security group para mis instancias EC2"
  vpc_id      = "vpc-086f0051e99707f6f"
}

//crear el security group ELB
resource "aws_security_group" "mi-sg-elb" {
  name        = "mi-security-group-terraform-elb"
  description = "Security group para mi Load Balancer"
  vpc_id      = "vpc-086f0051e99707f6f"
}


//crear el security group ELB