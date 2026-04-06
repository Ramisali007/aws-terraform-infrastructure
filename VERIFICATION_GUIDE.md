# Assignment 03 - Complete Verification Guide
## Team: Ramis Ali (22F-3703) & Kamil Mohsin (22F-3713) | BSSE-8B

---

## ✅ REQUIREMENTS CHECKLIST

### TASK 1: Custom VPC with Subnetting and NAT Gateway (20 marks)

| Requirement | Status | How to Verify |
|------------|--------|---------------|
| VPC with CIDR 10.0.0.0/16 | ✅ | AWS Console → VPC → vpc-07600e75734e1642b |
| DNS support enabled | ✅ | VPC settings show DNS resolution: Enabled |
| DNS hostnames enabled | ✅ | VPC settings show DNS hostnames: Enabled |
| 2 Public subnets (10.0.1.0/24, 10.0.2.0/24) | ✅ | VPC → Subnets → Filter by "Public" |
| 2 Private subnets (10.0.10.0/24, 10.0.11.0/24) | ✅ | VPC → Subnets → Filter by "Private" |
| Different availability zones | ✅ | us-east-1a, us-east-1b |
| Internet Gateway attached | ✅ | VPC → Internet Gateways → igw-047def43b3d819c4c |
| Public route table with IGW | ✅ | Route Tables → dev-public-rt → 0.0.0.0/0 → IGW |
| Elastic IP for NAT | ✅ | EC2 → Elastic IPs → 54.158.125.146 |
| NAT Gateway in public subnet | ✅ | VPC → NAT Gateways → nat-0de3a38b26a9198ad |
| Private route table with NAT | ✅ | Route Tables → dev-private-rt → 0.0.0.0/0 → NAT |
| `depends_on` for NAT Gateway | ✅ | See modules/vpc/main.tf lines 83, 99 |
| `terraform output` blocks | ✅ | Run: `terraform output` |
| `terraform state list` | ✅ | Run: `terraform state list` (41 resources) |

**Commands to Run:**
```powershell
# Show all resources
terraform state list

# Show outputs
terraform output vpc_id
terraform output public_subnet_ids
terraform output private_subnet_ids
terraform output nat_gateway_id
```

**Traffic Flow Explanation:**
1. Private instance (10.0.10.x) sends traffic to internet (0.0.0.0/0)
2. Private route table directs traffic to NAT Gateway
3. NAT Gateway translates private IP → Elastic IP (54.158.125.146)
4. Traffic flows through Internet Gateway to the internet
5. Response follows reverse path

---

### TASK 2: Security Groups and EC2 Instance Deployment (20 marks)

| Requirement | Status | How to Verify |
|------------|--------|---------------|
| Web SG: HTTP (80) allowed | ✅ | EC2 → Security Groups → dev-web-sg |
| Web SG: HTTPS (443) allowed | ✅ | Inbound rules show port 443 |
| Web SG: SSH (22) from your IP | ✅ | Inbound rules show port 22 |
| DB SG: MySQL (3306) from Web SG only | ✅ | dev-db-sg → Source: sg-096f4b1d3e740c628 |
| DB SG: NOT from 0.0.0.0/0 | ✅ | No 0.0.0.0/0 in DB security group |
| All outbound traffic allowed | ✅ | Both SGs have 0.0.0.0/0 egress |
| t3.micro EC2 in public subnet | ✅ | EC2 → i-0f6c2469607b815c1 (dev-web-server) |
| Nginx with user_data | ✅ | Visit http://3.238.147.211 |
| HTML shows instance ID | ✅ | Page displays Instance ID |
| t3.micro EC2 in private subnet | ✅ | EC2 → i-0d139f8985582cc9a (dev-db-server) |
| SSH key pair via Terraform | ✅ | EC2 → Key Pairs → dev-assignment03-key |
| Variables in terraform.tfvars | ✅ | See terraform.tfvars file |
| Variable validation for instance_type | ✅ | Try: `terraform plan -var="instance_type=t2.micro"` |

