$ErrorActionPreference = "Stop"

function Invoke-Docker {
    & docker @args
    if ($LASTEXITCODE -ne 0) {
        throw "Docker command failed: $args"
    }
}

$Template = Join-Path $PSScriptRoot "../templates/leaf-crl.tpl"
$ConfigScript = Join-Path $PSScriptRoot "configure-crl.sh"

foreach ($File in @($Template, $ConfigScript)) {
    if (-not (Test-Path $File)) {
        throw "Required file not found: $File"
    }
}

Write-Host "[1/5] Checking CA..."
Invoke-Docker exec step-ca step ca health

Write-Host "[2/5] Installing certificate template..."
Invoke-Docker exec step-ca mkdir -p /home/step/templates/x509
Invoke-Docker cp $Template step-ca:/home/step/templates/x509/leaf-crl.tpl

Write-Host "[3/5] Configuring CRL..."
Invoke-Docker cp $ConfigScript step-ca:/tmp/configure-crl.sh
Invoke-Docker exec step-ca sh /tmp/configure-crl.sh

Write-Host "[4/5] Restarting CA..."
Invoke-Docker restart step-ca

Write-Host "[5/5] Waiting for CA and CRL..."

for ($i = 0; $i -lt 30; $i++) {
    docker exec step-ca curl --fail --silent --cacert /home/step/certs/root_ca.crt -o /dev/null https://localhost:9000/crl

    if ($LASTEXITCODE -eq 0) {
        Invoke-Docker exec step-ca step ca health
        Write-Host "SUCCESS: CRL enabled." -ForegroundColor Green
        exit 0
    }

    Start-Sleep -Seconds 2
}

throw "CA or CRL endpoint did not become ready."
