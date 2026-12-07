$ErrorActionPreference = "Stop"

$BrokerDir = Split-Path -Parent $PSScriptRoot
$CertDir = Join-Path $BrokerDir "certs"

function Invoke-Checked {
    param(
        [string]$Command,
        [string[]]$Arguments
    )

    & $Command @Arguments

    if ($LASTEXITCODE -ne 0) {
        throw "$Command failed with exit code $LASTEXITCODE"
    }
}

Write-Host "[1/4] Checking CA..."
Invoke-Checked "step" @("ca", "health")

Write-Host "[2/4] Preparing certificate directory..."
New-Item -ItemType Directory -Force -Path $CertDir | Out-Null

$Root = Join-Path $CertDir "root_ca.crt"
$Cert = Join-Path $CertDir "mosquitto.crt"
$Key = Join-Path $CertDir "mosquitto.key"

if ((Test-Path $Cert) -or (Test-Path $Key)) {
    throw "Broker certificate or key already exists. Review existing files before continuing."
}

Write-Host "[3/4] Copying Root CA certificate..."
Invoke-Checked "docker" @(
    "cp",
    "step-ca:/home/step/certs/root_ca.crt",
    $Root
)

Write-Host "[4/4] Creating MQTT broker certificate..."
Invoke-Checked "step" @(
    "ca", "certificate",
    "mosquitto",
    $Cert,
    $Key,
    "--san", "mosquitto",
    "--san", "localhost",
    "--san", "127.0.0.1",
    "--provisioner", "admin"
)

Write-Host "SUCCESS: MQTT certificates created." -ForegroundColor Green
