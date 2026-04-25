# Jenkins Controller & Agent Setup Guide

## Prerequisites
- AWS account with sufficient permissions
- Terraform ≥ 1.6 installed locally
- Your public IP (for Security Group rules)
- An EC2 Key Pair created in `us-east-1`

---

## Step 1 – Bootstrap S3 State Backend

> Do this **once before** running any other Terraform.

```bash
cd assignment-4/terraform

# Temporarily disable backend so we can create the bucket first
terraform init -backend=false
terraform apply -target=aws_s3_bucket.tf_state \
                -target=aws_s3_bucket_versioning.tf_state \
                -target=aws_s3_bucket_server_side_encryption_configuration.tf_state \
                -target=aws_dynamodb_table.tf_lock \
                -var="my_ip=<YOUR_IP>/32" \
                -var="key_pair_name=<YOUR_KEY>"

# Now initialise with the real backend
terraform init
```

---

## Step 2 – Provision Core Infrastructure

```bash
cd assignment-4/terraform
terraform apply \
  -var="my_ip=<YOUR_IP>/32" \
  -var="key_pair_name=<YOUR_KEY>"
```

Note the outputs: `vpc_id`, `public_subnet_a_id`, `private_subnet_a_id`.

---

## Step 3 – Provision Jenkins Controller & Agent

```bash
cd assignment-4/jenkins/terraform
terraform init
terraform apply \
  -var="my_ip=<YOUR_IP>/32" \
  -var="key_pair_name=<YOUR_KEY>" \
  -var="vpc_id=<VPC_ID>" \
  -var="public_subnet_id=<PUBLIC_SUBNET_A_ID>" \
  -var="private_subnet_id=<PRIVATE_SUBNET_A_ID>"
```

---

## Step 4 – Initial Jenkins Setup (UI)

1. SSH to controller: `ssh -i <key>.pem ec2-user@<CONTROLLER_IP>`
2. Retrieve initial password: `sudo cat /var/lib/jenkins/secrets/initialAdminPassword`
3. Open `http://<CONTROLLER_IP>:8080` in a browser
4. Complete the setup wizard:
   - Click **Install suggested plugins**
   - Create admin user (username: `admin`, choose a strong password)
5. Go to **Manage Jenkins → Plugins → Available** and install:
   - Blue Ocean, SonarQube Scanner, Pipeline Utility Steps, AnsiColor, Email Extension

---

## Step 5 – Configure the Build Agent

1. On the controller, generate an SSH key pair:
   ```bash
   ssh-keygen -t ed25519 -f ~/.ssh/jenkins-agent -N ""
   ```
2. Copy the public key to the agent:
   ```bash
   ssh -i <key>.pem ec2-user@<CONTROLLER_IP> \
     "cat ~/.ssh/jenkins-agent.pub" | \
   ssh -i <key>.pem ec2-user@<AGENT_PRIVATE_IP> \
     "mkdir -p /home/jenkins/.ssh && cat >> /home/jenkins/.ssh/authorized_keys"
   ```
3. In Jenkins UI → **Manage Jenkins → Nodes → New Node**:
   - Name: `linux-agent`
   - Type: Permanent Agent
   - Remote root: `/home/jenkins`
   - Labels: `linux-agent`
   - Launch method: SSH
   - Host: `<AGENT_PRIVATE_IP>`
   - Credentials: add the private key (`~/.ssh/jenkins-agent`)
4. Save and verify the agent comes **Online**.

---

## Step 6 – Jenkins Credentials (Global Domain)

Navigate to **Manage Jenkins → Credentials → (global) → Add Credential**:

| ID                  | Kind                         | Description                        |
|---------------------|------------------------------|------------------------------------|
| `aws-credentials`   | AWS Credentials              | Access Key + Secret                |
| `github-pat`        | Username with password       | GitHub PAT (username: ramisali007) |
| `sonarqube-token`   | Secret text                  | SonarQube project token            |
| `notify-email`      | Secret text                  | Recipient email address            |
| `ecr-credentials`   | Username with password       | AWS/ECR (use IAM role in prod)     |

---

## Step 7 – SonarQube Server Registration

1. In Jenkins → **Manage Jenkins → System → SonarQube servers**
2. Name: `sonarqube-server`
3. URL: `http://<SONARQUBE_IP>:9000`
4. Authentication token: select `sonarqube-token` credential

---

## Step 8 – Shared Library Registration

1. **Manage Jenkins → System → Global Pipeline Libraries → Add**
2. Name: `devops-shared-lib`
3. Default version: `main`
4. Retrieval method: Modern SCM → GitHub
5. Repository URL: `https://github.com/ramisali007/jenkins-shared-library`
6. Credentials: `github-pat`
7. **Do NOT** enable "Load implicitly"

---

## Step 9 – Multibranch Pipeline Job

1. New Item → **Multibranch Pipeline** → name: `devops-app`
2. Branch Sources → GitHub → credentials `github-pat`
3. Repository: `https://github.com/ramisali007/devops-assignment`
4. Build Configuration: by Jenkinsfile → Script Path: `assignment-4/pipelines/Jenkinsfile`
5. Scan → save

---

## Step 10 – GitHub Webhook

In your GitHub repo → **Settings → Webhooks → Add webhook**:
- Payload URL: `http://<CONTROLLER_IP>:8080/github-webhook/`
- Content type: `application/json`
- Events: `Just the push event` + `Pull requests`
