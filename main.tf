terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

data "aws_ami" "debian" {
  most_recent = true
  owners      = ["136693071363"]
  filter {
    name   = "name"
    values = ["debian-13-amd64-*"]
  }
  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}


# VPC CIDR: 10.0.0.0/16
# AWS:n sisäverkko
resource "aws_vpc" "main" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags = {
    Name = "${var.project_name}-vpc"
  }
}

# Subnet CIDR: 10.0.1.0/24
# julkinenverkko
resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.1.0/24"
  map_public_ip_on_launch = true
  tags = {
    Name = "${var.project_name}-subnet"
  }
}

# IGW --> VPC
# Internet yhdyskäytävä --> julkiseen aliverkkoon
resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id
  tags = {
    Name = "${var.project_name}-igw"
  }
}

# Reititystaulu
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main.id
  }
  tags = {
    Name = "${var.project_name}-routes"
  }
}

# Reititystaulun liitos
resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}

# Palomuurisaannot
resource "aws_security_group" "web" {
  name_prefix = "${var.project_name}-web-"
  description = "Allow Flask application traffic"
  vpc_id      = aws_vpc.main.id
  ingress {
    description = "SSH access"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["81.175.200.108/32"]
  }
  ingress {
    description = "Flask application"
    from_port   = var.app_port
    to_port     = var.app_port
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  egress {
    description = "Outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = {
    Name = "${var.project_name}-sg"
  }
}

# EC2-palvelin ja Docker-sovellus

# EC2-palvelimen luonti ja määritykset
resource "aws_instance" "web" {
  ami                         = data.aws_ami.debian.id
  instance_type               = var.instance_type
  key_name                    = var.key_name
  subnet_id                   = aws_subnet.public.id
  vpc_security_group_ids      = [aws_security_group.web.id]
  associate_public_ip_address = true

  # asennuksen automatisointi
  user_data = <<-EOF
    #!/bin/bash
    set -euxo pipefail

    # dockerin asennus
    apt-get update
    apt-get install -y docker.io
    systemctl enable --now docker

    # flask sovelluksen kansio + paikallisten tiedostojen siirto
    mkdir -p /opt/flask-app
    echo '${base64encode(file("${path.module}/app/app.py"))}' | base64 -d > /opt/flask-app/app.py
    echo '${base64encode(file("${path.module}/app/requirements.txt"))}' | base64 -d > /opt/flask-app/requirements.txt
    echo '${base64encode(file("${path.module}/app/Dockerfile"))}' | base64 -d > /opt/flask-app/Dockerfile

    # dockerin kuvan luominen ja käynnistäminen
    cd /opt/flask-app
    docker build -t terraform-flask-app .
    docker run -d --restart unless-stopped \
      --name flask-app \
      -p ${var.app_port}:5000 \
      terraform-flask-app
  EOF

  # reititystaululiitoksen luominen, ennen ec2
  depends_on = [
    aws_route_table_association.public
  ]
  # aws-consolen nimi
  tags = {
    Name = "${var.project_name}-ec2"
  }
}