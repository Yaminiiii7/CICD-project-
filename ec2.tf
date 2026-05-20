resource "aws_instance" "ec2_master" {

  ami                    = "ami-0786adace1541ca80" # ubuntu server (Oregon)
  instance_type          = "c7i-flex.large"
  key_name               = "EC2_Keypair"         # .pem extension will be added auto
  vpc_security_group_ids = [aws_security_group.primary_SG.id]
  subnet_id              = aws_subnet.demo_vpc_publicsubnet.id

  tags = {
    Name = "ec2_master"
  }
}

resource "aws_instance" "ec2_slave1" {

  ami                    = "ami-0786adace1541ca80" # ubuntu server (Oregon)
  instance_type          = "c7i-flex.large"
  key_name               = "EC2_Keypair"         # .pem extension will be added auto
  vpc_security_group_ids = [aws_security_group.primary_SG.id]
  subnet_id              = aws_subnet.demo_vpc_publicsubnet.id

  tags = {
    Name = "ec2_slave1"
  }
}

resource "aws_instance" "ec2_slave2" {

  ami                    = "ami-0786adace1541ca80" # ubuntu server (Oregon)
  instance_type          = "c7i-flex.large"
  key_name               = "EC2_Keypair"         # .pem extension will be added auto
  vpc_security_group_ids = [aws_security_group.primary_SG.id]
  subnet_id              = aws_subnet.demo_vpc_publicsubnet.id

  tags = {
    Name = "ec2_slave2"
  }
}

resource "aws_instance" "ec2_sonarqube" {

  ami                    = "ami-0786adace1541ca80" # ubuntu server (Oregon)
  instance_type          = "c7i-flex.large"
  key_name               = "EC2_Keypair"         # .pem extension will be added auto
  vpc_security_group_ids = [aws_security_group.primary_SG.id]
  subnet_id              = aws_subnet.demo_vpc_publicsubnet.id

  tags = {
    Name = "ec2_sonarqube"
  }
}

resource "aws_instance" "ec2_nexus" {

  ami                    = "ami-0786adace1541ca80" # ubuntu server (Oregon)
  instance_type          = "c7i-flex.large"
  key_name               = "EC2_Keypair"         # .pem extension will be added auto
  vpc_security_group_ids = [aws_security_group.primary_SG.id]
  subnet_id              = aws_subnet.demo_vpc_publicsubnet.id

  tags = {
    Name = "ec2_nexus"
  }
}

resource "aws_instance" "ec2_jenkins" {

  ami                    = "ami-0786adace1541ca80" # ubuntu server (Oregon)
  instance_type          = "c7i-flex.large"
  key_name               = "EC2_Keypair"         # .pem extension will be added auto
  vpc_security_group_ids = [aws_security_group.primary_SG.id]
  subnet_id              = aws_subnet.demo_vpc_publicsubnet.id

  user_data = file("${path.module}/bootstrap_jenkins.sh")

  tags = {
    Name = "ec2_jenkins"
  }
}