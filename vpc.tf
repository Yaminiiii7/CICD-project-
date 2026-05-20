terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

# Configure the AWS Provider
provider "aws" {
  region = "us-west-2"
}


resource "aws_vpc" "demo_vpc" {
  cidr_block       = "10.0.0.0/16"
  instance_tenancy = "default"

  tags = {
    Name = "ci/cd"
  }
}

resource "aws_subnet" "demo_vpc_publicsubnet" {
  vpc_id     = aws_vpc.demo_vpc.id
  cidr_block = "10.0.1.0/24"

  tags = {
    Name = "ci/cd"
  }
}

resource "aws_internet_gateway" "gw" {
  vpc_id = aws_vpc.demo_vpc.id

  tags = {
    Name = "ci/cd"
  }
}

resource "aws_route_table" "rt" {
  vpc_id = aws_vpc.demo_vpc.id


  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.gw.id
  }
  tags = {
    Name = "ci/cd"
  }
}

resource "aws_route_table_association" "a" {
  subnet_id      = aws_subnet.demo_vpc_publicsubnet.id
  route_table_id = aws_route_table.rt.id
}

resource "aws_eip" "ec2_master_ip" {
  instance = aws_instance.ec2_master.id
  domain   = "vpc"
}

resource "aws_eip" "ec2_slave1_ip" {
  instance = aws_instance.ec2_slave1.id
  domain   = "vpc"
}

resource "aws_eip" "ec2_sonarqube_ip" {
  instance = aws_instance.ec2_sonarqube.id
  domain   = "vpc"
}

resource "aws_eip" "ec2_nexus_ip" {
  instance = aws_instance.ec2_nexus.id
  domain   = "vpc"
}

resource "aws_eip" "ec2_jenkins_ip" {
  instance = aws_instance.ec2_jenkins.id
  domain   = "vpc"
}


resource "aws_security_group" "primary_SG" {
  name        = "PrimarySG_demovpc"
  description = "Allow TLS inbound traffic and all outbound traffic"
  vpc_id      = aws_vpc.demo_vpc.id

  tags = {
    Name = "ci-cd"
  }
}

resource "aws_vpc_security_group_ingress_rule" "sg1" {
  security_group_id = aws_security_group.primary_SG.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 443
  ip_protocol       = "tcp"
  to_port           = 443

  description       = "Allow HTTPS traffic"
}

resource "aws_vpc_security_group_ingress_rule" "sg2" {
  security_group_id = aws_security_group.primary_SG.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  ip_protocol       = "tcp"
  to_port           = 80

  description       = "Allow HTTP traffic"
}

resource "aws_vpc_security_group_ingress_rule" "sg3" {
  security_group_id = aws_security_group.primary_SG.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 22
  ip_protocol       = "tcp"
  to_port           = 22

  description       = "access virtual machine"
}

resource "aws_vpc_security_group_ingress_rule" "sg4" {
  security_group_id = aws_security_group.primary_SG.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 25
  ip_protocol       = "tcp"
  to_port           = 25

  description       = "gmail"
}

resource "aws_vpc_security_group_ingress_rule" "sg5" {
  security_group_id = aws_security_group.primary_SG.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 6443
  ip_protocol       = "tcp"
  to_port           = 6443
}

resource "aws_vpc_security_group_ingress_rule" "sg6" {
  security_group_id = aws_security_group.primary_SG.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 3000
  ip_protocol       = "tcp"
  to_port           = 10000

  description       = "apps deployed within this range"
}

resource "aws_vpc_security_group_ingress_rule" "sg7" {
  security_group_id = aws_security_group.primary_SG.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 465
  ip_protocol       = "tcp"
  to_port           = 465

  description       = "jenkinspipeline to send gmail"
}

resource "aws_vpc_security_group_ingress_rule" "sg8" {
  security_group_id = aws_security_group.primary_SG.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 3000
  ip_protocol       = "tcp"
  to_port           = 32767

  description       = "vm as kuberenetes cluster"
}

resource "aws_vpc_security_group_egress_rule" "sgout" {
  security_group_id = aws_security_group.primary_SG.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1" # semantically equivalent to all ports
}





