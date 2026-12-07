$ErrorActionPreference = "Stop"

$BrokerDir = Split-Path -Parent $PSScriptRoot
$DeviceDir = Join-Path $BrokerDir "devices"

New-Item -ItemType Directory -Force -Path $DeviceDir | Out-Null

$Devices = @("esp32-001", "esp32-002")

foreach ($Device in $Devices) {
    $Cert = Join-Path $DeviceDir "$Device.crt"
    $Key = Join-Path $DeviceDir "$Device.key"

    if ((Test-Path $Cert) -or (Test-Path $Key)) {
        throw "Certificate or key already exists for $Device"
    }
}

foreach ($Device in $Devices) {
    $Cert = Join-Path $DeviceDir "$Device.crt"
    $Key = Join-Path $DeviceDir "$Device.key"

    Write-Host "Creating certificate for $Device..."

    step ca certificate $Device $Cert $Key --provisioner admin

    if ($LASTEXITCODE -ne 0) {
        throw "Certificate creation failed for $Device"
    }
}

Write-Host "SUCCESS: Both device certificates created." -ForegroundColor Green
