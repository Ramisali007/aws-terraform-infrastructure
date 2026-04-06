# =============================================================================
# Outputs - Assignment 03
# Student: Ramis Ali (22F-3703)
# =============================================================================

# =============================================================================
# TASK 1: VPC Outputs
# =============================================================================
output "vpc_id" {
  description = "ID of the VPC"
  value       = module.vpc.vpc_id
}

output "vpc_cidr_block" {
  description = "CIDR block of the VPC"
  value       = module.vpc.vpc_cidr_block
}

output "public_subnet_ids" {
  description = "IDs of the public subnets"
  value       = module.vpc.public_subnet_ids
}

output "private_subnet_ids" {
  description = "IDs of the private subnets"
  value       = module.vpc.private_subnet_ids
}

output "internet_gateway_id" {
  description = "ID of the Internet Gateway"
  value       = module.vpc.internet_gateway_id
}

output "nat_gateway_id" {
  description = "ID of the NAT Gateway"
  value       = module.vpc.nat_gateway_id
}

output "nat_gateway_public_ip" {
  description = "Public IP of the NAT Gateway"
  value       = module.vpc.nat_gateway_public_ip
}

output "public_route_table_id" {
  description = "ID of the public route table"
  value       = module.vpc.public_route_table_id
}

output "private_route_table_id" {
  description = "ID of the private route table"
  value       = module.vpc.private_route_table_id
}

# =============================================================================
# TASK 2: Security Group Outputs
# =============================================================================
output "web_security_group_id" {
  description = "ID of the web server security group"
  value       = module.security.web_sg_id
}

output "db_security_group_id" {
  description = "ID of the database security group"
  value       = module.security.db_sg_id
}

output "alb_security_group_id" {
  description = "ID of the ALB security group"
  value       = module.security.alb_sg_id
}

# =============================================================================
# TASK 2: EC2 Outputs
# =============================================================================
output "web_instance_id" {
  description = "ID of the web server instance"
  value       = module.compute.web_instance_id
}

output "web_instance_public_ip" {
  description = "Public IP of the web server"
  value       = module.compute.web_instance_public_ip
}

output "db_instance_id" {
  description = "ID of the database server instance"
  value       = module.compute.db_instance_id
}

output "db_instance_private_ip" {
  description = "Private IP of the database server"
  value       = module.compute.db_instance_private_ip
}

output "ssh_key_pair_name" {
  description = "Name of the SSH key pair"
  value       = module.compute.key_pair_name
}

output "ssh_private_key_path" {
  description = "Path to the private SSH key"
  value       = module.compute.private_key_path
}

output "ssh_command" {
  description = "SSH command to connect to the web server"
  value       = var.create_standalone_instances ? "ssh -i ${module.compute.private_key_path} ubuntu@${module.compute.web_instance_public_ip}" : "N/A - standalone instances disabled"
}

# =============================================================================
# TASK 3: S3 Outputs
# =============================================================================
output "s3_bucket_name" {
  description = "Name of the S3 bucket for Terraform state"
  value       = aws_s3_bucket.terraform_state.id
}

output "s3_bucket_arn" {
  description = "ARN of the S3 bucket"
  value       = aws_s3_bucket.terraform_state.arn
}

output "dynamodb_table_name" {
  description = "Name of the DynamoDB table for state locking"
  value       = aws_dynamodb_table.terraform_locks.name
}

# =============================================================================
# TASK 4: Auto Scaling Outputs
# =============================================================================
output "launch_template_id" {
  description = "ID of the launch template"
  value       = var.enable_asg ? aws_launch_template.web[0].id : "N/A - ASG disabled"
}

output "asg_name" {
  description = "Name of the Auto Scaling Group"
  value       = var.enable_asg ? aws_autoscaling_group.web[0].name : "N/A - ASG disabled"
}

output "scale_out_policy_arn" {
  description = "ARN of the scale-out policy"
  value       = var.enable_asg ? aws_autoscaling_policy.scale_out[0].arn : "N/A - ASG disabled"
}

output "scale_in_policy_arn" {
  description = "ARN of the scale-in policy"
  value       = var.enable_asg ? aws_autoscaling_policy.scale_in[0].arn : "N/A - ASG disabled"
}

output "high_cpu_alarm_arn" {
  description = "ARN of the high CPU alarm"
  value       = var.enable_asg ? aws_cloudwatch_metric_alarm.high_cpu[0].arn : "N/A - ASG disabled"
}

output "low_cpu_alarm_arn" {
  description = "ARN of the low CPU alarm"
  value       = var.enable_asg ? aws_cloudwatch_metric_alarm.low_cpu[0].arn : "N/A - ASG disabled"
}

# =============================================================================
# TASK 5: ALB Outputs
# =============================================================================
output "alb_dns_name" {
  description = "DNS name of the Application Load Balancer"
  value       = var.enable_alb ? aws_lb.web[0].dns_name : "N/A - ALB disabled"
}

output "alb_arn" {
  description = "ARN of the Application Load Balancer"
  value       = var.enable_alb ? aws_lb.web[0].arn : "N/A - ALB disabled"
}

output "target_group_arn" {
  description = "ARN of the target group"
  value       = var.enable_alb ? aws_lb_target_group.web[0].arn : "N/A - ALB disabled"
}

output "alb_url" {
  description = "URL to access the application via ALB"
  value       = var.enable_alb ? "http://${aws_lb.web[0].dns_name}" : "N/A - ALB disabled"
}

# =============================================================================
# Useful Commands
# =============================================================================
output "stress_test_command" {
  description = "Command to run stress test on ASG instances"
  value       = "stress-ng --cpu 4 --timeout 300s"
}

output "backend_config_snippet" {
  description = "Backend configuration for remote state (add to backend.tf after first apply)"
  value       = <<-EOT
    # Add this to backend.tf after first apply:
    terraform {
      backend "s3" {
        bucket         = "${aws_s3_bucket.terraform_state.id}"
        key            = "terraform.tfstate"
        region         = "${var.aws_region}"
        dynamodb_table = "${aws_dynamodb_table.terraform_locks.name}"
        encrypt        = true
      }
    }
  EOT
}
