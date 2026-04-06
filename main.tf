# =============================================================================
# Main Configuration - Assignment 03
# Student: Ramis Ali (22F-3703)
# Class: BSSE-8B
# =============================================================================

# Random ID for unique resource naming
resource "random_id" "unique" {
  byte_length = 4
}

# =============================================================================
# TASK 1: VPC Module
# =============================================================================
module "vpc" {
  source = "./modules/vpc"

  vpc_cidr             = var.vpc_cidr
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
  environment          = var.environment
}

# =============================================================================
# TASK 2: Security Module
# =============================================================================
module "security" {
  source = "./modules/security"

  vpc_id      = module.vpc.vpc_id
  environment = var.environment
  allowed_ip  = var.allowed_ip
}

# =============================================================================
# TASK 2: Compute Module (Standalone EC2 Instances)
# =============================================================================
module "compute" {
  source = "./modules/compute"

  ami_id                 = var.ami_id
  instance_type          = var.instance_type
  key_name               = var.key_name
  environment            = var.environment
  public_subnet_id       = module.vpc.public_subnet_ids[0]
  private_subnet_id      = module.vpc.private_subnet_ids[0]
  web_security_group_ids = [module.security.web_sg_id]
  db_security_group_ids  = [module.security.db_sg_id]
  instance_profile_name  = aws_iam_instance_profile.ec2_s3_profile.name
  create_web_instance    = var.create_standalone_instances
  create_db_instance     = var.create_standalone_instances
}

# =============================================================================
# TASK 3: S3 Bucket with Versioning and Encryption
# =============================================================================
resource "aws_s3_bucket" "terraform_state" {
  bucket = "${var.s3_bucket_prefix}-${random_id.unique.hex}-22f3703"

  tags = {
    Name        = "${var.environment}-terraform-state"
    Environment = var.environment
    Purpose     = "Terraform State Storage"
  }
}

# Enable versioning
resource "aws_s3_bucket_versioning" "terraform_state" {
  bucket = aws_s3_bucket.terraform_state.id

  versioning_configuration {
    status = "Enabled"
  }
}

# Enable server-side encryption (AES-256)
resource "aws_s3_bucket_server_side_encryption_configuration" "terraform_state" {
  bucket = aws_s3_bucket.terraform_state.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
    bucket_key_enabled = true
  }
}

# Block all public access
resource "aws_s3_bucket_public_access_block" "terraform_state" {
  bucket = aws_s3_bucket.terraform_state.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# DynamoDB table for state locking
resource "aws_dynamodb_table" "terraform_locks" {
  name         = "${var.environment}-terraform-locks"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "LockID"

  attribute {
    name = "LockID"
    type = "S"
  }

  tags = {
    Name        = "${var.environment}-terraform-locks"
    Environment = var.environment
    Purpose     = "Terraform State Locking"
  }
}

# =============================================================================
# TASK 3: IAM Role for EC2 to access S3
# =============================================================================
resource "aws_iam_role" "ec2_s3_role" {
  name = "${var.environment}-ec2-s3-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })

  tags = {
    Name        = "${var.environment}-ec2-s3-role"
    Environment = var.environment
  }
}

# IAM policy for S3 bucket access
resource "aws_iam_role_policy" "ec2_s3_policy" {
  name = "${var.environment}-ec2-s3-policy"
  role = aws_iam_role.ec2_s3_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:ListBucket",
          "s3:DeleteObject"
        ]
        Resource = [
          aws_s3_bucket.terraform_state.arn,
          "${aws_s3_bucket.terraform_state.arn}/*"
        ]
      }
    ]
  })
}

# IAM instance profile
resource "aws_iam_instance_profile" "ec2_s3_profile" {
  name = "${var.environment}-ec2-s3-profile"
  role = aws_iam_role.ec2_s3_role.name

  tags = {
    Name        = "${var.environment}-ec2-s3-profile"
    Environment = var.environment
  }
}

