param(
    [ValidateSet("BeforeRevocation", "AfterRevocation")]
    [string]$Mode = "BeforeRevocation"
)

$ErrorActionPreference = "Stop"

$BrokerDir = Split-Path -Parent $PSScriptRoot
$CertDir = Join-Path $BrokerDir "certs"
$DeviceDir = Join-Path $BrokerDir "devices"

$Devices = @("esp32-001", "esp32-002")
$Failures = 0

foreach ($Device in $Devices) {

    Write-Host ""
    Write-Host "Testing $Device..."

    $Arguments = @(
        "run", "--rm",
        "--network", "broker_default",
        "-v", "${DeviceDir}:/devices:ro",
        "-v", "$(Join-Path $CertDir 'root_ca.crt'):/root_ca.crt:ro",
        "--entrypoint", "mosquitto_pub",
        "eclipse-mosquitto:2.0.23",
        "-h", "mosquitto",
        "-p", "8883",
        "--cafile", "/root_ca.crt",
        "--cert", "/devices/$Device.crt",
        "--key", "/devices/$Device.key",
        "-t", "iot/$Device/temperature",
        "-m", "22.5",
        "-V", "mqttv5",
        "-q", "1",
        "-d"
    )

    $ErrorActionPreference = "Continue"
    $Output = & docker @Arguments 2>&1
    $ExitCode = $LASTEXITCODE
    $ErrorActionPreference = "Stop"
    $Output | ForEach-Object { Write-Host $_ }

    $Text = $Output -join "`n"

    $ExpectRejected = (
        $Mode -eq "AfterRevocation" -and
        $Device -eq "esp32-002"
    )

    if ($ExpectRejected) {
        if ($ExitCode -ne 0 -and
            $Text -match "certificate revoked") {
            Write-Host "PASS: $Device rejected (revoked)." -ForegroundColor Green
        }
        else {
            Write-Host "FAIL: Expected certificate revocation error." -ForegroundColor Red
            $Failures++
        }
    }
    else {
        if ($ExitCode -eq 0 -and
            $Text -match "CONNACK \(0\)" -and
            $Text -match "PUBACK.*RC:(0|16)\)") {
            Write-Host "PASS: $Device accepted." -ForegroundColor Green
        }
        else {
            Write-Host "FAIL: $Device connection or publish failed." -ForegroundColor Red
            $Failures++
        }
    }
}

Write-Host ""

if ($Failures -gt 0) {
    Write-Host "TEST FAILED" -ForegroundColor Red
    exit 1
}

Write-Host "ALL MQTT TESTS PASSED" -ForegroundColor Green
exit 0
