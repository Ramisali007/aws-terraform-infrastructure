# =============================================================================
# Terraform Variables Values - Assignment 03
# Student: Ramis Ali (22F-3703)
# =============================================================================

# AWS Configuration
aws_region  = "us-east-1"
environment = "dev"

# VPC Configuration
vpc_cidr             = "10.0.0.0/16"
public_subnet_cidrs  = ["10.0.1.0/24", "10.0.2.0/24"]
private_subnet_cidrs = ["10.0.10.0/24", "10.0.11.0/24"]

# EC2 Configuration
# Ubuntu 22.04 LTS AMI for us-east-1 (verify AMI ID in your region)
ami_id        = "ami-0c7217cdde317cfec"
instance_type = "t3.micro"
key_name      = "assignment03-key"

# Change this to your public IP for SSH access (format: "x.x.x.x/32")
# To find your IP, run: curl ifconfig.me
allowed_ip = "0.0.0.0/0"

# S3 Configuration
s3_bucket_prefix = "devops-assignment03"

# Auto Scaling Configuration
asg_min_size         = 1
asg_max_size         = 3
asg_desired_capacity = 1
scale_out_threshold  = 60
scale_in_threshold   = 20
cooldown_period      = 120

# Feature Toggles
create_standalone_instances = true
enable_asg                  = true
enable_alb                  = true