# =============================================================================
# TASK 4: Launch Template for Auto Scaling Group
# =============================================================================
resource "aws_launch_template" "web" {
  count = var.enable_asg ? 1 : 0

  name_prefix   = "${var.environment}-web-lt-"
  image_id      = var.ami_id
  instance_type = var.instance_type
  key_name      = module.compute.key_pair_name

  network_interfaces {
    associate_public_ip_address = true
    security_groups             = [module.security.web_sg_id]
  }

  iam_instance_profile {
    name = aws_iam_instance_profile.ec2_s3_profile.name
  }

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
        <title>ASG Instance - ${var.environment}</title>
        <style>
            body { font-family: Arial, sans-serif; text-align: center; margin-top: 50px; background: linear-gradient(135deg, #11998e 0%, #38ef7d 100%); color: white; }
            .container { background: rgba(255,255,255,0.1); padding: 40px; border-radius: 10px; display: inline-block; }
            h1 { font-size: 2.5em; }
            .instance-id { font-size: 1.5em; background: rgba(0,0,0,0.2); padding: 10px 20px; border-radius: 5px; }
        </style>
    </head>
    <body>
        <div class="container">
            <h1>🚀 Auto Scaling Group Instance</h1>
            <p class="instance-id">Instance ID: <strong>$INSTANCE_ID</strong></p>
            <p>Environment: ${var.environment}</p>
            <p>stress-ng installed for CPU load testing</p>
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

  tag_specifications {
    resource_type = "instance"
    tags = {
      Name        = "${var.environment}-asg-instance"
      Environment = var.environment
    }
  }

  tags = {
    Name        = "${var.environment}-launch-template"
    Environment = var.environment
  }

  lifecycle {
    create_before_destroy = true
  }
}

# =============================================================================
# TASK 4: Auto Scaling Group
# =============================================================================
resource "aws_autoscaling_group" "web" {
  count = var.enable_asg ? 1 : 0

  name                = "${var.environment}-web-asg"
  vpc_zone_identifier = module.vpc.public_subnet_ids
  min_size            = var.asg_min_size
  max_size            = var.asg_max_size
  desired_capacity    = var.asg_desired_capacity
  health_check_type   = "ELB"
  health_check_grace_period = 300

  launch_template {
    id      = aws_launch_template.web[0].id
    version = "$Latest"
  }

  # Attach to target group if ALB is enabled
  target_group_arns = var.enable_alb ? [aws_lb_target_group.web[0].arn] : []

  tag {
    key                 = "Name"
    value               = "${var.environment}-asg-instance"
    propagate_at_launch = true
  }

  tag {
    key                 = "Environment"
    value               = var.environment
    propagate_at_launch = true
  }

  lifecycle {
    create_before_destroy = true
  }
}

# =============================================================================
# TASK 4: Auto Scaling Policies
# =============================================================================
# Scale-out policy
resource "aws_autoscaling_policy" "scale_out" {
  count = var.enable_asg ? 1 : 0

  name                   = "${var.environment}-scale-out"
  scaling_adjustment     = 1
  adjustment_type        = "ChangeInCapacity"
  cooldown               = var.cooldown_period
  autoscaling_group_name = aws_autoscaling_group.web[0].name
}

# Scale-in policy
resource "aws_autoscaling_policy" "scale_in" {
  count = var.enable_asg ? 1 : 0

  name                   = "${var.environment}-scale-in"
  scaling_adjustment     = -1
  adjustment_type        = "ChangeInCapacity"
  cooldown               = var.cooldown_period
  autoscaling_group_name = aws_autoscaling_group.web[0].name
}

# =============================================================================
# TASK 4: CloudWatch Alarms
# =============================================================================
# High CPU alarm (scale out)
resource "aws_cloudwatch_metric_alarm" "high_cpu" {
  count = var.enable_asg ? 1 : 0

  alarm_name          = "${var.environment}-high-cpu-alarm"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 60
  statistic           = "Average"
  threshold           = var.scale_out_threshold
  alarm_description   = "Scale out when CPU >= ${var.scale_out_threshold}% for 2 consecutive periods"
  alarm_actions       = [aws_autoscaling_policy.scale_out[0].arn]

  dimensions = {
    AutoScalingGroupName = aws_autoscaling_group.web[0].name
  }

  tags = {
    Name        = "${var.environment}-high-cpu-alarm"
    Environment = var.environment
  }
}

# Low CPU alarm (scale in)
resource "aws_cloudwatch_metric_alarm" "low_cpu" {
  count = var.enable_asg ? 1 : 0

  alarm_name          = "${var.environment}-low-cpu-alarm"
  comparison_operator = "LessThanOrEqualToThreshold"
  evaluation_periods  = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 60
  statistic           = "Average"
  threshold           = var.scale_in_threshold
  alarm_description   = "Scale in when CPU <= ${var.scale_in_threshold}% for 2 consecutive periods"
  alarm_actions       = [aws_autoscaling_policy.scale_in[0].arn]

  dimensions = {
    AutoScalingGroupName = aws_autoscaling_group.web[0].name
  }

  tags = {
    Name        = "${var.environment}-low-cpu-alarm"
    Environment = var.environment
  }
}

# =============================================================================
# TASK 5: Application Load Balancer
# =============================================================================
resource "aws_lb" "web" {
  count = var.enable_alb ? 1 : 0

  name               = "${var.environment}-web-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [module.security.alb_sg_id]
  subnets            = module.vpc.public_subnet_ids

  enable_deletion_protection = false

  tags = {
    Name        = "${var.environment}-web-alb"
    Environment = var.environment
  }
}

# Target Group
resource "aws_lb_target_group" "web" {
  count = var.enable_alb ? 1 : 0

  name     = "${var.environment}-web-tg"
  port     = 80
  protocol = "HTTP"
  vpc_id   = module.vpc.vpc_id

  health_check {
    enabled             = true
    healthy_threshold   = 2
    unhealthy_threshold = 3
    timeout             = 5
    interval            = 30
    path                = "/"
    protocol            = "HTTP"
    matcher             = "200"
  }

  tags = {
    Name        = "${var.environment}-web-tg"
    Environment = var.environment
  }
}

# ALB Listener
resource "aws_lb_listener" "web" {
  count = var.enable_alb ? 1 : 0

  load_balancer_arn = aws_lb.web[0].arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.web[0].arn
  }

  tags = {
    Name        = "${var.environment}-web-listener"
    Environment = var.environment
  }
}
