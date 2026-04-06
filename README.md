# AWS Infrastructure with Terraform - Assignment 03

## 🎓 Student Information

| Name          | Roll Number | Class   | Tasks Completed                 |
|---------------|-------------|---------|----------------------------------|
| Ramis Ali     | 22F-3703    | BSSE-8B | All Tasks (1-6)                 |

**Course:** DevOps  
**Submission Date:** April 2026

---

## 📋 Project Overview

This project provisions a **complete AWS infrastructure** using Terraform with **zero manual steps** in the AWS Console. The infrastructure demonstrates enterprise-grade cloud architecture including:

| Component | Description |
|-----------|-------------|
| 🌐 VPC | Custom VPC (10.0.0.0/16) with 4 subnets across 2 AZs |
| 🔒 Security | Layered security groups with least-privilege access |
| 💻 Compute | EC2 instances in public/private subnets |
| 📦 Storage | S3 bucket with versioning, encryption, and state locking |
| ⚖️ Auto Scaling | ASG with CloudWatch-triggered scaling policies |
| 🔄 Load Balancing | Application Load Balancer with health checks |
| 📁 Modules | Reusable Terraform modules for VPC, Security, Compute |
| 🏗️ Packer | Custom AMI with pre-installed Nginx and tools |

**Total Resources Created:** 41  
**AWS Region:** us-east-1 (N. Virginia)

---

## ✅ Task Completion Summary

| Task | Description | Marks | Status |
|------|-------------|-------|--------|
| 1 | Custom VPC with Subnetting and NAT Gateway | 20 | ✅ Complete |
| 2 | Security Groups and EC2 Instance Deployment | 20 | ✅ Complete |
| 3 | S3 Bucket with Versioning and Encryption | 10 | ✅ Complete |
| 4 | Auto Scaling Group with CloudWatch Alarms | 20 | ✅ Complete |
| 5 | Elastic Load Balancer with Health Checks | 20 | ✅ Complete |
| 6 | Code Reusability with Modules and Packer | 10 | ✅ Complete |
| **Total** | | **100** | ✅ |

---

## 🛠️ Prerequisites

- **Terraform** >= 1.0.0
- **AWS CLI** configured with appropriate credentials
- **Packer** >= 1.8.0 (for Task 6 - Custom AMI)
- **Git** for version control

---

## 📂 Project Structure

```
Assignment 03 Devops/
├── 📄 main.tf                    # Root module - orchestrates all resources
├── 📄 variables.tf               # Input variable definitions with validation
├── 📄 outputs.tf                 # Output definitions (41 outputs)
├── 📄 terraform.tfvars           # Variable values
├── 📄 providers.tf               # AWS provider configuration
├── 📄 backend.tf                 # S3 remote state backend (optional)
├── 📁 modules/
│   ├── 📁 vpc/                   # VPC Module (Task 1 & 6)
│   │   ├── main.tf               # VPC, Subnets, IGW, NAT, Routes
│   │   ├── variables.tf          # vpc_cidr, subnet_cidrs, environment
│   │   └── outputs.tf            # vpc_id, subnet_ids, nat_gateway_id
│   ├── 📁 security/              # Security Groups Module (Task 2 & 6)
│   │   ├── main.tf               # Web SG, DB SG, ALB SG
│   │   ├── variables.tf          # vpc_id, environment, allowed_ip
│   │   └── outputs.tf            # web_sg_id, db_sg_id, alb_sg_id
│   └── 📁 compute/               # EC2 Compute Module (Task 2 & 6)
│       ├── main.tf               # EC2 instances, Key Pair
│       ├── variables.tf          # ami_id, instance_type, subnet_id
│       └── outputs.tf            # instance_ids, public_ip, private_ip
├── 📁 packer/                    # Packer Templates (Task 6)
│   ├── build.pkr.hcl             # Custom AMI template
│   └── variables.pkrvars.hcl     # Packer variables
├── 📄 ASSIGNMENT_03_REPORT.txt   # Detailed submission report
├── 📄 VERIFICATION_GUIDE.md      # Step-by-step verification guide
└── 📄 README.md                  # This file
```

## Task Breakdown

### Task 1: Custom VPC with Subnetting and NAT Gateway (20 marks)
**Contributor: Ramis Ali (22F-3703)**

Resources created:
- VPC with CIDR 10.0.0.0/16, DNS support enabled
- 2 Public subnets (10.0.1.0/24, 10.0.2.0/24)
- 2 Private subnets (10.0.10.0/24, 10.0.11.0/24)
- Internet Gateway
- NAT Gateway with Elastic IP
- Public and Private route tables