**Commands to Run:**
```powershell
# Test Nginx welcome page
curl http://3.238.147.211

# SSH to public instance
ssh -i dev-assignment03-key.pem ubuntu@3.238.147.211

# From public instance, SSH to private (bastion pattern)
ssh -i dev-assignment03-key.pem ubuntu@10.0.10.111

# Test variable validation (should fail)
terraform plan -var="instance_type=t2.micro"
```

**Expected Error for Invalid Instance Type:**
```
Error: Invalid value for variable
Instance type must be one of: t3.micro, t3.small, t3.medium.
```

---

### TASK 3: S3 Bucket (10 marks)

| Requirement | Status | How to Verify |
|------------|--------|---------------|
| S3 bucket with unique name | ✅ | devops-assignment03-339d23d0-22f3703 |
| Versioning enabled | ✅ | S3 → Bucket → Properties → Versioning: Enabled |
| Server-side encryption (AES-256) | ✅ | Properties → Encryption: AES-256 |
| Public access blocked | ✅ | Permissions → Block all public access: On |
| IAM role for EC2 S3 access | ✅ | IAM → Roles → dev-ec2-s3-role |
| Policy allows read/write to bucket only | ✅ | Role → Permissions → dev-ec2-s3-policy |
| DynamoDB for state locking | ✅ | DynamoDB → dev-terraform-locks |

**Commands to Run:**
```powershell
# Check S3 bucket
aws s3 ls s3://devops-assignment03-339d23d0-22f3703

# Check versioning
aws s3api get-bucket-versioning --bucket devops-assignment03-339d23d0-22f3703

# Check encryption
aws s3api get-bucket-encryption --bucket devops-assignment03-339d23d0-22f3703
```

**To Enable Remote State (Task 3 Bonus):**
1. Edit `backend.tf`
2. Uncomment the backend block
3. Update bucket name to: `devops-assignment03-339d23d0-22f3703`
4. Run: `terraform init -migrate-state`

---

### TASK 4: Auto Scaling Group with CloudWatch Alarms (20 marks)

| Requirement | Status | How to Verify |
|------------|--------|---------------|
| Launch template with AMI, t3.micro, key pair | ✅ | EC2 → Launch Templates |
| user_data installs stress-ng | ✅ | Launch template → User data |
| ASG spans both public subnets | ✅ | ASG → Network: 2 subnets |
| min_size = 1 | ✅ | ASG → Group details |
| max_size = 3 | ✅ | ASG → Group details |
| desired_capacity = 1 | ✅ | ASG → Group details |
| Name tag propagates | ✅ | Instances tagged: dev-asg-instance |
| Scale-out policy (adjustment=1) | ✅ | ASG → Scaling policies |
| Scale-in policy (adjustment=-1) | ✅ | ASG → Scaling policies |
| High CPU alarm (>=60%, 2 periods, 60s) | ✅ | CloudWatch → Alarms → dev-high-cpu-alarm |
| Low CPU alarm (<=20%, 2 periods, 60s) | ✅ | CloudWatch → Alarms → dev-low-cpu-alarm |
| Cooldown 120 seconds | ✅ | Both policies have 120s cooldown |

**Commands to Test Auto Scaling:**
```bash
# 1. SSH into ASG instance
ssh -i dev-assignment03-key.pem ubuntu@44.205.22.150

# 2. Run stress test (raises CPU > 60%)
stress-ng --cpu 4 --timeout 300s

# 3. Watch ASG activity in AWS Console:
#    EC2 → Auto Scaling Groups → dev-web-asg → Activity tab

# 4. After 2-3 minutes, new instance should launch
# 5. Stop stress test, wait ~5 minutes for scale-in
```

---

### TASK 5: Elastic Load Balancer with Health Checks (20 marks)

