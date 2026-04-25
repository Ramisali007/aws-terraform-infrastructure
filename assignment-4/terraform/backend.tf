terraform {
  required_version = ">= 1.6.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  backend "s3" {
    bucket         = "devops-a4-tfstate-ramisali007"
    key            = "assignment-4/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "devops-a4-tf-lock"
    encrypt        = true
  }
}

provider "aws" {
  region = var.aws_region
}
