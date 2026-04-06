# =============================================================================
# Packer Template - Custom AMI with Nginx
# Task 6: Code Reusability with Modules and Packer
# Student: Ramis Ali (22F-3703)
# =============================================================================

packer {
  required_plugins {
    amazon = {
      version = ">= 1.2.0"
      source  = "github.com/hashicorp/amazon"
    }
  }
}

# =============================================================================
# Variables
# =============================================================================
variable "aws_region" {
  type        = string
  default     = "us-east-1"
  description = "AWS region to build the AMI"
}

variable "instance_type" {
  type        = string
  default     = "t3.micro"
  description = "Instance type for building the AMI"
}

variable "ami_name_prefix" {
  type        = string
  default     = "devops-assignment03-nginx"
  description = "Prefix for the AMI name"
}

variable "environment" {
  type        = string
  default     = "dev"
  description = "Environment tag"
}

# =============================================================================
# Data Sources
# =============================================================================
data "amazon-ami" "ubuntu" {
  filters = {
    virtualization-type = "hvm"
    name                = "ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"
    root-device-type    = "ebs"
  }
  owners      = ["099720109477"]  # Canonical's AWS account ID
  most_recent = true
  region      = var.aws_region
}

# =============================================================================
# Source - Amazon EBS
# =============================================================================
source "amazon-ebs" "ubuntu" {
  ami_name      = "${var.ami_name_prefix}-{{timestamp}}"
  instance_type = var.instance_type
  region        = var.aws_region
  source_ami    = data.amazon-ami.ubuntu.id
  ssh_username  = "ubuntu"

  ami_description = "Custom AMI with Nginx pre-installed for DevOps Assignment 03"

  tags = {
    Name        = "${var.ami_name_prefix}-{{timestamp}}"
    Environment = var.environment
    Project     = "Assignment-03-DevOps"
    Team        = "Ramis-Kamil"
    ManagedBy   = "Packer"
    BaseAMI     = "{{ .SourceAMI }}"
    BuildTime   = "{{timestamp}}"
  }

  # Add tags to the snapshot
  snapshot_tags = {
    Name        = "${var.ami_name_prefix}-snapshot-{{timestamp}}"
    Environment = var.environment
    Project     = "Assignment-03-DevOps"
  }
}

# =============================================================================
# Build
# =============================================================================
build {
  name    = "nginx-webserver"
  sources = ["source.amazon-ebs.ubuntu"]

  # Update system and install packages
  provisioner "shell" {
    inline = [
      "echo '=== Updating system packages ==='",
      "sudo apt-get update -y",
      "sudo apt-get upgrade -y",
      
      "echo '=== Installing Nginx and curl ==='",
      "sudo apt-get install -y nginx curl stress-ng",
      
      "echo '=== Enabling Nginx service ==='",
      "sudo systemctl enable nginx",
      
      "echo '=== Creating custom welcome page ==='",
      "sudo tee /var/www/html/index.html > /dev/null <<'HTML'",
      "<!DOCTYPE html>",
      "<html>",
      "<head>",
      "    <title>DevOps Assignment 03 - Custom AMI</title>",
      "    <style>",
      "        body {",
      "            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;",
      "            text-align: center;",
      "            margin: 0;",
      "            padding: 0;",
      "            min-height: 100vh;",
      "            background: linear-gradient(135deg, #6366f1 0%, #8b5cf6 50%, #d946ef 100%);",
      "            color: white;",
      "            display: flex;",
      "            align-items: center;",
      "            justify-content: center;",
      "        }",
      "        .container {",
      "            background: rgba(255,255,255,0.1);",
      "            backdrop-filter: blur(10px);",
      "            padding: 50px;",
      "            border-radius: 20px;",
      "            box-shadow: 0 8px 32px rgba(0,0,0,0.3);",
      "            max-width: 600px;",
      "        }",
      "        h1 {",
      "            font-size: 2.5em;",
      "            margin-bottom: 20px;",
      "        }",
      "        .badge {",
      "            background: rgba(0,0,0,0.2);",
      "            padding: 10px 25px;",
      "            border-radius: 50px;",
      "            display: inline-block;",
      "            margin: 10px 5px;",
      "        }",
      "        .team {",
      "            margin-top: 30px;",
      "            font-size: 1.1em;",
      "        }",
      "        .packer-badge {",
      "            background: #00d1b2;",
      "            color: #000;",
      "            font-weight: bold;",
      "        }",
      "    </style>",
      "</head>",
      "<body>",
      "    <div class='container'>",
      "        <h1>🚀 DevOps Assignment 03</h1>",
      "        <h2>Custom AMI with Packer</h2>",
      "        <div class='badge packer-badge'>Built with Packer</div>",
      "        <div class='badge'>Nginx Pre-installed</div>",
      "        <div class='badge'>stress-ng Ready</div>",
      "        <div class='team'>",
      "            <p><strong>Team Members:</strong></p>",
      "            <p>Ramis Ali (22F-3703)</p>",
      "            <p>Kamil Mohsin (22F-3713)</p>",
      "            <p>Class: BSSE-8B</p>",
      "        </div>",
      "    </div>",
      "</body>",
      "</html>",
      "HTML",
      
      "echo '=== Starting Nginx ==='",
      "sudo systemctl start nginx",
      
      "echo '=== Cleaning up ==='",
      "sudo apt-get clean",
      "sudo rm -rf /var/lib/apt/lists/*",
      
      "echo '=== AMI Build Complete ==='",
      "nginx -v",
      "curl --version | head -1"
    ]
  }

  # Post-processor to display manifest
  post-processor "manifest" {
    output     = "packer-manifest.json"
    strip_path = true
  }
}
