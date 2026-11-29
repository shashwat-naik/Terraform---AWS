
$ErrorActionPreference = "Stop"

$ProjectRoot = Split-Path -Parent $PSScriptRoot
$TerraformDir = Join-Path $ProjectRoot "terraform"

Write-Host "========================================"
Write-Host "Image Processing Infrastructure Cleanup"
Write-Host "========================================"

Write-Host ""
Write-Host "WARNING:"
Write-Host "- This will destroy Terraform-managed resources."
Write-Host "- Application S3 buckets may contain image data."
Write-Host "- The existing Terraform state bucket is NOT managed by this project."
Write-Host ""

$Confirmation = Read-Host "Type DESTROY to continue"

if ($Confirmation -cne "DESTROY") {
    Write-Host "Destruction cancelled."
    exit 0
}

Push-Location $TerraformDir

try {
    Write-Host "`nCreating destruction plan..."

    terraform plan -destroy -out=destroy.tfplan

    if ($LASTEXITCODE -ne 0) {
        throw "Terraform destruction plan failed."
    }

    Write-Host ""
    Write-Host "Review the destruction plan above."

    $ApplyConfirmation = Read-Host "Type APPLY to execute this plan"

    if ($ApplyConfirmation -cne "APPLY") {
        Write-Host "Destruction cancelled. No resources were destroyed."
        exit 0
    }

    terraform apply destroy.tfplan

    if ($LASTEXITCODE -ne 0) {
        throw "Terraform destruction failed."
    }

    Write-Host "`nTerraform-managed resources destroyed."
}
finally {
    if (Test-Path "destroy.tfplan") {
        Remove-Item "destroy.tfplan" -Force
    }

    Pop-Location
}
