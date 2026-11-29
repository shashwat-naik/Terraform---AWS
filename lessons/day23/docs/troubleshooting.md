
# Troubleshooting Guide

## 1. Terraform Issues

### Terraform initialization fails

Possible causes:
- Invalid AWS credentials.
- Incorrect backend bucket name.
- Incorrect AWS region.
- Missing S3 backend permissions.
- Missing permission to create or access the S3 lockfile.

Useful commands:

```powershell
aws sts get-caller-identity
aws s3api head-bucket --bucket terraform-state-710507380426
terraform init -reconfigure
```

### Terraform validation fails

Run:

```powershell
terraform fmt -recursive
terraform validate
```

Check:
- Incorrect variable references.
- Missing module inputs.
- Invalid resource arguments.
- Missing module outputs.
- Incorrect file paths.

## 2. Lambda Issues

### Lambda cannot find Pillow

Possible causes:
- Incorrect layer directory structure.
- Incompatible Python runtime.
- Incorrect Lambda architecture.
- Missing Pillow dependency.

Verify that the layer ZIP contains:

```text
python/
    PIL/
    Pillow-*.dist-info/
```

### Lambda execution timeout

Possible causes:
- Large image processing.
- High-resolution image resizing.
- Slow S3 operations.
- Insufficient Lambda memory.

Review:
- Lambda memory allocation.
- Lambda timeout.
- Image dimensions.
- CloudWatch execution logs.

### Lambda returns AccessDenied

Check the Lambda execution role.

Required S3 permissions include:

- s3:GetObject
- s3:GetObjectVersion
- s3:PutObject

Verify that the resource ARNs match the intended buckets.

## 3. S3 Issues

### S3 upload does not trigger Lambda

Check:
- S3 event notification configuration.
- Lambda invocation permission.
- Correct upload bucket.
- ObjectCreated event configuration.

Useful command:

```powershell
aws s3api get-bucket-notification-configuration --bucket YOUR_UPLOAD_BUCKET
```

### Processed images are not appearing

Check:
- Lambda execution logs.
- S3 PutObject permissions.
- Processed bucket name.
- Lambda execution errors.

## 4. CloudWatch Issues

### Custom metrics are missing

Check:
- Lambda logs contain the exact ERROR or LARGE_IMAGE text.
- Metric filter patterns are correct.
- Metric filter is attached to the correct log group.
- Correct AWS region and metric namespace are selected.

### CloudWatch alarm does not trigger

Check:
- Metric data exists.
- Alarm threshold and evaluation period.
- Metric namespace and metric name.
- Alarm state and missing-data configuration.

## 5. SNS Issues

### Email notifications are not received

Check:
- SNS email subscription confirmation.
- Correct email address.
- SNS topic ARN configured in the alarm.
- CloudWatch alarm actions.

Pending subscriptions will not deliver notifications.

## 6. CloudTrail Issues

### CloudTrail cannot write logs

Check:
- CloudTrail S3 bucket policy.
- CloudTrail service principal permissions.
- S3 bucket name.
- Trail logging status.

Remember that S3 data-event monitoring is optional and disabled by default.

## 7. Cleanup Issues

### Terraform cannot delete an S3 bucket

S3 buckets containing objects or object versions cannot normally be deleted.

Check the bucket contents and versions before cleanup.

Do not manually delete the Terraform state bucket or its state object.

Always inspect the Terraform destruction plan before proceeding.
