# Challenges Faced & Resolutions

1. **AWS RDS Naming & Free Tier Constraints**
   - *Challenge:* Initial `terraform apply` failed because RDS identifiers must start with an alphabetic character (`8byte-...` was rejected) and Free Tier accounts restrict `backup_retention_period` to 1 day.
   - *Resolution:* Updated `project_name` prefix to `octabyte-devops` and adjusted `backup_retention_period = 1` in `secrets_and_rds.tf` (documented 7-day retention for production tiers).

2. **Terraform Installation on Newer Ubuntu Releases**
   - *Challenge:* HashiCorp's APT repository lacked release metadata for the latest Ubuntu codename (`resolute`), causing `apt install terraform` to fail.
   - *Resolution:* Installed the official HashiCorp Terraform package cleanly using `snap install terraform --classic`.

3. **Zero-SSH Deployment to Private Subnet EC2**
   - *Challenge:* Deploying updated Docker containers from GitHub Actions to an EC2 instance inside a private subnet without exposing SSH (port 22) or managing bastion hosts.
   - *Resolution:* Attached `AmazonSSMManagedInstanceCore` IAM role to the EC2 instance and used `aws ssm send-command` inside GitHub Actions for secure, auditable container updates.
