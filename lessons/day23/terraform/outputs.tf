
output "upload_bucket_name" {
  description = "Name of the S3 bucket used for original image uploads"
  value       = module.s3.upload_bucket_name
}

output "processed_bucket_name" {
  description = "Name of the S3 bucket used for processed images"
  value       = module.s3.processed_bucket_name
}

output "lambda_function_name" {
  description = "Name of the image processing Lambda function"
  value       = module.lambda.lambda_function_name
}

output "lambda_function_arn" {
  description = "ARN of the image processing Lambda function"
  value       = module.lambda.lambda_function_arn
}

output "lambda_execution_role_arn" {
  description = "ARN of the Lambda execution role"
  value       = module.lambda.lambda_execution_role_arn
}

output "critical_alert_topic_arn" {
  description = "SNS topic ARN for critical alerts"
  value       = module.sns.critical_topic_arn
}

output "performance_alert_topic_arn" {
  description = "SNS topic ARN for performance alerts"
  value       = module.sns.performance_topic_arn
}

output "logs_alert_topic_arn" {
  description = "SNS topic ARN for log alerts"
  value       = module.sns.logs_topic_arn
}

output "cloudwatch_dashboard_name" {
  description = "Name of the CloudWatch monitoring dashboard"
  value       = module.cloudwatch.dashboard_name
}

output "processing_errors_alarm_arn" {
  description = "ARN of the processing errors alarm"
  value       = module.cloudwatch.processing_errors_alarm_arn
}

output "large_images_alarm_arn" {
  description = "ARN of the large images alarm"
  value       = module.cloudwatch.large_images_alarm_arn
}

output "cloudtrail_name" {
  description = "CloudTrail trail name, null when CloudTrail is disabled"
  value       = module.cloudtrail.trail_name
}

output "cloudtrail_log_bucket_name" {
  description = "CloudTrail log bucket name, null when CloudTrail is disabled"
  value       = module.cloudtrail.cloudtrail_log_bucket_name
}
