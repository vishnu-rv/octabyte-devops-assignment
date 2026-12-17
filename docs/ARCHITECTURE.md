cd ~/devops-assignment-8byte

cat << 'EOF' > docs/ARCHITECTURE.md
# End-to-End System & CI/CD Architecture

## 1. Architecture Flowchart

```mermaid
flowchart TB
    Dev([Developer]) -->|Pull Request| PR[GitHub Actions: PR Checks<br/>pytest + Trivy FS Scan]
    Dev -->|Merge to main| CD[GitHub Actions: Deploy Pipeline<br/>Build Docker + Trivy Scan + Docker Hub Push]

    CD -->|AWS SSM Keyless Deploy| StagingEC2
    CD -->|Manual Approval Gate| ProdNote[Production Release]

    subgraph AWS [AWS Cloud - ap-south-1]
        subgraph VPC [Custom VPC: 10.0.0.0/16]
            subgraph Public [Public Subnets - AZ1 & AZ2]
                IGW[Internet Gateway] --> ALB[Application Load Balancer<br/>Port 80]
                NAT[NAT Gateway]
            end

            subgraph Private [Private Subnets - AZ1 & AZ2]
                ALB -->|HTTP| StagingEC2[App EC2 Instance<br/>Docker: Flask + Gunicorn]
                StagingEC2 -->|Port 5432| RDS[(Amazon RDS PostgreSQL 15<br/>Automated Backups)]
                StagingEC2 -.->|Outbound Updates/Pulls| NAT
            end
        end

        Secrets[AWS Secrets Manager<br/>DB Credentials] -.-> RDS
        CW[Amazon CloudWatch<br/>2 Dashboards + 3 Log Groups] -.-> StagingEC2
        CW -.-> RDS
        CW -.-> ALB
        TFState[S3 Backend + DynamoDB Lock] -.-> VPC
    end
```

## 2. Layer-by-Layer Design Decisions

### A. Networking & Security (Defense in Depth)
- **VPC Isolation (`10.0.0.0/16`):** Spans two Availability Zones (`ap-south-1a`, `ap-south-1b`) for high availability.
- **Public vs. Private Subnets:** Only the Application Load Balancer (ALB) and NAT Gateway reside in public subnets. Application compute (EC2) and the PostgreSQL database (RDS) are strictly isolated in private subnets with zero direct internet access.
- **Chained Security Groups:**
  - `alb-sg`: Allows inbound HTTP (`80`) from `0.0.0.0/0`.
  - `app-sg`: Accepts traffic exclusively from `alb-sg` (no SSH port `22` exposed).
  - `rds-sg`: Accepts PostgreSQL (`5432`) traffic exclusively from `app-sg`.

### B. CI/CD & Keyless Deployment
- **Pull Request Gate (`.github/workflows/pr-checks.yml`):** Runs `pytest` unit tests and Trivy filesystem vulnerability scans before code merges.
- **Release Pipeline (`.github/workflows/deploy.yml`):** Builds Docker images, blocks `CRITICAL`/`HIGH` CVEs using Trivy, pushes immutable tags to Docker Hub, deploys to Staging via **AWS Systems Manager (SSM)** without SSH keys, pauses for **Manual Reviewer Approval**, and triggers Slack alerts on failures.

### C. State, Secrets & Observability
- **Terraform State:** Stored remotely in S3 with encryption enabled and DynamoDB state locking (`terraform/bootstrap`).
- **Secret Management:** Database credentials are generated dynamically and stored in **AWS Secrets Manager**.
- **Monitoring & Centralized Logging:** CloudWatch Log Groups capture application, system, and access logs, feeding two dashboards tracking Infrastructure/RDS metrics and Application golden signals (Request Rate, Latency, 5XX Errors).
EOF
