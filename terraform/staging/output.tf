output "alb_dns_name" {
  description = "Public URL of the Application Load Balancer"
  value       = "http://${aws_lb.alb.dns_name}"
}

output "rds_endpoint" {
  value = aws_db_instance.postgres.endpoint
}

output "ec2_instance_id" {
  value = aws_instance.app.id
}