Traffic flow from private subnet to internet:
1. Private instance sends traffic to 0.0.0.0/0
2. Private route table directs traffic to NAT Gateway
3. NAT Gateway translates private IP to its Elastic IP
4. Traffic flows through Internet Gateway to the internet

### Task 2: Security Groups and EC2 Instance Deployment (20 marks)
**Contributor: Ramis Ali (22F-3703)**

Security Groups:
- **Web Server SG**: HTTP (80), HTTPS (443), SSH (22) from allowed IP
- **Database SG**: MySQL (3306) from Web SG only, SSH from Web SG (bastion)
- **ALB SG**: HTTP (80), HTTPS (443) from 0.0.0.0/0

EC2 Instances:
- Public web server with Nginx (user_data script)
- Private database server

### Task 3: S3 Bucket (10 marks)
**Contributor: Ramis Ali (22F-3703)**

- S3 bucket with unique name using random_id
- Versioning enabled
- AES-256 server-side encryption
- Public access blocked
- IAM role for EC2 S3 access
- DynamoDB table for state locking

### Task 4: Auto Scaling Group with CloudWatch Alarms (20 marks)
**Contributor: Ramis Ali (22F-3703)**

- Launch template with stress-ng pre-installed
- ASG: min=1, max=3, desired=1
- Scale-out policy: CPU >= 60% for 2 periods
- Scale-in policy: CPU <= 20% for 2 periods
- 120s cooldown period

### Task 5: Elastic Load Balancer with Health Checks (20 marks)
**Contributor: Ramis Ali (22F-3703)**

- Application Load Balancer across public subnets
- Target group with health checks on path "/"
- HTTP listener on port 80
- ASG attached to target group

### Task 6: Code Reusability with Terraform Modules and Packer (10 marks)
**Contributor: Ramis Ali (22F-3703)**

Modules:
- `modules/vpc/` - VPC module with inputs and outputs
- `modules/security/` - Security Groups module
- `modules/compute/` - EC2 compute module

Packer:
- Custom AMI with Nginx and curl pre-installed
- Custom welcome page

---

## 🚀 Quick Start Guide

### Step 1: Clone and Navigate
```bash
git clone <repository-url>
cd "Assignment 03 Devops"
```

### Step 2: Configure AWS Credentials
```bash
# Option 1: AWS CLI
aws configure

# Option 2: Environment Variables
export AWS_ACCESS_KEY_ID="your-access-key"
export AWS_SECRET_ACCESS_KEY="your-secret-key"
export AWS_DEFAULT_REGION="us-east-1"
```

### Step 3: Update Variables
Edit `terraform.tfvars` to customize:
```hcl
# Change to your public IP for SSH access (recommended)
allowed_ip = "YOUR_IP/32"  # e.g., "203.0.113.50/32"

# Verify the AMI ID for your region
ami_id = "ami-0c7217cdde317cfec"  # Ubuntu 22.04 for us-east-1
```

### Step 4: Initialize and Apply
```bash
# Initialize Terraform
terraform init

# Preview changes
terraform plan

# Apply configuration (creates 41 resources)
terraform apply
```

### Step 5: Verify Deployment
```bash
# View all outputs
terraform output

# List all resources
terraform state list
```

---

## 🔑 Key Resources Created

| Resource | ID/Name | Details |
|----------|---------|---------|
| VPC | `vpc-07600e75734e1642b` | CIDR: 10.0.0.0/16 |
| Public Subnet 1 | `subnet-07c50e4a142f2108c` | 10.0.1.0/24 (us-east-1a) |
| Public Subnet 2 | `subnet-0641812f6d8261702` | 10.0.2.0/24 (us-east-1b) |
| Private Subnet 1 | `subnet-04d051a5dbdda0c99` | 10.0.10.0/24 (us-east-1a) |
| Private Subnet 2 | `subnet-0975d98db30a20f0d` | 10.0.11.0/24 (us-east-1b) |
| NAT Gateway | `nat-0de3a38b26a9198ad` | EIP: 54.158.125.146 |
| Web Server | `i-0f6c2469607b815c1` | Public IP: 3.238.147.211 |
| DB Server | `i-0d139f8985582cc9a` | Private IP: 10.0.10.111 |
| S3 Bucket | `devops-assignment03-339d23d0-22f3703` | Versioned, Encrypted |
| ALB DNS | `dev-web-alb-1562001819.us-east-1.elb.amazonaws.com` | HTTP:80 |
| ASG | `dev-web-asg` | min:1, max:3, desired:1 |

---

## 🧪 Testing Commands

