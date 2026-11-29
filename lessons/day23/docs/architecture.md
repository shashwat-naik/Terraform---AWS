
# Observe - Serverless Image Processing and Monitoring

## 1. Project Overview

This project implements an event-driven image processing pipeline using AWS services and Terraform.

Users upload images to an Amazon S3 bucket. An AWS Lambda function automatically processes the uploaded images and generates multiple optimized formats.

The application also uses CloudWatch for monitoring, SNS for notifications, and CloudTrail for optional S3 object-level auditing.

## 2. Architecture Components

| AWS Service | Responsibility |
|---|---|
| Amazon S3 | Stores original and processed images |
| AWS Lambda | Processes uploaded images |
| Lambda Layer | Provides the Pillow imaging library |
| IAM | Controls Lambda access to AWS resources |
| CloudWatch Logs | Stores Lambda execution logs |
| CloudWatch Metrics | Tracks processing errors and large images |
| CloudWatch Alarms | Detects monitoring thresholds |
| CloudWatch Dashboard | Provides a monitoring overview |
| SNS | Sends email notifications |
| CloudTrail | Optionally audits S3 object-level activity |
| Terraform | Provisions and manages infrastructure |

## 3. Image Processing Workflow

1. User uploads an image to the upload S3 bucket.
2. S3 generates an ObjectCreated event.
3. The event invokes the Lambda function.
4. Lambda downloads the original image.
5. Pillow validates and processes the image.
6. Oversized images generate a warning.
7. Images exceeding configured dimensions are resized.
8. Lambda generates five variants:
   - Compressed JPEG
   - Low-quality JPEG
   - PNG
   - Thumbnail
   - WEBP
9. Processed images are uploaded to the processed S3 bucket.
10. Lambda execution logs are delivered to CloudWatch.

## 4. Monitoring Workflow

1. Lambda writes execution logs to CloudWatch.
2. CloudWatch metric filters identify ERROR and LARGE_IMAGE messages.
3. Custom metrics track processing errors and large-image detections.
4. CloudWatch alarms evaluate the metrics.
5. SNS sends notifications when alarm thresholds are reached.
6. CloudWatch Dashboard displays operational metrics.

## 5. Security

- S3 public access is blocked.
- S3 buckets use server-side encryption.
- Application buckets support versioning.
- Lambda uses a dedicated IAM execution role.
- IAM permissions are restricted to the required S3 operations.
- CloudTrail data-event monitoring is optional.

## 6. Infrastructure Management

Terraform manages the AWS infrastructure through reusable modules.

The Terraform state is stored in an existing encrypted S3 backend bucket. Application storage buckets are managed separately from the state bucket.

## 7. Project Goals

- Implement event-driven serverless architecture.
- Automate image processing.
- Apply least-privilege IAM permissions.
- Implement centralized logging and monitoring.
- Configure automated alerting.
- Manage infrastructure using reusable Terraform modules.
