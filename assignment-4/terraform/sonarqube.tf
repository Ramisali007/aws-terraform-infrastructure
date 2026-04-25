# ──────────────────────────────────────────────────────────────────────────────
# SonarQube EC2 Instance – Task 4
# ──────────────────────────────────────────────────────────────────────────────

# Security Group – SonarQube
resource "aws_security_group" "sonarqube" {
  name        = "${local.name}-sonarqube-sg"
  description = "SonarQube: allow 9000 from my IP and Jenkins agent"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "SonarQube UI from my IP"
    from_port   = 9000
    to_port     = 9000
    protocol    = "tcp"
    cidr_blocks = [var.my_ip]
  }

  ingress {
    description     = "SonarQube from Jenkins agent SG"
    from_port       = 9000
    to_port         = 9000
    protocol        = "tcp"
    security_groups = [aws_security_group.jenkins_agent.id]
  }

  ingress {
    description = "SSH from my IP"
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

  tags = merge(local.tags, { Name = "${local.name}-sonarqube-sg" })
}

# Latest Amazon Linux 2 AMI
data "aws_ami" "amazon_linux_2" {
  most_recent = true
  owners      = ["amazon"]
  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }
}

# EC2 – SonarQube server (t3.small minimum)
resource "aws_instance" "sonarqube" {
  ami                    = data.aws_ami.amazon_linux_2.id
  instance_type          = var.instance_type_sonar
  subnet_id              = aws_subnet.public_a.id
  vpc_security_group_ids = [aws_security_group.sonarqube.id]
  key_name               = var.key_pair_name

  user_data = <<-EOF
    #!/bin/bash
    set -ex

    # System updates
    yum update -y

    # Install Docker
    amazon-linux-extras install docker -y
    systemctl enable docker
    systemctl start docker
    usermod -aG docker ec2-user

    # Kernel setting required by SonarQube
    sysctl -w vm.max_map_count=262144
    echo 'vm.max_map_count=262144' >> /etc/sysctl.conf

    # Run SonarQube with embedded H2 database
    docker run -d \
      --name sonarqube \
      --restart unless-stopped \
      -p 9000:9000 \
      -e SONAR_ES_BOOTSTRAP_CHECKS_DISABLE=true \
      sonarqube:10-community
  EOF

  root_block_device {
    volume_size = 30
    volume_type = "gp3"
    encrypted   = true
  }

  tags = merge(local.tags, { Name = "${local.name}-sonarqube" })
}