### SSH Access
```bash
# SSH to Web Server (Public)
ssh -i dev-assignment03-key.pem ubuntu@3.238.147.211

# Bastion Pattern: SSH to Private DB via Web Server
scp -i dev-assignment03-key.pem dev-assignment03-key.pem ubuntu@3.238.147.211:~/
ssh -i dev-assignment03-key.pem ubuntu@3.238.147.211
# Then from web server:
ssh -i dev-assignment03-key.pem ubuntu@10.0.10.111
```

### Test Load Balancer
```bash
# Access ALB
curl http://dev-web-alb-1562001819.us-east-1.elb.amazonaws.com

# Watch load distribution (when ASG has 2+ instances)
watch -n 1 'curl -s http://dev-web-alb-1562001819.us-east-1.elb.amazonaws.com | grep "Instance ID"'
```

### Test Auto Scaling
```bash
# SSH into an ASG instance and run stress test
ssh -i dev-assignment03-key.pem ubuntu@<ASG_INSTANCE_IP>
stress-ng --cpu 4 --timeout 300s

# Monitor in AWS Console:
# - CloudWatch → Alarms → dev-high-cpu-alarm (should go to ALARM)
# - EC2 → Auto Scaling Groups → dev-web-asg → Activity (new instance launches)
```

### Test Variable Validation
```bash
# This should FAIL with validation error
terraform plan -var="instance_type=t2.micro"

# Expected error:
# Error: Invalid value for variable
# Instance type must be one of: t3.micro, t3.small, t3.medium.
```

---

## 🏗️ Building Custom AMI with Packer

### Initialize and Build
```bash
cd packer
packer init build.pkr.hcl
packer build -var-file=variables.pkrvars.hcl build.pkr.hcl
```

### Update Terraform with New AMI
After Packer build completes, update `terraform.tfvars`:
```hcl
ami_id = "ami-xxxxxxxxxx"  # Your Packer-built AMI ID
```

---

## 🔧 Remote State Configuration (Optional)

After the first `terraform apply`, you can migrate state to S3:

1. Note the S3 bucket name from outputs
2. Edit `backend.tf` and uncomment the backend block:
```hcl
terraform {
  backend "s3" {
    bucket         = "devops-assignment03-339d23d0-22f3703"
    key            = "terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "dev-terraform-locks"
    encrypt        = true
  }
}
```
3. Run migration:
```bash
terraform init -migrate-state
```

---

## 🗑️ Cleanup

**⚠️ Important:** Destroy all resources when done to avoid AWS charges!

```bash
terraform destroy
```

Confirm with "yes" when prompted. Then verify in AWS Console:
- [ ] VPC and all subnets deleted
- [ ] EC2 instances terminated
- [ ] NAT Gateway deleted (charges ~$0.045/hour)
- [ ] Load Balancer deleted
- [ ] S3 bucket deleted
- [ ] DynamoDB table deleted

---

## 🐛 Troubleshooting

### Invalid Instance Type Error
```
Error: Invalid value for variable
Instance type must be one of: t3.micro, t3.small, t3.medium.
```
**Solution:** Use only t3.micro, t3.small, or t3.medium

### SSH Connection Refused
1. Check security group allows your IP on port 22
2. Verify the instance is in "running" state
3. Confirm you're using the correct key file (`dev-assignment03-key.pem`)

### Health Check Failing
1. Verify Nginx is running: `sudo systemctl status nginx`
2. Check security group allows traffic from ALB
3. Confirm health check path is `/`

### Direct HTTP Access Blocked
This is **expected behavior** (Task 5 requirement). HTTP traffic to web servers is only allowed from the ALB Security Group, not from the internet directly. Access via ALB URL instead.

---

## 🏛️ Architecture Diagram

