# PowerShell script to test local file preparation and upload to ADLS Gen2 raw/ingest container

param (
    [string]$StorageAccountName = "caljainstorage1",
    [string]$ContainerName = "raw",
    [string]$FolderPath = "ingest",
    [string]$LocalDataPath = ".\data\sample_sales_data.csv"
)

Write-Host "====================================================" -ForegroundColor Cyan
Write-Host " Pipeline PL_Onprem_adls_ingest Demonstration Helper" -ForegroundColor Cyan
Write-Host "====================================================" -ForegroundColor Cyan

if (Test-Path $LocalDataPath) {
    Write-Host "[✓] Source data file found: $LocalDataPath" -ForegroundColor Green
    $data = Get-Content $LocalDataPath | Select-Object -First 5
    Write-Host "`nPreview of Source CSV Data (First 5 lines):" -ForegroundColor Yellow
    $data | ForEach-Object { Write-Host "  $_" }
} else {
    Write-Host "[X] Source data file not found at $LocalDataPath" -ForegroundColor Red
    exit 1
}

Write-Host "`nTarget ADLS Gen2 Details:" -ForegroundColor Yellow
Write-Host "  Storage Account : $StorageAccountName"
Write-Host "  Container       : $ContainerName"
Write-Host "  Folder Path     : $FolderPath"
Write-Host "  Pipeline Name   : PL_Onprem_adls_ingest"

Write-Host "`n[i] To execute via Azure Data Factory Studio:" -ForegroundColor Cyan
Write-Host "  1. Place '$LocalDataPath' in your on-premise folder connected to LS_Onprem_File."
Write-Host "  2. Open ADF Studio -> Pipeline 'PL_Onprem_adls_ingest'."
Write-Host "  3. Click 'Debug' or 'Trigger Now'."
Write-Host "  4. Verify destination in Storage Account '$StorageAccountName' under container '$ContainerName/$FolderPath/'."
