variable "aws_region"        { default = "us-east-1" }
variable "project_name"      { default = "devops-a4" }
variable "vpc_cidr"          { default = "10.0.0.0/16" }
variable "public_subnet_cidr"  { default = "10.0.1.0/24" }
variable "private_subnet_cidr" { default = "10.0.2.0/24" }
variable "public_subnet2_cidr" { default = "10.0.3.0/24" }
variable "private_subnet2_cidr"{ default = "10.0.4.0/24" }
variable "availability_zones" {
  default = ["us-east-1a", "us-east-1b"]
}
variable "my_ip"             { description = "Your public IP in CIDR (e.g. 1.2.3.4/32)" }
variable "key_pair_name"     { description = "EC2 key pair name" }
variable "instance_type_jenkins"   { default = "t3.medium" }
variable "instance_type_sonar"     { default = "t3.small" }
variable "instance_type_app"       { default = "t3.micro" }
variable "ecr_repo_name"           { default = "devops-app" }
variable "app_image_tag"           { default = "latest" }
