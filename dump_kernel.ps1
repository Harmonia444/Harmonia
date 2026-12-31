<#
.SYNOPSIS
    Extract and decrypt the iOS kernelcache from an IPSW on Windows.

.DESCRIPTION
    Requires ipsw.exe (blacktop/ipsw Windows build) on PATH.
    The IPSW must match the device + firmware version exactly.

.EXAMPLE
    .\dump_kernel.ps1 -IPSW "C:\Users\Bentley\Downloads\iPhone17,3_27.2.1_Restore.ipsw"
#>
param(
    [Parameter(Mandatory = $true)]
    [string]$IPSW,

    [string]$OutDir = (Join-Path $PSScriptRoot "kernel_dump")
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path -LiteralPath $IPSW)) {
    throw "IPSW not found: $IPSW"
}
if (-not (Get-Command ipsw -ErrorAction SilentlyContinue)) {
    throw "ipsw.exe not found on PATH. Download from https://github.com/blacktop/ipsw/releases"
}

New-Item -ItemType Directory -Force -Path $OutDir | Out-Null
$ipswPath = (Resolve-Path -LiteralPath $IPSW).Path

Push-Location -LiteralPath $OutDir
try {
    Write-Host "[1/4] Extracting kernelcache..."
    ipsw extract --kernel $ipswPath

    $kc = Get-ChildItem -Filter "kernelcache*" | Select-Object -First 1
    if (-not $kc) { throw "No kernelcache produced. Check the IPSW matches this ipsw.exe build." }
    Write-Host "      -> $($kc.Name)"

    Write-Host "[2/4] Decrypting kernelcache..."
    ipsw kernel dec $kc.FullName

    Write-Host "[3/4] Saving kernel info + symbols..."
    ipsw kernel info $kc.FullName | Out-File -Encoding utf8 "kernel_info.txt"
    ipsw kernel symbols $kc.FullName | Out-File -Encoding utf8 "kernel_symbols.txt"

    Write-Host "[4/4] Output:"
    Get-ChildItem | Select-Object Name, Length | Format-Table -AutoSize
}
finally {
    Pop-Location
}

Write-Host "Done. Files in $OutDir"
