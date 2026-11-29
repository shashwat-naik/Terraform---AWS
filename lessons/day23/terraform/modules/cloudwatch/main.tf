
# --------------------------------------------------
# Metric Filter: Lambda Processing Errors
# --------------------------------------------------

resource "aws_cloudwatch_log_metric_filter" "processing_errors" {
  name           = "${var.project_name}-${var.environment}-processing-errors"
  log_group_name = var.lambda_log_group_name

  pattern = "\"ERROR\""

  metric_transformation {
    name      = "ImageProcessingErrors"
    namespace = "${var.project_name}/${var.environment}"
    value     = "1"
  }
}

# --------------------------------------------------
# Metric Filter: Large Image Warnings
# --------------------------------------------------

resource "aws_cloudwatch_log_metric_filter" "large_images" {
  name           = "${var.project_name}-${var.environment}-large-images"
  log_group_name = var.lambda_log_group_name

  pattern = "\"LARGE_IMAGE\""

  metric_transformation {
    name      = "LargeImagesDetected"
    namespace = "${var.project_name}/${var.environment}"
    value     = "1"
  }
}

# --------------------------------------------------
# Critical Alarm: Processing Errors
# --------------------------------------------------

resource "aws_cloudwatch_metric_alarm" "processing_errors" {
  alarm_name        = "${var.project_name}-${var.environment}-processing-errors"
  alarm_description = "Triggers when one or more image processing errors are detected within one minute."

  namespace   = "${var.project_name}/${var.environment}"
  metric_name = "ImageProcessingErrors"

  statistic           = "Sum"
  period              = 60
  evaluation_periods  = 1
  threshold           = 1
  comparison_operator = "GreaterThanOrEqualToThreshold"

  treat_missing_data = "notBreaching"

  alarm_actions = [
    var.critical_topic_arn
  ]

  tags = var.tags
}

# --------------------------------------------------
# Performance Alarm: Large Images
# --------------------------------------------------

resource "aws_cloudwatch_metric_alarm" "large_images" {
  alarm_name        = "${var.project_name}-${var.environment}-large-images"
  alarm_description = "Triggers when five or more large-image detections occur within five minutes."

  namespace   = "${var.project_name}/${var.environment}"
  metric_name = "LargeImagesDetected"

  statistic           = "Sum"
  period              = 300
  evaluation_periods  = 1
  threshold           = 5
  comparison_operator = "GreaterThanOrEqualToThreshold"

  treat_missing_data = "notBreaching"

  alarm_actions = [
    var.performance_topic_arn
  ]

  tags = var.tags
}

# --------------------------------------------------
# CloudWatch Dashboard
# --------------------------------------------------

resource "aws_cloudwatch_dashboard" "image_processing" {
  dashboard_name = "${var.project_name}-${var.environment}-dashboard"

  dashboard_body = jsonencode({
    widgets = [
      {
        type   = "metric"
        x      = 0
        y      = 0
        width  = 12
        height = 6

        properties = {
          title  = "Lambda Invocations and Errors"
          region = var.aws_region
          period = 300
          stat   = "Sum"

          metrics = [
            ["AWS/Lambda", "Invocations", "FunctionName", var.lambda_function_name],
            [".", "Errors", ".", "."]
          ]
        }
      },
      {
        type   = "metric"
        x      = 12
        y      = 0
        width  = 12
        height = 6

        properties = {
          title  = "Lambda Execution Duration"
          region = var.aws_region
          period = 300
          stat   = "Average"

          metrics = [
            ["AWS/Lambda", "Duration", "FunctionName", var.lambda_function_name]
          ]
        }
      },
      {
        type   = "metric"
        x      = 0
        y      = 6
        width  = 12
        height = 6

        properties = {
          title  = "Image Processing Errors"
          region = var.aws_region
          period = 300
          stat   = "Sum"

          metrics = [
            [
              "${var.project_name}/${var.environment}",
              "ImageProcessingErrors"
            ]
          ]
        }
      },
      {
        type   = "metric"
        x      = 12
        y      = 6
        width  = 12
        height = 6

        properties = {
          title  = "Large Images Detected"
          region = var.aws_region
          period = 300
          stat   = "Sum"

          metrics = [
            [
              "${var.project_name}/${var.environment}",
              "LargeImagesDetected"
            ]
          ]
        }
      }
    ]
  })
}
