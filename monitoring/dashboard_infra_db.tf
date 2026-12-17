resource "aws_cloudwatch_dashboard" "infra_db_dashboard" {
  dashboard_name = "octabyte-infra-and-db-metrics"

  dashboard_body = jsonencode({
    widgets = [
      {
        type   = "metric"
        x      = 0
        y      = 0
        width  = 12
        height = 6
        properties = {
          metrics = [
            ["AWS/EC2", "CPUUtilization", { stat = "Average", label = "EC2 CPU %" }],
            ["AWS/EC2", "NetworkIn", { stat = "Sum", label = "EC2 Network In" }]
          ]
          period = 300
          region = "ap-south-1"
          title  = "EC2 Infrastructure Metrics (CPU & Network)"
        }
      },
      {
        type   = "metric"
        x      = 12
        y      = 0
        width  = 12
        height = 6
        properties = {
          metrics = [
            ["AWS/RDS", "CPUUtilization", "DBInstanceIdentifier", "octabyte-devops-db", { label = "RDS CPU %" }],
            ["AWS/RDS", "FreeableMemory", "DBInstanceIdentifier", "octabyte-devops-db", { label = "RDS Free Memory" }],
            ["AWS/RDS", "DatabaseConnections", "DBInstanceIdentifier", "octabyte-devops-db", { label = "Active Connections" }]
          ]
          period = 300
          region = "ap-south-1"
          title  = "PostgreSQL RDS Metrics (CPU, Memory, Connections)"
        }
      }
    ]
  })
}
