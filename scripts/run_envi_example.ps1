param(
    [string]$TaskEngine =
        "D:\ENVI63\ENVI63\IDL93\bin\bin.x86_64\envitaskengine.bat"
)

$ErrorActionPreference = "Stop"
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[Console]::OutputEncoding = $utf8NoBom
$OutputEncoding = $utf8NoBom
$package = Split-Path -Parent $PSScriptRoot
$data = Join-Path $package "samples\data"
$customCode = Join-Path $package "custom_code"
$stamp = Get-Date -Format "yyyyMMdd_HHmmss"
$output = Join-Path $package "example_output_$stamp"
New-Item -ItemType Directory -Path $output | Out-Null
$env:ENVI_CUSTOM_CODE = $customCode

$payload = @{
    taskName = "CloudRepairQA"
    inputParameters = @{
        TARGET_RASTER = @{
            Factory = "URLRaster"
            URL = (Join-Path $data "target.tif")
        }
        CLOUD_MASK_RASTER = @{
            Factory = "URLRaster"
            URL = (Join-Path $data "cloud_mask.tif")
        }
        CANDIDATE_1 = @{
            Factory = "URLRaster"
            URL = (Join-Path $data "candidate_one.tif")
        }
        CANDIDATE_2 = @{
            Factory = "URLRaster"
            URL = (Join-Path $data "candidate_two.tif")
        }
        UNCERTAINTY_1 = @{
            Factory = "URLRaster"
            URL = (Join-Path $data "uncertainty_one.tif")
        }
        UNCERTAINTY_2 = @{
            Factory = "URLRaster"
            URL = (Join-Path $data "uncertainty_two.tif")
        }
        REFERENCE_1 = @{
            Factory = "URLRaster"
            URL = (Join-Path $data "reference_one.tif")
        }
        REFERENCE_2 = @{
            Factory = "URLRaster"
            URL = (Join-Path $data "reference_two.tif")
        }
        UNCERTAINTY_SCALE = 1.0
        THIN_MAX_RISK = 0.55
        THIN_AGREEMENT_MAX_RISK = 0.35
        THICK_MAX_RISK = 0.35
        AGREEMENT_MAX_RISK = 0.18
        REFERENCE_MAX_RISK = 0.20
        REVIEW_MAX_RISK = 0.85
        MIN_SUPPORT = 2
        REPORT_PATH = (Join-Path $output "cloud_repair_qa_report.csv")
        OUTPUT_ACTION_URI = (Join-Path $output "action.dat")
        OUTPUT_SELECTED_URI = (Join-Path $output "selected.dat")
        OUTPUT_RISK_URI = (Join-Path $output "risk.dat")
    }
}

$json = $payload | ConvertTo-Json -Depth 8 -Compress
$json | & $TaskEngine --compile | Out-Null
if ($LASTEXITCODE -ne 0) {
    throw "ENVI Task Engine failed with exit code $LASTEXITCODE"
}

Write-Host "Cloud Repair QA output written to $output"
Get-Content -LiteralPath (Join-Path $output "cloud_repair_qa_report.csv")

