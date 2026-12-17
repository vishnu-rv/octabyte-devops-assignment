resource "aws_cloudwatch_log_group" "app_logs" {
  name              = "/octabyte/application/logs"
  retention_in_days = 7
}

resource "aws_cloudwatch_log_group" "system_logs" {
  name              = "/octabyte/system/syslog"
  retention_in_days = 7
}

resource "aws_cloudwatch_log_group" "access_logs" {
  name              = "/octabyte/alb/access-logs"
  retention_in_days = 7
}

# Metric Filter to track Application Errors from Logs
resource "aws_cloudwatch_log_metric_filter" "app_error_filter" {
  name           = "ApplicationErrorCount"
  pattern        = "ERROR"
  log_group_name = aws_cloudwatch_log_group.app_logs.name

  metric_transformation {
    name      = "AppErrorCount"
    namespace = "Octabyte/Application"
    value     = "1"
  }
}
