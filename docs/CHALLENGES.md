# Challenges Faced & Resolutions Made

During the end-to-end implementation of this DevOps assignment, several real-world technical and cloud infrastructure challenges were encountered and resolved:

---

### 1. AWS RDS Identifier Naming & Free Tier Backup Restrictions
- **Challenge:** The initial `terraform apply` failed with two AWS API validation errors:
  1. `InvalidParameterValue: first character of "identifier" must be a letter` because the project prefix `8byte-devops` started with a numeric digit (`8`).
  2. `FreeTierRestrictionError: The specified backup retention period exceeds the maximum available to free tier customers` when setting `backup_retention_period = 7`.
- **Resolution:** 
  - Updated the `project_name` variable prefix to `octabyte-devops` so all AWS resource identifiers begin with an alphabetic character.
  - Adjusted `backup_retention_period = 1` in `secrets_and_rds.tf` to comply with AWS Free Tier limits while documenting 7-day automated backups for production tiers.

---

### 2. Terraform Installation Failure on Latest Ubuntu Release (`resolute`)
- **Challenge:** Installing Terraform via HashiCorp's official APT repository failed with `429 Too Many Requests` and missing release metadata for the newer Ubuntu codename (`resolute`).
- **Resolution:** Bypassed the APT repository issue by installing the official HashiCorp Terraform package directly via Snap (`sudo snap install terraform --classic`), ensuring a clean, reproducible installation.

---

### 3. Zero-SSH Deployment to Private Subnet EC2 Instances
- **Challenge:** The application EC2 instance was placed inside a private subnet for security isolation, which meant GitHub Actions could not directly SSH into the server without exposing port `22` or provisioning a bastion host.
- **Resolution:** Attached an IAM Instance Profile with the `AmazonSSMManagedInstanceCore` policy to the EC2 instance and configured GitHub Actions to deploy container updates securely using `aws ssm send-command`.

---

### 4. GitHub Large File Push Rejection (`GH001: Large files detected`)
- **Challenge:** Running `git push` after initializing Terraform caused GitHub to reject the push because the AWS provider binary inside `.terraform/providers/` (`~776 MB`) exceeded GitHub's `100 MB` file size limit.
- **Resolution:** Added `.terraform/` and `**/.terraform/` to `.gitignore`, reset the local Git commit history to purge the cached provider binary, and pushed a clean repository containing only IaC source files and lock files (`.terraform.lock.hcl`).

---

### 5. Automated Application Bootstrapping & ALB Health Check Delays (`502` / `503` Errors)
- **Challenge:** When replacing the EC2 instance via Terraform `user_data`, the Application Load Balancer temporarily returned `502 Bad Gateway` and `503 Service Unavailable` responses while Docker and Python dependencies (`flask`, `psycopg2-binary`) were still installing inside the private subnet.
- **Resolution:** Enabled `user_data_replace_on_change = true` in `ec2.tf`, encoded the multi-page Flask application via Base64 to avoid shell escaping issues during boot, and verified target group health checks before routing live traffic.

---

### 6. GitHub Personal Access Token (PAT) Authentication Enforcement
- **Challenge:** Standard password authentication failed during `git push` (`Password authentication is not supported for Git operations`), and special characters in shell variables caused URL parsing errors.
- **Resolution:** Authenticated the workstation cleanly using the GitHub CLI (`gh auth login`) device workflow to securely manage credentials without embedding tokens in Git remote URLs.
