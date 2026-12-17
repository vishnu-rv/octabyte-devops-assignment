# End-to-End System & CI/CD Architecture

## 1. Visual Architecture Diagram

```mermaid
flowchart TB
    Dev([Developer]) -->|Pull Request| PR[GitHub Actions: PR Checks<br/>pytest + Trivy Scan]
    Dev -->|Merge to main| CD[GitHub Actions: Deploy Pipeline<br/>Docker Build + Trivy + Docker Hub]

    CD -->|AWS SSM Keyless Deploy| StagingEC2
    CD -->|Manual Approval Gate| Prod[Production Release]

    subgraph AWS [AWS Cloud - ap-south-1]
        subgraph VPC [Custom VPC: 10.0.0.0/16]
            subgraph Public [Public Subnets - AZ1 & AZ2]
                IGW[Internet Gateway] --> ALB[Application Load Balancer<br/>Port 80]
                NAT[NAT Gateway]
            end

            subgraph Private [Private Subnets - AZ1 & AZ2]
                ALB -->|HTTP| StagingEC2[App EC2 Instance<br/>Docker: Flask + Gunicorn]
                StagingEC2 -->|Port 5432| RDS[(Amazon RDS PostgreSQL 15<br/>Automated Backups)]
                StagingEC2 -.->|Outbound Updates| NAT
            end
        end

        Secrets[AWS Secrets Manager] -.-> RDS
        CW[Amazon CloudWatch<br/>2 Dashboards + 3 Log Groups] -.-> StagingEC2
        CW -.-> RDS
        CW -.-> ALB
        TFState[S3 Backend + DynamoDB Lock] -.-> VPC
    end
```

## 2. Layer-by-Layer Design Decisions
- **VPC Isolation:** Public subnets host ALB & NAT Gateway; Private subnets isolate App EC2 & RDS PostgreSQL.
- **Security Groups:** Chained firewall rules (`0.0.0.0/0` -> ALB -> App EC2 -> RDS) with zero public SSH access.
- **CI/CD & Keyless Deploy:** GitHub Actions runs tests, Trivy scans, pushes to Docker Hub, deploys to Staging via AWS SSM, and requires manual approval for Production.
- **Monitoring & Secrets:** CloudWatch collects centralized logs & metrics across 2 dashboards; RDS credentials are stored in AWS Secrets Manager.
