resource "aws_cloudwatch_dashboard" "app_dashboard" {
  dashboard_name = "octabyte-application-metrics"

  dashboard_body = jsonencode({
    widgets = [
      {
        type   = "metric"
        x      = 0
        y      = 0
        width  = 8
        height = 6
        properties = {
          metrics = [
            ["AWS/ApplicationELB", "RequestCount", { stat = "Sum", label = "Total Requests" }]
          ]
          period = 60
          region = "ap-south-1"
          title  = "Application Request Rate"
        }
      },
      {
        type   = "metric"
        x      = 8
        y      = 0
        width  = 8
        height = 6
        properties = {
          metrics = [
            ["AWS/ApplicationELB", "TargetResponseTime", { stat = "Average", label = "Avg Latency (sec)" }]
          ]
          period = 60
          region = "ap-south-1"
          title  = "Application Latency"
        }
      },
      {
        type   = "metric"
        x      = 16
        y      = 0
        width  = 8
        height = 6
        properties = {
          metrics = [
            ["AWS/ApplicationELB", "HTTPCode_Target_5XX_Count", { stat = "Sum", label = "5XX Errors" }],
            ["Octabyte/Application", "AppErrorCount", { stat = "Sum", label = "App Log Errors" }]
          ]
          period = 60
          region = "ap-south-1"
          title  = "Application Error Rate"
        }
      }
    ]
  })
}
