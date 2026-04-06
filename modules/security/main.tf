# =============================================================================
# Security Module - Task 2: Security Groups
# =============================================================================

# =============================================================================
# ALB Security Group (Created first to allow web SG to reference it)
# Allows HTTP from anywhere
# =============================================================================
resource "aws_security_group" "alb" {
  name        = "${var.environment}-alb-sg"
  description = "Security group for Application Load Balancer"
  vpc_id      = var.vpc_id

  # HTTP from anywhere
  ingress {
    description = "HTTP from anywhere"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # HTTPS from anywhere
  ingress {
    description = "HTTPS from anywhere"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # All outbound traffic
  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "${var.environment}-alb-sg"
    Environment = var.environment
  }
}

# =============================================================================
# Web Server Security Group (Public)
# Task 5: HTTP traffic only from ALB Security Group (not from internet directly)
# =============================================================================
resource "aws_security_group" "web" {
  name        = "${var.environment}-web-sg"
  description = "Security group for public web servers"
  vpc_id      = var.vpc_id

  # HTTP from ALB Security Group ONLY (Task 5 requirement)
  ingress {
    description     = "HTTP from ALB only"
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [aws_security_group.alb.id]
  }

  # HTTPS from specified IP
  ingress {
    description = "HTTPS from specified IP"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = [var.allowed_ip]
  }

  # SSH from specified IP only
  ingress {
    description = "SSH from specified IP"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.allowed_ip]
  }

  # All outbound traffic
  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "${var.environment}-web-sg"
    Environment = var.environment
  }
}

# =============================================================================
# Database Security Group (Private)
# Only allows MySQL connections from Web Security Group
# =============================================================================
resource "aws_security_group" "db" {
  name        = "${var.environment}-db-sg"
  description = "Security group for private database servers"
  vpc_id      = var.vpc_id

  # MySQL from Web Server Security Group only (NOT from 0.0.0.0/0)
  ingress {
    description     = "MySQL from web servers"
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [aws_security_group.web.id]
  }

  # SSH from Web Server Security Group (for bastion pattern)
  ingress {
    description     = "SSH from web servers (bastion)"
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [aws_security_group.web.id]
  }

  # All outbound traffic
  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "${var.environment}-db-sg"
    Environment = var.environment
  }
}
