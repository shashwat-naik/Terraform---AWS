
$ErrorActionPreference = "Stop"

$ProjectRoot = Split-Path -Parent $PSScriptRoot
$LayerBuildDir = Join-Path $ProjectRoot "terraform\build\layer"
$PythonDir = Join-Path $LayerBuildDir "python"
$OutputZip = Join-Path $ProjectRoot "terraform\build\pillow-layer.zip"

# Create the required build directory
New-Item -ItemType Directory -Force -Path $PythonDir | Out-Null

# Install Pillow in the Lambda-compatible Linux environment
docker run --rm `
    --platform linux/amd64 `
    --entrypoint /bin/bash `
    -v "${ProjectRoot}:/project" `
    public.ecr.aws/lambda/python:3.12 `
    -c "pip install --no-cache-dir -r /project/lambda/layer/requirements.txt -t /project/terraform/build/layer/python"

if ($LASTEXITCODE -ne 0) {
    throw "Pillow layer dependency installation failed."
}

# Remove an older ZIP package
if (Test-Path $OutputZip) {
    Remove-Item $OutputZip -Force
}

# Package the layer with python/ at the ZIP root
Compress-Archive `
    -Path "$PythonDir\*" `
    -DestinationPath $OutputZip `
    -CompressionLevel Optimal

if (-not (Test-Path $OutputZip)) {
    throw "Pillow layer ZIP was not created."
}

Write-Host "Pillow Lambda layer created successfully:"
Write-Host $OutputZip
