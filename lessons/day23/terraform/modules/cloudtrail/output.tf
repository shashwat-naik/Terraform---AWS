
output "trail_name" {
  description = "Name of the CloudTrail trail, if enabled"
  value       = try(aws_cloudtrail.image_processing[0].name, null)
}

output "trail_arn" {
  description = "ARN of the CloudTrail trail, if enabled"
  value       = try(aws_cloudtrail.image_processing[0].arn, null)
}

output "cloudtrail_log_bucket_name" {
  description = "Name of the dedicated CloudTrail log bucket, if enabled"
  value       = try(aws_s3_bucket.cloudtrail_logs[0].id, null)
}
