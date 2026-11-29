
# --------------------------------------------------
# SNS Topics
# --------------------------------------------------

# Critical alerts
resource "aws_sns_topic" "critical" {
  name = "${var.project_name}-${var.environment}-critical-alerts"

  tags = merge(var.tags, {
    Name      = "${var.project_name}-${var.environment}-critical-alerts"
    AlertType = "Critical"
  })
}

# Performance alerts
resource "aws_sns_topic" "performance" {
  name = "${var.project_name}-${var.environment}-performance-alerts"

  tags = merge(var.tags, {
    Name      = "${var.project_name}-${var.environment}-performance-alerts"
    AlertType = "Performance"
  })
}

# --------------------------------------------------
# Email Subscriptions
# --------------------------------------------------

resource "aws_sns_topic_subscription" "critical_email" {
  count = var.alert_email == "" ? 0 : 1

  topic_arn = aws_sns_topic.critical.arn
  protocol  = "email"
  endpoint  = var.alert_email
}

resource "aws_sns_topic_subscription" "performance_email" {
  count = var.alert_email == "" ? 0 : 1

  topic_arn = aws_sns_topic.performance.arn
  protocol  = "email"
  endpoint  = var.alert_email
}

# --------------------------------------------------
# AWS Account and Region Information
# --------------------------------------------------

data "aws_caller_identity" "current" {}

data "aws_region" "current" {}

# --------------------------------------------------
# Critical Topic Policy
# --------------------------------------------------

resource "aws_sns_topic_policy" "critical" {
  arn = aws_sns_topic.critical.arn

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid    = "AllowAccountOwnerManagement"
        Effect = "Allow"

        Principal = {
          AWS = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"
        }

        Action   = "SNS:*"
        Resource = aws_sns_topic.critical.arn
      },
      {
        Sid    = "AllowCloudWatchAlarmsToPublish"
        Effect = "Allow"

        Principal = {
          Service = "cloudwatch.amazonaws.com"
        }

        Action   = "sns:Publish"
        Resource = aws_sns_topic.critical.arn

        Condition = {
          StringEquals = {
            "aws:SourceAccount" = data.aws_caller_identity.current.account_id
          }

          ArnLike = {
            "aws:SourceArn" = "arn:aws:cloudwatch:${data.aws_region.current.name}:${data.aws_caller_identity.current.account_id}:alarm:${var.project_name}-${var.environment}-*"
          }
        }
      }
    ]
  })
}

# --------------------------------------------------
# Performance Topic Policy
# --------------------------------------------------

resource "aws_sns_topic_policy" "performance" {
  arn = aws_sns_topic.performance.arn

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid    = "AllowAccountOwnerManagement"
        Effect = "Allow"

        Principal = {
          AWS = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"
        }

        Action   = "SNS:*"
        Resource = aws_sns_topic.performance.arn
      },
      {
        Sid    = "AllowCloudWatchAlarmsToPublish"
        Effect = "Allow"

        Principal = {
          Service = "cloudwatch.amazonaws.com"
        }

        Action   = "sns:Publish"
        Resource = aws_sns_topic.performance.arn

        Condition = {
          StringEquals = {
            "aws:SourceAccount" = data.aws_caller_identity.current.account_id
          }

          ArnLike = {
            "aws:SourceArn" = "arn:aws:cloudwatch:${data.aws_region.current.name}:${data.aws_caller_identity.current.account_id}:alarm:${var.project_name}-${var.environment}-*"
          }
        }
      }
    ]
  })
}
