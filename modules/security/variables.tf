# =============================================================================
# Security Module Variables
# =============================================================================

variable "vpc_id" {
  description = "ID of the VPC"
  type        = string
}

variable "environment" {
  description = "Environment name for tagging"
  type        = string
  default     = "dev"
}

variable "allowed_ip" {
  description = "IP address allowed to SSH (CIDR format, e.g., 1.2.3.4/32)"
  type        = string
  default     = "0.0.0.0/0"
}
