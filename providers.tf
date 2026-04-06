# =============================================================================
# Terraform AWS Infrastructure - Assignment 03
# Student: Ramis Ali (22F-3703)
# Class: BSSE-8B
# =============================================================================

terraform {
  required_version = ">= 1.0.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    tls = {
      source  = "hashicorp/tls"
      version = "~> 4.0"
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }
}

# AWS Provider Configuration
provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = "Assignment-03-DevOps"
      Team        = "Ramis-Kamil"
      ManagedBy   = "Terraform"
      Environment = var.environment
    }
  }
}
