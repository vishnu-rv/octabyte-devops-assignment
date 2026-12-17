# End-to-End DevOps Infrastructure & CI/CD Pipeline (Octa Byte AI Assignment)

This repository implements an end-to-end automated AWS infrastructure, CI/CD deployment pipeline, and centralized observability stack for a containerized Python/PostgreSQL application.

## 1. Architecture Overview
- **Networking:** Custom VPC (`10.0.0.0/16`) across 2 Availability Zones with Public Subnets (ALB, NAT Gateway) and Private Subnets (Application EC2, PostgreSQL RDS).
- **Compute & Load Balancing:** Application Load Balancer (ALB) routing HTTP traffic to an EC2 instance running Dockerized Flask/Gunicorn containers.
- **Database:** Managed PostgreSQL 15 on Amazon RDS inside isolated private subnets.
- **CI/CD:** GitHub Actions automating PR unit tests, Trivy vulnerability scanning, Docker Hub image publishing, SSM-based deployments to Staging, and gated Production releases with Slack alerts.
- **Observability:** Amazon CloudWatch Log Groups and two operational dashboards tracking Infrastructure, Database, and Application performance.

## 2. How to Set Up and Run
### Prerequisites
- AWS CLI configured with appropriate IAM permissions
- Terraform `>= 1.5`
- GitHub Repository Secrets (`DOCKER_USERNAME`, `DOCKER_PASSWORD`, `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, `STAGING_EC2_ID`, `PROD_EC2_ID`, `SLACK_WEBHOOK_URL`)

### Step 1: Bootstrap Remote State
```bash
cd terraform/bootstrap
terraform init
terraform apply -auto-approve
```

### Step 2: Provision Core Infrastructure
Update the S3 bucket name in `terraform/staging/backend.tf`, then run:
```bash
cd ../staging
terraform init
terraform apply -auto-approve
```

### Step 3: Deploy Monitoring & Dashboards
```bash
cd ../../monitoring
terraform init
terraform apply -auto-approve
```

## 3. Security Considerations
- **Network Isolation:** Application EC2 and RDS instances reside in private subnets with zero direct internet ingress.
- **Least-Privilege Security Groups:** ALB allows port 80 from `0.0.0.0/0`; App SG accepts traffic only from ALB SG; RDS SG accepts port 5432 only from App SG.
- **Keyless Deployments:** Used AWS Systems Manager (SSM) IAM roles instead of opening SSH port 22 or managing `.pem` keys.
- **Container & Supply Chain Security:** Non-root container user (`appuser`) in Dockerfile and automated Trivy scanning blocking `HIGH`/`CRITICAL` CVEs.
- **Secret Management:** Database credentials are dynamically generated and stored in **AWS Secrets Manager**.

## 4. Cost Optimization Measures
- **Right-Sizing:** Used Free Tier eligible `t3.micro` for EC2 and `db.t3.micro` for RDS.
- **Single NAT Gateway:** Used a single NAT Gateway for non-production workloads to minimize hourly NAT costs.
- **Log Retention Policies:** Configured 7-day retention on CloudWatch Log Groups to prevent unbounded storage charges.
- **Teardown Ready:** Modular Terraform state allows instant `terraform destroy` when environments are idle.

## 5. Backup Strategy
- **Automated RDS Snapshots:** Enabled automated daily backups on Amazon RDS (`backup_retention_period`) for point-in-time recovery.
- **Versioned Terraform State:** Enabled S3 bucket versioning on the remote state bucket to recover from accidental state corruption.
