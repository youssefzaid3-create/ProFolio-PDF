# Builds ProFolio.msix (Start tile + Apps list + clean uninstall) from dist\ProFolio
#   .\make_msix.ps1            -> signed with a local test certificate (for your own PCs)
#   .\make_msix.ps1 -Store     -> unsigned package for Microsoft Store upload (edit the 3 identity lines below first)
param([switch]$Store)
$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot

# --- identity (for the Store, copy these from Partner Center > Product identity) ---
$Name          = "ProFolio.App"
$Publisher     = "CN=ProFolio"
$PublisherName = "ProFolio"
$Version       = "2.0.0.0"
# -----------------------------------------------------------------------------------

if (-not (Test-Path "dist\ProFolio\ProFolio.exe")) { throw "dist\ProFolio not found - run build.bat first." }

function Find-Sdk {
    $root = Join-Path ${env:ProgramFiles(x86)} "Windows Kits\10\bin"
    if (-not (Test-Path $root)) { return $null }
    foreach ($d in (Get-ChildItem $root -Directory | Where-Object { $_.Name -match '^10\.' } | Sort-Object Name -Descending)) {
        $m = Join-Path $d.FullName "x64\makeappx.exe"
        if (Test-Path $m) { return @{ makeappx = $m; signtool = (Join-Path $d.FullName "x64\signtool.exe") } }
    }
    return $null
}
$sdk = Find-Sdk
if (-not $sdk) {
    Write-Host "Windows SDK not found - installing with winget..."
    winget install --id Microsoft.WindowsSDK.10.0.22621 -e --silent --accept-package-agreements --accept-source-agreements
    $sdk = Find-Sdk
}
if (-not $sdk) { throw "Install the Windows 10/11 SDK (https://developer.microsoft.com/windows/downloads/windows-sdk/) and run again." }

$L = "msix_layout"
if (Test-Path $L) { Remove-Item $L -Recurse -Force }
New-Item -ItemType Directory $L | Out-Null
Copy-Item "dist\ProFolio\*" $L -Recurse
Copy-Item "msix_assets" (Join-Path $L "Assets") -Recurse
$xml = (Get-Content "AppxManifest.template.xml" -Raw -Encoding UTF8).Replace("@NAME@", $Name).Replace("@PUBLISHER@", $Publisher).Replace("@PUBLISHERNAME@", $PublisherName).Replace("@VERSION@", $Version)
[System.IO.File]::WriteAllText((Join-Path (Resolve-Path $L) "AppxManifest.xml"), $xml, (New-Object System.Text.UTF8Encoding($false)))

if (Test-Path "ProFolio.msix") { Remove-Item "ProFolio.msix" -Force }
& $sdk.makeappx pack /d $L /p ProFolio.msix /o
if ($LASTEXITCODE -ne 0) { throw "makeappx failed" }

if ($Store) {
    Write-Host "`nDONE: ProFolio.msix (unsigned - upload it to Partner Center; Microsoft signs it for you)."
    exit 0
}

$pfx = "ProFolio-dev.pfx"; $pw = "profolio"
if (-not (Test-Path $pfx)) {
    $cert = New-SelfSignedCertificate -Type Custom -Subject $Publisher -KeyUsage DigitalSignature -FriendlyName "ProFolio (local)" `
        -CertStoreLocation "Cert:\CurrentUser\My" -TextExtension @("2.5.29.37={text}1.3.6.1.5.5.7.3.3", "2.5.29.19={text}") -NotAfter (Get-Date).AddYears(5)
    Export-PfxCertificate -Cert $cert -FilePath $pfx -Password (ConvertTo-SecureString $pw -AsPlainText -Force) | Out-Null
    Export-Certificate -Cert $cert -FilePath "ProFolio-dev.cer" | Out-Null
}
& $sdk.signtool sign /fd SHA256 /f $pfx /p $pw ProFolio.msix
if ($LASTEXITCODE -ne 0) { throw "signtool failed" }
Write-Host "`nDONE: ProFolio.msix. Now run install_msix.bat as Administrator (once)."