| Requirement | Status | How to Verify |
|------------|--------|---------------|
| ALB type: application | ✅ | EC2 → Load Balancers → Type: application |
| Deployed across both public subnets | ✅ | ALB → Network mapping: 2 AZs |
| ALB Security Group (HTTP from 0.0.0.0/0) | ✅ | dev-alb-sg allows port 80 |
| Target group: HTTP, port 80 | ✅ | Target Groups → dev-web-tg |
| Health check path: / | ✅ | Health check settings |
| healthy_threshold = 2 | ✅ | Health check settings |
| unhealthy_threshold = 3 | ✅ | Health check settings |
| Listener on port 80 | ✅ | ALB → Listeners → HTTP:80 |
| ASG attached to target group | ✅ | Target group shows ASG instances |
| Healthy targets registered | ✅ | Target group → Targets → healthy |

**Commands to Test ALB:**
```powershell
# Access ALB
curl http://dev-web-alb-1562001819.us-east-1.elb.amazonaws.com

# Multiple requests to see load distribution
1..10 | ForEach-Object { 
    curl -s http://dev-web-alb-1562001819.us-east-1.elb.amazonaws.com | Select-String "Instance ID"
    Start-Sleep 1
}
```

**ALB URL:** http://dev-web-alb-1562001819.us-east-1.elb.amazonaws.com

---

### TASK 6: Code Reusability with Modules and Packer (10 marks)

| Requirement | Status | How to Verify |
|------------|--------|---------------|
| modules/vpc/ directory | ✅ | File exists with main.tf, variables.tf, outputs.tf |
| VPC module inputs | ✅ | vpc_cidr, public_subnet_cidrs, private_subnet_cidrs, environment |
| VPC module outputs | ✅ | vpc_id, public_subnet_ids, private_subnet_ids, nat_gateway_id |
| modules/compute/ directory | ✅ | File exists |
| Compute module inputs | ✅ | ami_id, instance_type, subnet_id, security_group_ids, key_name, environment |
| Compute module outputs | ✅ | public_ip, instance_id |
| modules/security/ directory | ✅ | File exists |
| Security module inputs | ✅ | vpc_id, environment |
| Security module outputs | ✅ | web_sg_id, db_sg_id |
| Packer template (build.pkr.hcl) | ✅ | packer/build.pkr.hcl |
| Packer installs Nginx, curl | ✅ | See provisioner block |
| Custom index.html | ✅ | Welcome message in template |

**Cross-Module References in main.tf:**
```hcl
# VPC outputs used by Security module
module.vpc.vpc_id → module.security.vpc_id

# VPC outputs used by Compute module  
module.vpc.public_subnet_ids[0] → module.compute.public_subnet_id
module.vpc.private_subnet_ids[0] → module.compute.private_subnet_id

# Security outputs used by Compute module
module.security.web_sg_id → module.compute.web_security_group_ids
module.security.db_sg_id → module.compute.db_security_group_ids

# Compute outputs used by Launch Template
module.compute.key_pair_name → aws_launch_template.web.key_name
```

**To Build Custom AMI with Packer:**
```powershell
cd packer
packer init build.pkr.hcl
packer build -var-file=variables.pkrvars.hcl build.pkr.hcl
```

---

## 📸 SCREENSHOTS NEEDED FOR REPORT

### Task 1:
1. `terraform plan` output
2. `terraform apply` output
3. VPC Console showing CIDR 10.0.0.0/16
4. Subnets Console (public and private)
5. Route Tables Console (showing IGW and NAT routes)
6. `terraform state list` output
7. `terraform output` showing VPC ID, subnet IDs, NAT Gateway ID