```
                            ┌─────────────────────────────────────────────────────────────┐
                            │                    AWS Cloud (us-east-1)                    │
                            │                                                             │
     ┌─────────────┐        │   ┌─────────────────────────────────────────────────────┐  │
     │   Internet  │◄───────┼───│              Internet Gateway (igw-047...)          │  │
     └─────────────┘        │   └─────────────────────────────────────────────────────┘  │
            │               │                            │                               │
            │               │                            ▼                               │
            │               │   ┌─────────────────────────────────────────────────────┐  │
            │               │   │        Application Load Balancer (dev-web-alb)      │  │
            │               │   │     DNS: dev-web-alb-1562001819.us-east-1.elb...    │  │
            │               │   └─────────────────────────────────────────────────────┘  │
            │               │                     │                 │                    │
            │               │         ┌───────────┘                 └───────────┐        │
            │               │         ▼                                         ▼        │
            │               │   ┌─────────────────────┐       ┌─────────────────────┐   │
            │               │   │  Public Subnet 1    │       │  Public Subnet 2    │   │
            │               │   │    10.0.1.0/24      │       │    10.0.2.0/24      │   │
            │               │   │    (us-east-1a)     │       │    (us-east-1b)     │   │
            │               │   │  ┌───────────────┐  │       │  ┌───────────────┐  │   │
            │               │   │  │ ASG Instance  │  │       │  │ ASG Instance  │  │   │
            │               │   │  │   (Nginx)     │  │       │  │   (Nginx)     │  │   │
            │               │   │  └───────────────┘  │       │  └───────────────┘  │   │
            │               │   │  ┌───────────────┐  │       │                     │   │
            │               │   │  │ NAT Gateway   │  │       │                     │   │
            │               │   │  │ 54.158.125.146│  │       │                     │   │
            │               │   │  └───────────────┘  │       │                     │   │
            │               │   └─────────────────────┘       └─────────────────────┘   │
            │               │              │                                             │
            │               │              ▼                                             │
            │               │   ┌─────────────────────────────────────────────────────┐  │
            │               │   │                 Private Subnets                      │  │
            │               │   │  ┌──────────────────┐    ┌──────────────────┐       │  │
            │               │   │  │ Private Subnet 1 │    │ Private Subnet 2 │       │  │
            │               │   │  │  10.0.10.0/24    │    │  10.0.11.0/24    │       │  │
            │               │   │  │  (us-east-1a)    │    │  (us-east-1b)    │       │  │
            │               │   │  │ ┌──────────────┐ │    │                  │       │  │
            │               │   │  │ │  DB Server   │ │    │                  │       │  │
            │               │   │  │ │ 10.0.10.111  │ │    │                  │       │  │
            │               │   │  │ └──────────────┘ │    │                  │       │  │
            │               │   │  └──────────────────┘    └──────────────────┘       │  │
            │               │   └─────────────────────────────────────────────────────┘  │
            │               │                                                             │
            │               └─────────────────────────────────────────────────────────────┘
            │
            │       ┌─────────────────────┐
            └───────│ S3: terraform-state │
                    │ DynamoDB: locks     │
                    └─────────────────────┘
```

---

## 📊 Task Details

### Task 1: VPC (20 marks)
- ✅ VPC with CIDR 10.0.0.0/16 and DNS enabled
- ✅ 2 Public subnets in different AZs
- ✅ 2 Private subnets in different AZs
- ✅ Internet Gateway attached
- ✅ NAT Gateway with Elastic IP
- ✅ Route tables configured correctly
- ✅ `depends_on` for NAT Gateway
- ✅ Terraform outputs for VPC, subnets, NAT Gateway

### Task 2: Security Groups & EC2 (20 marks)
- ✅ Web SG: HTTP(80), HTTPS(443), SSH(22)
- ✅ DB SG: MySQL(3306) from Web SG only
- ✅ EC2 in public subnet with Nginx + Instance ID page
- ✅ EC2 in private subnet
- ✅ SSH key pair via Terraform
- ✅ Variables in terraform.tfvars
- ✅ instance_type validation

### Task 3: S3 Bucket (10 marks)
- ✅ Unique bucket name with random_id
- ✅ Versioning enabled
- ✅ AES-256 encryption
- ✅ Public access blocked
- ✅ IAM role for EC2 S3 access
- ✅ DynamoDB for state locking

### Task 4: Auto Scaling (20 marks)
- ✅ Launch template with stress-ng
- ✅ ASG: min=1, max=3, desired=1
- ✅ Scale-out policy (+1 at CPU >= 60%)
- ✅ Scale-in policy (-1 at CPU <= 20%)
- ✅ CloudWatch alarms (2 periods, 60s)
- ✅ 120s cooldown

### Task 5: ALB (20 marks)
- ✅ Application Load Balancer
- ✅ ALB SG: HTTP from 0.0.0.0/0
- ✅ Web SG: HTTP only from ALB SG
- ✅ Target group with health checks
- ✅ HTTP listener on port 80
- ✅ ASG attached to target group

### Task 6: Modules & Packer (10 marks)
- ✅ modules/vpc/ with inputs/outputs
- ✅ modules/security/ with inputs/outputs
- ✅ modules/compute/ with inputs/outputs
- ✅ Cross-module references
- ✅ Packer template (packer/build.pkr.hcl)

---

## 📝 License

This project is created for educational purposes as part of DevOps Assignment 03.

---

## 👥 Contact

For questions or issues, contact:
- **Ramis Ali** - 22F-3703
