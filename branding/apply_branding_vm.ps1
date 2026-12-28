param(
  [string]$Adb = "C:\Users\nickc\AppData\Local\Android\Sdk\platform-tools\adb.exe",
  [string]$Assets = ""
)
$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
if ($Assets -eq "") { $Assets = Join-Path $root "assets" }

$temp = Join-Path $env:TEMP "tervaxon-brand-vm"
New-Item -ItemType Directory -Force -Path $temp | Out-Null

function Run-Adb { param([string[]]$a) & $Adb @a; if ($LASTEXITCODE -ne 0) { throw "adb falhou: $($a -join ' ')" } }

$mapSystem = [ordered]@{
  "ro.product.system.brand"        = "TERVAXON"
  "ro.product.system.device"       = "tervaxon"
  "ro.product.system.manufacturer" = "TERVAXON"
  "ro.product.system.model"        = "TERVAXON"
  "ro.product.system.name"         = "tervaxon"
  "ro.system.build.fingerprint"    = "TERVAXON/tervaxon/tervaxon:15/BP1A.250405.005.C1/13151952:user/release-keys"
  "ro.build.fingerprint"           = "TERVAXON/tervaxon/tervaxon:15/BP1A.250405.005.C1/13151952:user/release-keys"
  "ro.build.display.id"            = "TERVAXON 1.0 (Android 15)"
  "ro.build.description"           = "tervaxon-user 15 BP1A.250405.005.C1 13151952 release-keys"
  "ro.build.product"               = "tervaxon"
  "net.bt.name"                    = "TERVAXON"
  "ro.tervaxon.version"            = "1.0"
  "ro.tervaxon.update.repo"        = "mkzeira/TERVAXON"
  "ro.tervaxon.update.url"         = "https://api.github.com/repos/mkzeira/TERVAXON/releases/latest"
  "ro.product.brand"               = "TERVAXON"
  "ro.product.manufacturer"        = "TERVAXON"
  "ro.product.model"               = "TERVAXON"
  "ro.product.name"                = "tervaxon"
  "ro.product.device"              = "tervaxon"
}
$mapProduct = [ordered]@{
  "ro.product.product.brand"        = "TERVAXON"
  "ro.product.product.device"       = "tervaxon"
  "ro.product.product.manufacturer" = "TERVAXON"
  "ro.product.product.model"        = "TERVAXON"
  "ro.product.product.name"         = "tervaxon"
  "ro.product.build.fingerprint"    = "TERVAXON/tervaxon/tervaxon:15/BP1A.250405.005.C1/13151952:user/release-keys"
}
$mapSystemExt = [ordered]@{
  "ro.product.system_ext.brand"        = "TERVAXON"
  "ro.product.system_ext.device"       = "tervaxon"
  "ro.product.system_ext.manufacturer" = "TERVAXON"
  "ro.product.system_ext.model"        = "TERVAXON"
  "ro.product.system_ext.name"         = "tervaxon"
  "ro.system_ext.build.fingerprint"    = "TERVAXON/tervaxon/tervaxon:15/BP1A.250405.005.C1/13151952:user/release-keys"
}

function Rewrite-Prop {
  param([string]$Remote, [string]$Local, [System.Collections.IDictionary]$Map)
  Run-Adb @("pull", $Remote, $Local)
  if (!(Test-Path -LiteralPath $Local)) { Write-Warning "Nao encontrado no dispositivo: $Remote"; return }
  $lines = Get-Content -LiteralPath $Local
  $seen = @{}
  $out = foreach ($line in $lines) {
    $done = $false
    foreach ($k in $Map.Keys) {
      if ($line -match ("^" + [regex]::Escape($k) + "=")) {
        "$k=$($Map[$k])"
        $seen[$k] = $true
        $done = $true
        break
      }
    }
    if (-not $done) { $line }
  }
  $extra = @()
  foreach ($k in $Map.Keys) { if (-not $seen.ContainsKey($k)) { $extra += "$k=$($Map[$k])" } }
  if ($extra.Count -gt 0) { $out = @("# TERVAXON branding") + $extra + @("") + $out }
  [System.IO.File]::WriteAllLines($Local, $out, (New-Object System.Text.UTF8Encoding $false))
  Run-Adb @("push", $Local, $Remote)
  Run-Adb @("shell", "chcon", "u:object_r:system_file:s0", $Remote)
  Write-Host "Rebrand: $Remote ($($Map.Count) chaves)"
}

Run-Adb @("wait-for-device")
Run-Adb @("root")
Start-Sleep -Seconds 2
Run-Adb @("remount")
Start-Sleep -Seconds 3

Rewrite-Prop "/system/build.prop" (Join-Path $temp "system.build.prop") $mapSystem
Rewrite-Prop "/product/etc/build.prop" (Join-Path $temp "product.build.prop") $mapProduct
Rewrite-Prop "/system_ext/etc/build.prop" (Join-Path $temp "system_ext.build.prop") $mapSystemExt

$boot = Join-Path $Assets "bootanimation.zip"
$wall = Join-Path $Assets "wallpaper-1080x1920.png"
$icon = Join-Path $Assets "icon-tervaxon-512.png"
Run-Adb @("push", $boot, "/product/media/bootanimation.zip")
Run-Adb @("push", $boot, "/system/media/bootanimation.zip")
Run-Adb @("push", $wall, "/sdcard/tervaxon-wallpaper.png")
Run-Adb @("push", $wall, "/product/media/tervaxon-wallpaper.png")
Run-Adb @("push", $icon, "/product/media/tervaxon-icon.png")
Run-Adb @("shell", "chmod", "0644", "/product/media/bootanimation.zip", "/system/media/bootanimation.zip", "/product/media/tervaxon-wallpaper.png", "/product/media/tervaxon-icon.png")
Run-Adb @("shell", "chcon", "u:object_r:system_file:s0", "/product/media/bootanimation.zip", "/system/media/bootanimation.zip", "/product/media/tervaxon-wallpaper.png", "/product/media/tervaxon-icon.png")
$wallApk = Join-Path $PSScriptRoot "TERVAXON-Wallpaper.apk"
if (Test-Path -LiteralPath $wallApk) {
  Run-Adb @("install", "-r", $wallApk)
  Run-Adb @("shell", "am", "start", "-n", "com.tervaxon.wallpaper/.Main")
}
Run-Adb @("shell", "settings", "put", "global", "device_name", "TERVAXON")
Run-Adb @("shell", "settings", "put", "secure", "bluetooth_name", "TERVAXON")
Write-Host "TERVAXON aplicado. Reiniciando para carregar build.prop..."
Run-Adb @("reboot")
Write-Host "Aguardando boot..."
Start-Sleep -Seconds 40
Run-Adb @("wait-for-device")
Run-Adb @("shell", "settings", "put", "global", "device_name", "TERVAXON")
Run-Adb @("shell", "settings", "put", "secure", "bluetooth_name", "TERVAXON")
Write-Host "Pronto."