### Task 2:
1. Security Group rules for dev-web-sg
2. Security Group rules for dev-db-sg (showing source is web SG)
3. Nginx welcome page in browser (http://3.238.147.211)
4. EC2 Console showing both instances
5. Terminal: SSH into public instance
6. Terminal: SSH from public to private (bastion)
7. Terminal: Error when trying invalid instance_type

### Task 3:
1. S3 bucket in Console
2. Bucket versioning: Enabled
3. Bucket encryption: AES-256
4. Public access: All blocked
5. DynamoDB table: dev-terraform-locks
6. (Optional) .tfstate file in S3 after migration

### Task 4:
1. Launch template in Console
2. ASG showing min=1, max=3, desired=1
3. Scaling policies
4. CloudWatch alarms (both)
5. Terminal: stress-ng command running
6. CloudWatch alarm in ALARM state
7. ASG Activity History showing scale-out
8. ASG Activity History showing scale-in

### Task 5:
1. ALB in Console
2. ALB DNS name
3. Target group with health check settings
4. Healthy targets (at least 2)
5. Browser showing ALB response
6. Multiple requests showing different instance IDs

### Task 6:
1. Project folder structure
2. `terraform plan` showing module usage
3. Packer template content
4. (Optional) Packer build output
5. (Optional) Custom AMI in EC2 → AMIs

---

## 🔧 USEFUL COMMANDS REFERENCE

```powershell
# Initialize Terraform
terraform init

# Plan changes
terraform plan

# Apply changes
terraform apply

# Show all outputs
terraform output

# List all resources
terraform state list

# Destroy everything (when done)
terraform destroy

# SSH to web server
ssh -i dev-assignment03-key.pem ubuntu@3.238.147.211

# Test ALB
curl http://dev-web-alb-1562001819.us-east-1.elb.amazonaws.com

# Stress test for auto scaling
ssh -i dev-assignment03-key.pem ubuntu@44.205.22.150
stress-ng --cpu 4 --timeout 300s
```

---

## 📊 CURRENT DEPLOYMENT STATUS

| Resource | ID/Value |
|----------|----------|
| VPC | vpc-07600e75734e1642b |
| Public Subnet 1 | subnet-07c50e4a142f2108c (10.0.1.0/24) |
| Public Subnet 2 | subnet-0641812f6d8261702 (10.0.2.0/24) |
| Private Subnet 1 | subnet-04d051a5dbdda0c99 (10.0.10.0/24) |
| Private Subnet 2 | subnet-0975d98db30a20f0d (10.0.11.0/24) |
| Internet Gateway | igw-047def43b3d819c4c |
| NAT Gateway | nat-0de3a38b26a9198ad |
| NAT Elastic IP | 54.158.125.146 |
| Web Server | i-0f6c2469607b815c1 (3.238.147.211) |
| DB Server | i-0d139f8985582cc9a (10.0.10.111) |
| Web Security Group | sg-096f4b1d3e740c628 |
| DB Security Group | sg-03bbc8d2a43d4c420 |
| ALB Security Group | sg-03c89fa46c1aade2e |
| S3 Bucket | devops-assignment03-339d23d0-22f3703 |
| DynamoDB Table | dev-terraform-locks |
| ASG | dev-web-asg |
| ALB DNS | dev-web-alb-1562001819.us-east-1.elb.amazonaws.com |
| SSH Key | dev-assignment03-key.pem |

---

## ⚠️ IMPORTANT NOTES

1. **Don't forget to destroy resources** when done to avoid AWS charges:
   ```
   terraform destroy
   ```

2. **NAT Gateway charges** apply even when idle (~$0.045/hour)

3. **Take screenshots** as you verify each requirement

4. **For the report**, explain each screenshot - don't just paste images

5. **Git workflow**: Create branches per task, merge via pull requests

---

## 👥 TEAM CONTRIBUTION

| Task | Assigned To |
|------|-------------|
| Task 1: VPC | Ramis Ali (22F-3703) |
| Task 2: Security & EC2 | Kamil Mohsin (22F-3713) |
| Task 3: S3 | Ramis Ali (22F-3703) |
| Task 4: ASG & CloudWatch | Kamil Mohsin (22F-3713) |
| Task 5: ALB | Ramis Ali (22F-3703) |
| Task 6: Modules & Packer | Kamil Mohsin (22F-3713) |
