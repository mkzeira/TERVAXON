# apply_branding_adb.ps1 - Nivel A (visual) TERVAXON
# Requer: adb no PATH e dispositivo/emulador acessivel (ADB over network ou USB)
param(
  [string]$Adb = "adb",
  [string]$Device = ""  # opcional: -s <id>
)
$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
$wall = Join-Path $root "assets\wallpaper-1920x1080.png"
$icon = Join-Path $root "assets\icon-tervaxon-512.png"

$adbArgs = @()
if ($Device -ne "") { $adbArgs += @("-s", $Device) }

function Run-Adb { param([string[]]$a) & $Adb @adbArgs @a; if ($LASTEXITCODE -ne 0) { Write-Warning "adb falhou: $($a -join ' ')" } }

Write-Host "== TERVAXON Nivel A (visual) =="
Run-Adb @("wait-for-device")
Run-Adb @("root")
Start-Sleep -Seconds 1

# Envia wallpaper para o dispositivo
$remote = "/sdcard/tervaxon-wallpaper.png"
Run-Adb @("push", $wall, $remote)
# Tenta aplicar via cmd (Android 7+)
Run-Adb @("shell", "cmd", "wallpaper", "set", $remote)
# Fallback: copia para local conhecido
Run-Adb @("shell", "settings", "put", "global", "device_name", "TERVAXON")
Run-Adb @("shell", "settings", "put", "secure", "bluetooth_name", "TERVAXON")
Run-Adb @("shell", "settings", "put", "system", "device_name", "TERVAXON")

Write-Host "Wallpaper enviado e nome do dispositivo ajustado (onde suportado)."
Write-Host "Passo manual: defina o papel de parede pela galeria se o cmd wallpaper nao estiver disponivel."
Write-Host "Icone/launcher: instale um launcher via APK e aplique o icone em $icon"
