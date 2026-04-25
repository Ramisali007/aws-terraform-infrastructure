# DevOps Assignment 4 – CI/CD Pipelines with Jenkins & Groovy

**GitHub:** [@ramisali007](https://github.com/ramisali007)  
**AWS Region:** `us-east-1`

---

## Team Contributions

| Member       | Tasks                                      |
|--------------|--------------------------------------------|
| Ramis Ali    | Tasks 1, 2, 5 (Jenkins setup, main pipeline, Docker/ECR/Trivy) |
| Kamil Mohsin | Tasks 3, 4, 6, 7 (Shared library, SonarQube, Terraform CI, Blue-Green) |

---

## Repository Structure

```
assignment-4/
├── app/                     # Node.js/Express application (Task 2)
│   ├── src/
│   ├── tests/
│   ├── Dockerfile           # Multi-stage (Task 5)
│   └── sonar-project.properties
├── jenkins/
│   ├── plugins.txt          # All installed plugins
│   ├── setup.md             # Step-by-step setup guide
│   └── terraform/           # EC2 for controller + agent (Task 1)
├── pipelines/
│   ├── Jenkinsfile          # Main app pipeline (Tasks 2–5)
│   ├── Jenkinsfile.infra    # Terraform pipeline (Task 6)
│   └── Jenkinsfile.rollback # Blue-Green rollback (Task 7)
├── terraform/               # Core AWS infrastructure (Tasks 4–7)
├── observability/           # Prometheus + Grafana (Task 8)
├── .trivyignore
└── README.md
```

**Shared Library** (separate repo):  
`https://github.com/ramisali007/jenkins-shared-library`

---

## Prerequisites

- AWS account with admin permissions in `us-east-1`
- Terraform ≥ 1.6.0 installed
- Your public IP address
- An EC2 Key Pair (`us-east-1`)
- Git

---

## Bringing Up the Full Environment

### 1. Bootstrap Terraform Backend (one-time)

```bash
cd assignment-4/terraform
terraform init -backend=false
terraform apply \
  -target=aws_s3_bucket.tf_state \
  -target=aws_s3_bucket_versioning.tf_state \
  -target=aws_s3_bucket_server_side_encryption_configuration.tf_state \
  -target=aws_dynamodb_table.tf_lock \
  -var="my_ip=$(curl -s ifconfig.me)/32" \
  -var="key_pair_name=<YOUR_KEY>"
terraform init   # now re-init with S3 backend
```

### 2. Provision Core Infrastructure

```bash
terraform apply \
  -var="my_ip=$(curl -s ifconfig.me)/32" \
  -var="key_pair_name=<YOUR_KEY>"
```

### 3. Provision Jenkins

```bash
cd assignment-4/jenkins/terraform
terraform init
terraform apply \
  -var="my_ip=$(curl -s ifconfig.me)/32" \
  -var="key_pair_name=<YOUR_KEY>" \
  -var="vpc_id=<VPC_ID>" \
  -var="public_subnet_id=<PUBLIC_SUBNET_A>" \
  -var="private_subnet_id=<PRIVATE_SUBNET_A>"
```

See `jenkins/setup.md` for the Jenkins UI configuration steps.

### 4. Start Observability Stack

```bash
cd assignment-4/observability
docker compose up -d
```

---

## Running Pipelines

| Pipeline        | Job Name           | How to Trigger                      |
|-----------------|--------------------|-------------------------------------|
| App CI/CD       | `devops-app`       | Push to any branch / open a PR      |
| Infra CI/CD     | `infra-pipeline`   | Manual run; choose ACTION parameter |
| Rollback        | `blue-green-rollback` | Manual run; no parameters needed |

---

## Tearing Down

```bash
# Destroy app infrastructure
cd assignment-4/terraform
terraform destroy -var="my_ip=$(curl -s ifconfig.me)/32" -var="key_pair_name=<YOUR_KEY>"

# Destroy Jenkins infrastructure
cd assignment-4/jenkins/terraform
terraform destroy ...

# Stop observability
cd assignment-4/observability
docker compose down -v
```

---

## Tagging the Final Submission

```bash
git tag assignment-4-final
git push origin assignment-4-final
```
