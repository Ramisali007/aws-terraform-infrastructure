# =============================================================================
# Compute Module Variables
# =============================================================================

variable "ami_id" {
  description = "AMI ID for the EC2 instances"
  type        = string
}

variable "instance_type" {
  description = "Instance type for EC2 instances"
  type        = string
  default     = "t3.micro"

  validation {
    condition     = contains(["t3.micro", "t3.small", "t3.medium"], var.instance_type)
    error_message = "Instance type must be one of: t3.micro, t3.small, t3.medium."
  }
}

variable "key_name" {
  description = "Name for the SSH key pair"
  type        = string
  default     = "ssh-key"
}

variable "environment" {
  description = "Environment name for tagging"
  type        = string
  default     = "dev"
}

variable "public_subnet_id" {
  description = "Subnet ID for the public web server"
  type        = string
}

variable "private_subnet_id" {
  description = "Subnet ID for the private database server"
  type        = string
}

variable "web_security_group_ids" {
  description = "List of security group IDs for web server"
  type        = list(string)
}

variable "db_security_group_ids" {
  description = "List of security group IDs for database server"
  type        = list(string)
}

variable "instance_profile_name" {
  description = "IAM instance profile name for EC2"
  type        = string
  default     = ""
}

variable "create_web_instance" {
  description = "Whether to create the web instance"
  type        = bool
  default     = true
}

variable "create_db_instance" {
  description = "Whether to create the database instance"
  type        = bool
  default     = true
}
