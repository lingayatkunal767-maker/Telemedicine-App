# Run this script in PowerShell to build and run the app on your connected phone
# Double-click or right-click → "Run with PowerShell"

$flutter = "D:\flutter_sdk\bin\flutter.bat"
$project = "d:\Telemedicine App\flutter_application_1"

Set-Location $project

Write-Host "`n=== Step 1: flutter pub get ===" -ForegroundColor Cyan
& $flutter pub get
if ($LASTEXITCODE -ne 0) {
    Write-Host "ERROR: pub get failed. See above." -ForegroundColor Red
    Read-Host "Press Enter to exit"
    exit 1
}

Write-Host "`n=== Step 2: Connected devices ===" -ForegroundColor Cyan
& $flutter devices

Write-Host "`n=== Step 3: Running on connected phone ===" -ForegroundColor Cyan
& $flutter run

Read-Host "`nPress Enter to exit"
