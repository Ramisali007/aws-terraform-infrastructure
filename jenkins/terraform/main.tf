terraform {
  required_version = ">= 1.6.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
  # Reuse same backend as main infra
  backend "s3" {
    bucket         = "devops-a4-tfstate-ramisali007"
    key            = "assignment-4/jenkins.tfstate"
    region         = "us-east-1"
    dynamodb_table = "devops-a4-tf-lock"
    encrypt        = true
  }
}

provider "aws" { region = var.aws_region }

variable "aws_region"    { default = "us-east-1" }
variable "key_pair_name" { description = "EC2 key pair name" }
variable "my_ip"         { description = "Your public IP in CIDR e.g. 1.2.3.4/32" }
variable "vpc_id"        { description = "VPC ID from main terraform output" }
variable "public_subnet_id"  { description = "Public subnet ID for controller" }
variable "private_subnet_id" { description = "Private subnet ID for agent" }

locals {
  tags = { Project = "devops-a4", ManagedBy = "Terraform" }
}

data "aws_ami" "amazon_linux_2" {
  most_recent = true
  owners      = ["amazon"]
  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }
}

# ── Security Groups ────────────────────────────────────────────────────────────
resource "aws_security_group" "controller" {
  name        = "devops-a4-jenkins-ctrl-sg"
  vpc_id      = var.vpc_id

  ingress {
    from_port   = 8080
    to_port     = 8080
    protocol    = "tcp"
    cidr_blocks = [var.my_ip]
  }
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.my_ip]
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = merge(local.tags, { Name = "jenkins-ctrl-sg" })
}

resource "aws_security_group" "agent" {
  name   = "devops-a4-jenkins-agent-sg"
  vpc_id = var.vpc_id

  ingress {
    description     = "SSH from controller"
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [aws_security_group.controller.id]
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = merge(local.tags, { Name = "jenkins-agent-sg" })
}

# ── Jenkins Controller EC2 ────────────────────────────────────────────────────
resource "aws_instance" "jenkins_controller" {
  ami                    = data.aws_ami.amazon_linux_2.id
  instance_type          = "t3.medium"
  subnet_id              = var.public_subnet_id
  vpc_security_group_ids = [aws_security_group.controller.id]
  key_name               = var.key_pair_name
  associate_public_ip_address = true

  user_data = <<-EOF
    #!/bin/bash
    set -ex

    # ── Java 17 ──
    amazon-linux-extras enable corretto17
    yum install -y java-17-amazon-corretto-headless

    # ── Jenkins LTS ──
    wget -O /etc/yum.repos.d/jenkins.repo https://pkg.jenkins.io/redhat-stable/jenkins.repo
    rpm --import https://pkg.jenkins.io/redhat-stable/jenkins.io-2023.key
    yum upgrade -y
    yum install -y jenkins

    # ── Git ──
    yum install -y git

    # ── Docker ──
    amazon-linux-extras install docker -y
    systemctl enable docker && systemctl start docker
    usermod -aG docker jenkins

    # ── AWS CLI v2 ──
    curl -fsSL "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o /tmp/awscliv2.zip
    unzip /tmp/awscliv2.zip -d /tmp
    /tmp/aws/install

    # ── Terraform ──
    TF_VER="1.8.5"
    curl -fsSL "https://releases.hashicorp.com/terraform/$${TF_VER}/terraform_$${TF_VER}_linux_amd64.zip" -o /tmp/tf.zip
    unzip /tmp/tf.zip -d /usr/local/bin

    # ── Start Jenkins ──
    systemctl enable jenkins && systemctl start jenkins
  EOF

  root_block_device {
    volume_size = 50
    volume_type = "gp3"
    encrypted   = true
  }
  tags = merge(local.tags, { Name = "jenkins-controller" })
}

# ── Jenkins Agent EC2 (private subnet) ───────────────────────────────────────
resource "aws_instance" "jenkins_agent" {
  ami                    = data.aws_ami.amazon_linux_2.id
  instance_type          = "t3.medium"
  subnet_id              = var.private_subnet_id
  vpc_security_group_ids = [aws_security_group.agent.id]
  key_name               = var.key_pair_name

  user_data = <<-EOF
    #!/bin/bash
    set -ex

    # ── Java 17 ──
    amazon-linux-extras enable corretto17
    yum install -y java-17-amazon-corretto-headless

    # ── Git ──
    yum install -y git

    # ── Docker ──
    amazon-linux-extras install docker -y
    systemctl enable docker && systemctl start docker

    # ── AWS CLI v2 ──
    curl -fsSL "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o /tmp/awscliv2.zip
    unzip /tmp/awscliv2.zip -d /tmp && /tmp/aws/install

    # ── Terraform ──
    TF_VER="1.8.5"
    curl -fsSL "https://releases.hashicorp.com/terraform/$${TF_VER}/terraform_$${TF_VER}_linux_amd64.zip" -o /tmp/tf.zip
    unzip /tmp/tf.zip -d /usr/local/bin

    # ── tfsec ──
    curl -fsSL https://github.com/aquasecurity/tfsec/releases/latest/download/tfsec-linux-amd64 -o /usr/local/bin/tfsec
    chmod +x /usr/local/bin/tfsec

    # ── Trivy ──
    curl -fsSL https://github.com/aquasecurity/trivy/releases/latest/download/trivy_0.50.1_Linux-64bit.tar.gz | tar -xz -C /usr/local/bin trivy

    # ── SonarScanner ──
    SONAR_VER="5.0.1.3006"
    curl -fsSL "https://binaries.sonarsource.com/Distribution/sonar-scanner-cli/sonar-scanner-cli-$${SONAR_VER}-linux.zip" -o /tmp/sonar.zip
    unzip /tmp/sonar.zip -d /opt
    ln -sf /opt/sonar-scanner-$${SONAR_VER}-linux/bin/sonar-scanner /usr/local/bin/sonar-scanner

    # ── Jenkins user for SSH agent ──
    useradd -m -s /bin/bash jenkins
    mkdir -p /home/jenkins/.ssh
    # (Public key is added manually via controller after provisioning)
  EOF

  root_block_device {
    volume_size = 50
    volume_type = "gp3"
    encrypted   = true
  }
  tags = merge(local.tags, { Name = "jenkins-agent", Label = "linux-agent" })
}

output "controller_public_ip" { value = aws_instance.jenkins_controller.public_ip }
output "agent_private_ip"     { value = aws_instance.jenkins_agent.private_ip }
