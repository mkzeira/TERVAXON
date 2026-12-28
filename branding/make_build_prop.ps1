# make_build_prop.ps1 - Nivel B (identidade embutida) TERVAXON
# Uso: .\make_build_prop.ps1 -InputProp .\build.prop -OutputProp .\build.prop.tervaxon
param(
  [Parameter(Mandatory=$true)][string]$InputProp,
  [Parameter(Mandatory=$true)][string]$OutputProp
)
$ErrorActionPreference = "Stop"
if (!(Test-Path -LiteralPath $InputProp)) { throw "InputProp nao encontrado: $InputProp" }
$lines = Get-Content -LiteralPath $InputProp

$map = [ordered]@{
  "ro.product.brand"        = "TERVAXON"
  "ro.product.manufacturer" = "TERVAXON"
  "ro.product.model"        = "TERVAXON"
  "ro.product.name"         = "tervaxon"
  "ro.product.device"       = "tervaxon"
  "ro.build.product"        = "tervaxon"
  "ro.product.system.brand"        = "TERVAXON"
  "ro.product.system.manufacturer" = "TERVAXON"
  "ro.product.system.model"        = "TERVAXON"
  "ro.product.system.name"         = "tervaxon"
  "ro.product.system.device"       = "tervaxon"
  "ro.product.vendor.brand"        = "TERVAXON"
  "ro.product.vendor.manufacturer" = "TERVAXON"
  "ro.product.vendor.model"        = "TERVAXON"
  "ro.product.vendor.name"         = "tervaxon"
  "ro.product.vendor.device"       = "tervaxon"
}

$seen = @{}
$out = foreach ($line in $lines) {
  $replaced = $false
  foreach ($k in $map.Keys) {
    if ($line -match ("^" + [regex]::Escape($k) + "=")) {
      $outLine = "$k=$($map[$k])"
      $seen[$k] = $true
      $outLine
      $replaced = $true
      break
    }
  }
  if (-not $replaced) { $line }
}
# adiciona chaves que nao existiam
$extra = @()
foreach ($k in $map.Keys) { if (-not $seen.ContainsKey($k)) { $extra += "$k=$($map[$k])" } }
if ($extra.Count -gt 0) {
  $out = @("# TERVAXON branding") + $extra + @("") + $out
}
Set-Content -LiteralPath $OutputProp -Value $out -Encoding UTF8
Write-Host "Gerado: $OutputProp"
Write-Host "Chaves definidas: $($map.Count)"
