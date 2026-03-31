# Deploy the secure backend demo to Azure
# Prerequisites: Azure CLI logged in, .NET 10 SDK installed

param(
    [string]$ResourceGroup = "SecureBackendDemo",
    [string]$Location = "uksouth"
)

$ErrorActionPreference = "Stop"

Write-Host "=== Creating resource group ===" -ForegroundColor Cyan
az group create -n $ResourceGroup -l $Location --output none

Write-Host "=== Deploying infrastructure (Bicep) ===" -ForegroundColor Cyan
$deployment = az deployment group create `
    -g $ResourceGroup `
    --template-file "$PSScriptRoot/../infra/main.bicep" `
    --query "properties.outputs" -o json | ConvertFrom-Json

$frontendAppName = $deployment.frontendAppName.value
$backendAppName = $deployment.backendAppName.value
$frontendUrl = $deployment.frontendUrl.value
$backendUrl = $deployment.backendUrl.value

Write-Host "Frontend app: $frontendAppName" -ForegroundColor Green
Write-Host "Backend app:  $backendAppName" -ForegroundColor Green

# Build and publish both apps
Write-Host "=== Building applications ===" -ForegroundColor Cyan

$backendProject = "$PSScriptRoot/../src/Backend/Backend.csproj"
$frontendProject = "$PSScriptRoot/../src/Frontend/Frontend.csproj"
$backendPublish = "$PSScriptRoot/../publish/backend"
$frontendPublish = "$PSScriptRoot/../publish/frontend"

dotnet publish $backendProject -c Release -o $backendPublish --nologo -v q
dotnet publish $frontendProject -c Release -o $frontendPublish --nologo -v q

# Create zip packages for deployment
Write-Host "=== Packaging applications ===" -ForegroundColor Cyan
$backendZip = "$PSScriptRoot/../publish/backend.zip"
$frontendZip = "$PSScriptRoot/../publish/frontend.zip"

# Remove old zips if they exist
if (Test-Path $backendZip) { Remove-Item $backendZip }
if (Test-Path $frontendZip) { Remove-Item $frontendZip }

Compress-Archive -Path "$backendPublish/*" -DestinationPath $backendZip
Compress-Archive -Path "$frontendPublish/*" -DestinationPath $frontendZip

# Deploy the apps
Write-Host "=== Deploying backend ===" -ForegroundColor Cyan
az webapp deploy -g $ResourceGroup -n $backendAppName --src-path $backendZip --type zip --output none

Write-Host "=== Deploying frontend ===" -ForegroundColor Cyan
az webapp deploy -g $ResourceGroup -n $frontendAppName --src-path $frontendZip --type zip --output none

Write-Host ""
Write-Host "=== Deployment complete ===" -ForegroundColor Green
Write-Host "Frontend URL: $frontendUrl" -ForegroundColor Yellow
Write-Host "Backend URL:  $backendUrl (should be inaccessible from internet)" -ForegroundColor Yellow
Write-Host ""
Write-Host "To test: .\test.ps1 -FrontendUrl $frontendUrl -BackendUrl $backendUrl"
Write-Host "To clean up: az group delete -n $ResourceGroup --yes --no-wait"
