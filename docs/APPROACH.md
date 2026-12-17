# Implementation Approach

## Phase 1: Infrastructure as Code (Terraform)
- Separated state management (`terraform/bootstrap`) from environment resources (`terraform/staging`) using an S3 backend with DynamoDB state locking to prevent concurrent state corruption.
- Split Terraform resources into dedicated, maintainable files (`vpc.tf`, `security_groups.tf`, `secrets_and_rds.tf`, `ec2.tf`, `alb.tf`, `variables.tf`, `outputs.tf`).

## Phase 2: Deployment Automation (GitHub Actions)
- **PR Gate (`pr-checks.yml`):** Runs `pytest` unit tests and filesystem vulnerability scanning via Trivy before code merges.
- **Release Pipeline (`deploy.yml`):** Builds multi-layer Docker images, runs container image security scans, pushes immutable SHA-tagged images to Docker Hub, deploys to Staging via AWS SSM, and pauses at a GitHub Environment gate for manual reviewer approval before Production rollout.

## Phase 3: Monitoring & Centralized Logging
- Provisioned CloudWatch Log Groups for application, system, and access logs along with a metric filter counting `ERROR` log events.
- Built two CloudWatch dashboards separating Infrastructure/RDS health from Application golden signals (Request Rate, Latency, 5XX Errors).
