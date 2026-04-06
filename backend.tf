# =============================================================================
# Terraform Backend Configuration
# =============================================================================
# NOTE: This file configures remote state storage in S3 with DynamoDB locking.
# 
# IMPORTANT: Follow these steps to enable remote state:
#
# 1. First, run terraform with local state to create the S3 bucket and DynamoDB table:
#    terraform init
#    terraform apply
#
# 2. After the S3 bucket and DynamoDB table are created, uncomment the backend block below
#    and update the bucket name with the actual bucket name from terraform output
#
# 3. Run terraform init again to migrate state to S3:
#    terraform init -migrate-state
#
# =============================================================================

# Uncomment after first apply and update bucket name:
# terraform {
#   backend "s3" {
#     bucket         = "devops-assignment03-XXXXXXXX-22f3703"  # Replace with actual bucket name
#     key            = "terraform.tfstate"
#     region         = "us-east-1"
#     dynamodb_table = "dev-terraform-locks"
#     encrypt        = true
#   }
# }
