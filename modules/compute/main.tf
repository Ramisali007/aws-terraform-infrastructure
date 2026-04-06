# =============================================================================
# Compute Module - Task 2: EC2 Instance Deployment
# =============================================================================

# =============================================================================
# SSH Key Pair
# =============================================================================
resource "tls_private_key" "main" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "aws_key_pair" "main" {
  key_name   = "${var.environment}-${var.key_name}"
  public_key = tls_private_key.main.public_key_openssh

  tags = {
    Name        = "${var.environment}-${var.key_name}"
    Environment = var.environment
  }
}

# Save private key locally
resource "local_file" "private_key" {
  content         = tls_private_key.main.private_key_pem
  filename        = "${path.root}/${var.environment}-${var.key_name}.pem"
  file_permission = "0400"
}

# =============================================================================
# EC2 Instance (Public - Web Server)
# =============================================================================
resource "aws_instance" "web" {
  count = var.create_web_instance ? 1 : 0

  ami                    = var.ami_id
  instance_type          = var.instance_type
  subnet_id              = var.public_subnet_id
  vpc_security_group_ids = var.web_security_group_ids
  key_name               = aws_key_pair.main.key_name
  iam_instance_profile   = var.instance_profile_name

  user_data = base64encode(<<-EOF
    #!/bin/bash
    apt-get update -y
    apt-get install -y nginx stress-ng curl
    
    # Get instance metadata token (IMDSv2)
    TOKEN=$(curl -X PUT "http://169.254.169.254/latest/api/token" -H "X-aws-ec2-metadata-token-ttl-seconds: 21600")
    
    # Get instance ID
    INSTANCE_ID=$(curl -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/instance-id)
    
    # Create custom HTML page displaying instance ID
    cat > /var/www/html/index.html <<HTML
    <!DOCTYPE html>
    <html>
    <head>
        <title>Web Server - ${var.environment}</title>
        <style>
            body { font-family: Arial, sans-serif; text-align: center; margin-top: 50px; background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); color: white; }
            .container { background: rgba(255,255,255,0.1); padding: 40px; border-radius: 10px; display: inline-block; }
            h1 { font-size: 2.5em; }
            .instance-id { font-size: 1.5em; background: rgba(0,0,0,0.2); padding: 10px 20px; border-radius: 5px; }
        </style>
    </head>
    <body>
        <div class="container">
            <h1>🚀 Welcome to ${var.environment} Web Server</h1>
            <p class="instance-id">Instance ID: <strong>$INSTANCE_ID</strong></p>
            <p>Nginx is running successfully!</p>
            <p>Team: Ramis Ali (22F-3703) & Kamil Mohsin (22F-3713)</p>
        </div>
    </body>
    </html>
HTML
    
    # Start nginx
    systemctl enable nginx
    systemctl start nginx
  EOF
  )

  tags = {
    Name        = "${var.environment}-web-server"
    Environment = var.environment
    Role        = "WebServer"
  }
}

# =============================================================================
# EC2 Instance (Private - Database Server)
# =============================================================================
resource "aws_instance" "db" {
  count = var.create_db_instance ? 1 : 0

  ami                    = var.ami_id
  instance_type          = var.instance_type
  subnet_id              = var.private_subnet_id
  vpc_security_group_ids = var.db_security_group_ids
  key_name               = aws_key_pair.main.key_name

  user_data = base64encode(<<-EOF
    #!/bin/bash
    apt-get update -y
    apt-get install -y mysql-server
    systemctl enable mysql
    systemctl start mysql
  EOF
  )

  tags = {
    Name        = "${var.environment}-db-server"
    Environment = var.environment
    Role        = "DatabaseServer"
  }
}
