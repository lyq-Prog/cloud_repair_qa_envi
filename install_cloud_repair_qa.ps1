param(
    [string]$IldHome = "$env:USERPROFILE\.idl\envi"
)

$ErrorActionPreference = "Stop"
$source = $PSScriptRoot
$customSource = Join-Path $source "custom_code"
$extensionSource = Join-Path $source "extensions"
$customFiles = @("CloudRepairQATask.task", "cloud_repair_qa_task.pro")
$extensionFiles = @("cloud_repair_qa.pro")

$customDirectories = Get-ChildItem -LiteralPath $IldHome -Directory |
    Where-Object { $_.Name -like "custom_code*" }
$extensionDirectories = Get-ChildItem -LiteralPath $IldHome -Directory |
    Where-Object { $_.Name -like "extensions*" }

foreach ($directory in $customDirectories) {
    foreach ($file in $customFiles) {
        $path = Join-Path $customSource $file
        if (Test-Path -LiteralPath $path) {
            Copy-Item -LiteralPath $path -Destination $directory.FullName -Force
        }
    }
    if ($directory.Name -like "custom_code6*") {
        foreach ($file in @("cloud_repair_qa_task_idl93.sav")) {
            $path = Join-Path $customSource $file
            if (Test-Path -LiteralPath $path) {
                Copy-Item -LiteralPath $path -Destination $directory.FullName -Force
            }
        }
    }
}

foreach ($directory in $extensionDirectories) {
    foreach ($file in $extensionFiles) {
        $path = Join-Path $extensionSource $file
        if (Test-Path -LiteralPath $path) {
            Copy-Item -LiteralPath $path -Destination $directory.FullName -Force
        }
    }
    if ($directory.Name -like "extensions6*") {
        foreach ($file in @("cloud_repair_qa_idl93.sav")) {
            $path = Join-Path $extensionSource $file
            if (Test-Path -LiteralPath $path) {
                Copy-Item -LiteralPath $path -Destination $directory.FullName -Force
            }
        }
    }
}

Write-Host "Cloud Repair QA files installed under $IldHome"
Write-Host "Restart ENVI, then open Toolbox -> Cloud Repair QA."

