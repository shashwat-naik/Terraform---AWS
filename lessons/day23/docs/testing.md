
# Testing Guide

## 1. Overview

This document describes the testing strategy for the serverless image-processing application.

Testing is performed locally using Python unit tests and mocked AWS S3 operations before deploying the application to AWS.

## 2. Testing Objectives

- Verify valid image processing.
- Verify invalid image rejection.
- Verify large-image detection.
- Verify generation of all five image variants.
- Verify S3 upload operations.
- Validate Lambda logging behaviour.

## 3. Test Structure

```text
tests/
├── test_invalid_file.py
├── test_valid_image.py
├── test_large_image.py
└── sample_images/
```

## 4. Test Dependencies

Install the required Python dependencies:

```powershell
python -m pip install Pillow==11.3.0 boto3
```

For test discovery, make sure the Lambda source directory is available in Python's module search path.

In PowerShell:

```powershell
$env:PYTHONPATH = "$PWD\lambda"
```

## 5. Execute Unit Tests

Run all tests:

```powershell
python -m unittest discover -s tests -v
```

Run individual tests:

```powershell
python -m unittest discover -s tests -p "test_valid_image.py" -v

python -m unittest discover -s tests -p "test_invalid_file.py" -v

python -m unittest discover -s tests -p "test_large_image.py" -v
```

## 6. Expected Results

| Test | Expected Behaviour |
|---|---|
| Valid image | Generates five image variants |
| Invalid file | Raises a validation error |
| Large image | Logs LARGE_IMAGE and continues processing |

## 7. AWS Integration Testing

After deploying the infrastructure:

1. Upload a valid image to the upload bucket.
2. Verify that the S3 event invokes Lambda.
3. Check the Lambda execution logs in CloudWatch.
4. Verify that five variants appear in the processed bucket.
5. Upload an oversized image and inspect its warning.
6. Upload an invalid file and inspect the execution failure.
7. Verify CloudWatch metrics and alarms.
8. Confirm SNS email subscriptions and notifications.

## 8. Testing Limitations

Local unit tests use mocked S3 operations. They do not prove that AWS IAM permissions, S3 event notifications, Lambda deployment packages, or CloudWatch integrations work correctly.

These must be verified through AWS integration tests.
