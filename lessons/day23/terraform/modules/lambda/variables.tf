
# ----------------------------------------
# Lambda Function Configuration
# ----------------------------------------

variable "function_name" {
  description = "Name of the image processing Lambda function"
  type        = string
}

variable "runtime" {
  description = "Runtime environment for Lambda"
  type        = string
  default     = "python3.12"
}

variable "handler" {
  description = "Python function entry point"
  type        = string
  default     = "lambda_function.lambda_handler"
}

variable "memory_size" {
  description = "Lambda memory allocation in MB"
  type        = number

  validation {
    condition     = var.memory_size >= 128 && var.memory_size <= 10240
    error_message = "Lambda memory must be between 128 and 10240 MB."
  }
}

variable "timeout" {
  description = "Maximum Lambda execution time in seconds"
  type        = number

  validation {
    condition     = var.timeout >= 1 && var.timeout <= 900
    error_message = "Lambda timeout must be between 1 and 900 seconds."
  }
}

# ----------------------------------------
# Deployment Package Configuration
# ----------------------------------------

variable "lambda_zip_path" {
  description = "Path to the packaged Lambda deployment ZIP"
  type        = string
}

variable "layer_zip_path" {
  description = "Path to the Pillow Lambda layer ZIP"
  type        = string
}

# ----------------------------------------
# S3 Permissions Configuration
# ----------------------------------------

variable "upload_bucket_arn" {
  description = "ARN of the original image upload bucket"
  type        = string
}

variable "processed_bucket_arn" {
  description = "ARN of the processed image bucket"
  type        = string
}

variable "upload_bucket_name" {
  description = "Name of the original image upload bucket"
  type        = string
}

variable "processed_bucket_name" {
  description = "Name of the processed image bucket"
  type        = string
}

# ----------------------------------------
# Image Processing Configuration
# ----------------------------------------

variable "max_image_size_mb" {
  description = "Image size threshold in MB for warning logs"
  type        = number

  validation {
    condition     = var.max_image_size_mb > 0
    error_message = "Image size threshold must be greater than zero."
  }
}

variable "max_image_dimension" {
  description = "Maximum width or height allowed during image processing"
  type        = number

  validation {
    condition     = var.max_image_dimension >= 1
    error_message = "Maximum image dimension must be at least 1 pixel."
  }
}

variable "jpeg_quality" {
  description = "Quality setting for compressed JPEG images"
  type        = number

  validation {
    condition     = var.jpeg_quality >= 1 && var.jpeg_quality <= 95
    error_message = "JPEG quality must be between 1 and 95."
  }
}

variable "low_quality_jpeg_quality" {
  description = "Quality setting for low-quality JPEG images"
  type        = number

  validation {
    condition     = var.low_quality_jpeg_quality >= 1 && var.low_quality_jpeg_quality <= 95
    error_message = "Low-quality JPEG quality must be between 1 and 95."
  }
}

variable "thumbnail_size" {
  description = "Maximum thumbnail width and height in pixels"
  type        = number

  validation {
    condition     = var.thumbnail_size >= 1
    error_message = "Thumbnail size must be at least 1 pixel."
  }
}

# ----------------------------------------
# Logging Configuration
# ----------------------------------------

variable "log_retention_days" {
  description = "CloudWatch log retention period in days"
  type        = number
  default     = 7

  validation {
    condition = contains(
      [1, 3, 5, 7, 14, 30, 60, 90, 120, 150, 180, 365, 400, 545, 731, 1096, 1827, 2192, 2557, 2922, 3288, 3653],
      var.log_retention_days
    )
    error_message = "Specify a valid CloudWatch Logs retention period."
  }
}

# ----------------------------------------
# Resource Tags
# ----------------------------------------

variable "tags" {
  description = "Common tags applied to Lambda resources"
  type        = map(string)
  default     = {}
}
