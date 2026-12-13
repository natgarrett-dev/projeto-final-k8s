terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

# Busca automática da AMI mais recente do Ubuntu 24.04 LTS (Noble)
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# Chave SSH para acesso às instâncias
resource "aws_key_pair" "deployer" {
  key_name   = "deployer-key-k8s"
  public_key = file(pathexpand(var.public_key_path))
}

# Security Group do Cluster Kubernetes
resource "aws_security_group" "k8s_sg" {
  name        = "k8s-projeto-final-sg"
  description = "Regras de rede para cluster MicroK8s"

  # SSH
  ingress {
    description = "SSH de qualquer origem"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Kubernetes API Server
  ingress {
    description = "Kubernetes API Server"
    from_port   = 6443
    to_port     = 6443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Faixa NodePort (30000-32767)
  ingress {
    description = "NodePort Services"
    from_port   = 30000
    to_port     = 32767
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Comunicação interna irrestrita entre os nós do cluster
  ingress {
    description = "Comunicacao interna entre nos K8s"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    self        = true
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "k8s-projeto-final-sg"
    Environment = "projeto-final"
  }
}

# Instância Master
resource "aws_instance" "k8s_master" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.instance_type
  key_name               = aws_key_pair.deployer.key_name
  vpc_security_group_ids = [aws_security_group.k8s_sg.id]

  tags = {
    Name        = "k8s-master"
    Environment = "projeto-final"
    Role        = "master"
  }
}

# Instâncias Workers (k8s-worker-1 e k8s-worker-2)
resource "aws_instance" "k8s_workers" {
  count                  = 2
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.instance_type
  key_name               = aws_key_pair.deployer.key_name
  vpc_security_group_ids = [aws_security_group.k8s_sg.id]

  tags = {
    Name        = "k8s-worker-${count.index + 1}"
    Environment = "projeto-final"
    Role        = "worker"
  }
}
