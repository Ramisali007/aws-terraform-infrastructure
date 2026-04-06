# =============================================================================
# Input Variables - Assignment 03
# =============================================================================

# -----------------------------------------------------------------------------
# General Variables
# -----------------------------------------------------------------------------
variable "aws_region" {
  description = "AWS region to deploy resources"
  type        = string
  default     = "us-east-1"
}

variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
  default     = "dev"
}

# -----------------------------------------------------------------------------
# VPC Variables
# -----------------------------------------------------------------------------
variable "vpc_cidr" {
  description = "CIDR block for VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidrs" {
  description = "List of CIDR blocks for public subnets"
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "private_subnet_cidrs" {
  description = "List of CIDR blocks for private subnets"
  type        = list(string)
  default     = ["10.0.10.0/24", "10.0.11.0/24"]
}

# -----------------------------------------------------------------------------
# EC2 Variables
# -----------------------------------------------------------------------------
variable "ami_id" {
  description = "AMI ID for EC2 instances (Ubuntu 22.04 LTS)"
  type        = string
  # Default Ubuntu 22.04 LTS AMI for us-east-1 (update as needed)
  default = "ami-0c7217cdde317cfec"
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"

  validation {
    condition     = contains(["t3.micro", "t3.small", "t3.medium"], var.instance_type)
    error_message = "Instance type must be one of: t3.micro, t3.small, t3.medium."
  }
}

variable "key_name" {
  description = "Name of the SSH key pair"
  type        = string
  default     = "assignment03-key"
}

variable "allowed_ip" {
  description = "IP address allowed for SSH access (CIDR format)"
  type        = string
  default     = "0.0.0.0/0" # Change to your IP, e.g., "1.2.3.4/32"
}

# -----------------------------------------------------------------------------
# S3 Variables
# -----------------------------------------------------------------------------
variable "s3_bucket_prefix" {
  description = "Prefix for S3 bucket name"
  type        = string
  default     = "terraform-state"
}

# -----------------------------------------------------------------------------
# Auto Scaling Variables
# -----------------------------------------------------------------------------
variable "asg_min_size" {
  description = "Minimum size of the Auto Scaling Group"
  type        = number
  default     = 1
}

variable "asg_max_size" {
  description = "Maximum size of the Auto Scaling Group"
  type        = number
  default     = 3
}

variable "asg_desired_capacity" {
  description = "Desired capacity of the Auto Scaling Group"
  type        = number
  default     = 1
}

variable "scale_out_threshold" {
  description = "CPU threshold for scaling out"
  type        = number
  default     = 60
}

variable "scale_in_threshold" {
  description = "CPU threshold for scaling in"
  type        = number
  default     = 20
}

variable "cooldown_period" {
  description = "Cooldown period in seconds"
  type        = number
  default     = 120
}

# -----------------------------------------------------------------------------
# Feature Toggles
# -----------------------------------------------------------------------------
variable "create_standalone_instances" {
  description = "Create standalone EC2 instances (web and db)"
  type        = bool
  default     = true
}

variable "enable_asg" {
  description = "Enable Auto Scaling Group"
  type        = bool
  default     = true
}

variable "enable_alb" {
  description = "Enable Application Load Balancer"
  type        = bool
  default     = true
}
