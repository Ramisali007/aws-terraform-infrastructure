# =============================================================================
# Compute Module Outputs
# =============================================================================

output "web_instance_id" {
  description = "ID of the web server instance"
  value       = var.create_web_instance ? aws_instance.web[0].id : null
}

output "web_instance_public_ip" {
  description = "Public IP of the web server instance"
  value       = var.create_web_instance ? aws_instance.web[0].public_ip : null
}

output "web_instance_private_ip" {
  description = "Private IP of the web server instance"
  value       = var.create_web_instance ? aws_instance.web[0].private_ip : null
}

output "db_instance_id" {
  description = "ID of the database server instance"
  value       = var.create_db_instance ? aws_instance.db[0].id : null
}

output "db_instance_private_ip" {
  description = "Private IP of the database server instance"
  value       = var.create_db_instance ? aws_instance.db[0].private_ip : null
}

output "key_pair_name" {
  description = "Name of the created key pair"
  value       = aws_key_pair.main.key_name
}

output "private_key_path" {
  description = "Path to the private key file"
  value       = local_file.private_key.filename
}

output "private_key_pem" {
  description = "Private key in PEM format"
  value       = tls_private_key.main.private_key_pem
  sensitive   = true
}
