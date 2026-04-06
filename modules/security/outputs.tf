# =============================================================================
# Security Module Outputs
# =============================================================================

output "web_sg_id" {
  description = "ID of the web server security group"
  value       = aws_security_group.web.id
}

output "db_sg_id" {
  description = "ID of the database security group"
  value       = aws_security_group.db.id
}

output "alb_sg_id" {
  description = "ID of the ALB security group"
  value       = aws_security_group.alb.id
}

output "web_sg_name" {
  description = "Name of the web server security group"
  value       = aws_security_group.web.name
}

output "db_sg_name" {
  description = "Name of the database security group"
  value       = aws_security_group.db.name
}

output "alb_sg_name" {
  description = "Name of the ALB security group"
  value       = aws_security_group.alb.name
}
