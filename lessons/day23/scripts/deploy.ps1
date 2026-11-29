
$ErrorActionPreference = "Stop"

$ProjectRoot = Split-Path -Parent $PSScriptRoot
$TerraformDir = Join-Path $ProjectRoot "terraform"

Write-Host "========================================"
Write-Host "Preparing Image Processing Deployment"
Write-Host "========================================"

# Step 1: Build Pillow layer
Write-Host "`n[1/4] Building Pillow Lambda layer..."
& (Join-Path $PSScriptRoot "build_layer.ps1")

# Step 2: Package Lambda application
Write-Host "`n[2/4] Packaging Lambda function..."
& (Join-Path $PSScriptRoot "package_lambda.ps1")

# Step 3: Initialize Terraform
Push-Location $TerraformDir

try {
    Write-Host "`n[3/4] Initializing Terraform..."
    terraform init

    if ($LASTEXITCODE -ne 0) {
        throw "Terraform initialization failed."
    }

    # Step 4: Validate Terraform configuration
    Write-Host "`n[4/4] Validating Terraform configuration..."
    terraform fmt -recursive

    if ($LASTEXITCODE -ne 0) {
        throw "Terraform formatting failed."
    }

    terraform validate

    if ($LASTEXITCODE -ne 0) {
        throw "Terraform validation failed."
    }

    Write-Host "`nPreparation completed successfully."
    Write-Host "Review the Terraform plan before applying."
}
finally {
    Pop-Location
}
