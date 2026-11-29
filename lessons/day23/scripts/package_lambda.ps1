
$ErrorActionPreference = "Stop"

$ProjectRoot = Split-Path -Parent $PSScriptRoot
$LambdaSourceFile = Join-Path $ProjectRoot "lambda\lambda_function.py"
$BuildDir = Join-Path $ProjectRoot "terraform\build"
$OutputZip = Join-Path $BuildDir "lambda.zip"

if (-not (Test-Path $LambdaSourceFile)) {
    throw "Lambda source file not found: $LambdaSourceFile"
}

New-Item -ItemType Directory -Force -Path $BuildDir | Out-Null

if (Test-Path $OutputZip) {
    Remove-Item $OutputZip -Force
}

Compress-Archive `
    -Path $LambdaSourceFile `
    -DestinationPath $OutputZip `
    -CompressionLevel Optimal

if (-not (Test-Path $OutputZip)) {
    throw "Lambda deployment ZIP was not created."
}

Write-Host "Lambda deployment package created successfully:"
Write-Host $OutputZip