
# --------------------------------------------------
# AWS Account Information
# --------------------------------------------------

data "aws_caller_identity" "current" {}

# --------------------------------------------------
# Common Configuration
# --------------------------------------------------

locals {
  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  }

  upload_bucket_name = "${var.project_name}-${var.environment}-uploads-${data.aws_caller_identity.current.account_id}"

  processed_bucket_name = "${var.project_name}-${var.environment}-processed-${data.aws_caller_identity.current.account_id}"

  lambda_function_name = "${var.project_name}-${var.environment}-processor"
}

# --------------------------------------------------
# S3 Module
# --------------------------------------------------

module "s3" {
  source = "./modules/s3"

  upload_bucket_name    = local.upload_bucket_name
  processed_bucket_name = local.processed_bucket_name

  enable_versioning = var.enable_s3_versioning

  tags = local.common_tags
}

# --------------------------------------------------
# Lambda Module
# --------------------------------------------------

module "lambda" {
  source = "./modules/lambda"

  function_name = local.lambda_function_name

  runtime     = var.lambda_runtime
  memory_size = var.lambda_memory_size
  timeout     = var.lambda_timeout

  lambda_zip_path = "${path.root}/build/lambda.zip"
  layer_zip_path  = "${path.root}/build/pillow-layer.zip"

  upload_bucket_arn    = module.s3.upload_bucket_arn
  processed_bucket_arn = module.s3.processed_bucket_arn

  upload_bucket_name    = module.s3.upload_bucket_name
  processed_bucket_name = module.s3.processed_bucket_name

  max_image_size_mb        = var.max_image_size_mb
  max_image_dimension      = var.max_image_dimension
  jpeg_quality             = var.jpeg_quality
  low_quality_jpeg_quality = var.low_quality_jpeg_quality
  thumbnail_size           = var.thumbnail_size

  log_retention_days = var.log_retention_days

  tags = local.common_tags
}

# --------------------------------------------------
# SNS Module
# --------------------------------------------------

module "sns" {
  source = "./modules/sns"

  project_name = var.project_name
  environment  = var.environment
  alert_email  = var.alert_email

  tags = local.common_tags
}

# --------------------------------------------------
# CloudWatch Module
# --------------------------------------------------

module "cloudwatch" {
  source = "./modules/cloudwatch"

  project_name = var.project_name
  environment  = var.environment
  aws_region   = var.aws_region

  lambda_function_name  = module.lambda.lambda_function_name
  lambda_log_group_name = module.lambda.lambda_log_group_name

  critical_topic_arn    = module.sns.critical_topic_arn
  performance_topic_arn = module.sns.performance_topic_arn

  tags = local.common_tags
}

# --------------------------------------------------
# CloudTrail Module
# --------------------------------------------------

module "cloudtrail" {
  source = "./modules/cloudtrail"

  project_name = var.project_name
  environment  = var.environment
  aws_region   = var.aws_region

  enable_data_events = var.enable_cloudtrail_data_events

  upload_bucket_arn    = module.s3.upload_bucket_arn
  processed_bucket_arn = module.s3.processed_bucket_arn

  tags = local.common_tags
}

# --------------------------------------------------
# Allow S3 to Invoke Lambda
# --------------------------------------------------

resource "aws_lambda_permission" "allow_s3_invoke" {
  statement_id  = "AllowExecutionFromS3"
  action        = "lambda:InvokeFunction"
  function_name = module.lambda.lambda_function_name
  principal     = "s3.amazonaws.com"
  source_arn    = module.s3.upload_bucket_arn
}

# --------------------------------------------------
# S3 Event Notification
# --------------------------------------------------

resource "aws_s3_bucket_notification" "image_upload" {
  bucket = module.s3.upload_bucket_name

  lambda_function {
    lambda_function_arn = module.lambda.lambda_function_arn
    events              = ["s3:ObjectCreated:*"]
  }

  depends_on = [
    aws_lambda_permission.allow_s3_invoke
  ]
}
