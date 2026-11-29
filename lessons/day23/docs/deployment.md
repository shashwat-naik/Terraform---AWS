
# Deployment Guide

## 1. Prerequisites

Install and configure the following tools:

- AWS CLI
- Terraform
- Docker Desktop
- Python 3.12
- Visual Studio Code

Verify installations:

```powershell
aws --version
terraform version
docker --version
python --version
```

Verify AWS credentials:

```powershell
aws sts get-caller-identity
```

## 2. AWS Configuration

Configure the AWS CLI with credentials that have the required permissions.

The project uses:

- AWS Region: ap-southeast-2
- Terraform backend: Existing S3 state bucket
- Backend state key: Observe-Img-processing/terraform.tfstate
- State locking: S3 lockfile

The existing state bucket is not managed or modified by this project.

## 3. Configure Terraform Variables

Open:

```text
terraform/terraform.tfvars
```

Review the following settings:

- AWS region
- Project name
- Environment
- Lambda memory and timeout
- Image size and dimension thresholds
- Image quality settings
- SNS notification email
- CloudTrail data-event monitoring

Keep sensitive or environment-specific values out of Git.

## 4. Build Lambda Packages

From the project root, execute:

```powershell
.\scripts\build_layer.ps1
```

Then package the Lambda function:

```powershell
.\scripts\package_lambda.ps1
```

Expected artifacts:

```text
terraform/build/
    lambda.zip
    pillow-layer.zip
```

## 5. Initialize Terraform

Navigate to the Terraform directory:

```powershell
cd terraform
```

Initialize the working directory:

```powershell
terraform init
```

## 6. Validate Configuration

```powershell
terraform fmt -recursive
terraform validate
```

## 7. Review Deployment Plan

```powershell
terraform plan -out=tfplan
```

Review the proposed infrastructure changes carefully before deployment.

## 8. Deploy Infrastructure

Only after reviewing the plan:

```powershell
terraform apply tfplan
```

## 9. Verify Deployment

Retrieve Terraform outputs:

```powershell
terraform output
```

Verify AWS resources through the AWS Console or AWS CLI.

## 10. SNS Email Confirmation

Check the configured email inbox.

Confirm each SNS subscription using the confirmation links sent by AWS.

Until confirmed, email notifications will not be delivered to that subscription.

## 11. Cleanup

After testing, review the destruction plan:

```powershell
terraform plan -destroy
```

Destroy resources only after reviewing the impact and ensuring any required images have been backed up.

```powershell
terraform destroy
```
