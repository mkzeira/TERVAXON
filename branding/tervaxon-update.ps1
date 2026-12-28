param(
  [ValidateSet("arm64", "x86_64")][string]$Arch = "arm64",
  [switch]$Flash,
  [string]$Repo = "mkzeira/TERVAXON",
  [string]$OutDir = ""
)
$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
if ($OutDir -eq "") { $OutDir = Join-Path $root "GSI" }
New-Item -ItemType Directory -Force -Path $OutDir | Out-Null

$asset = if ($Arch -eq "arm64") { "TERVAXON-GSI-arm64.img" } else { "TERVAXON-GSI-x86_64.img" }
$api = "https://api.github.com/repos/$Repo/releases/latest"
$headers = @{ "User-Agent" = "TERVAXON-Updater"; "Accept" = "application/vnd.github+json" }

$rel = Invoke-RestMethod -Uri $api -Headers $headers
Write-Host "Release: $($rel.tag_name) - $($rel.html_url)"
$item = $rel.assets | Where-Object { $_.name -eq $asset } | Select-Object -First 1
if (-not $item) { throw "Asset '$asset' nao encontrado na release $($rel.tag_name)" }

$shaItem = $rel.assets | Where-Object { $_.name -eq "SHA256SUMS" } | Select-Object -First 1
$expected = $null
if ($shaItem) {
  $resp = Invoke-WebRequest -Uri $shaItem.browser_download_url -UseBasicParsing
  $sums = if ($resp.Content -is [byte[]]) { [System.Text.Encoding]::UTF8.GetString($resp.Content) } else { [string]$resp.Content }
  $line = $sums -split "`n" | Where-Object { $_ -match [regex]::Escape($asset) } | Select-Object -First 1
  if ($line -and $line -match "([0-9a-fA-F]{64})") { $expected = $Matches[1].ToLower() }
}

$local = Join-Path $OutDir $asset
$need = $true
if (Test-Path -LiteralPath $local) {
  $cur = (Get-FileHash -LiteralPath $local -Algorithm SHA256).Hash.ToLower()
  if ($expected -and $cur -eq $expected) { $need = $false; Write-Host "Ja esta na versao mais recente ($cur)." }
  elseif (-not $expected) { Write-Host "Local: $cur (release nao fornece SHA256SUMS)" }
}
if ($need) {
  $tmp = Join-Path $env:TEMP ("tervaxon-update-" + $asset)
  Write-Host "Baixando $asset ($([math]::Round($item.size / 1MB)) MB)..."
  Invoke-WebRequest -Uri $item.browser_download_url -OutFile $tmp -UseBasicParsing
  $got = (Get-FileHash -LiteralPath $tmp -Algorithm SHA256).Hash.ToLower()
  if ($expected -and $got -ne $expected) { throw "SHA-256 nao confere: $got != $expected" }
  Move-Item -LiteralPath $tmp -Destination $local -Force
  Write-Host "Atualizado: $local ($got)"
}

if ($Flash) {
  if ($Arch -ne "arm64") { throw "Flash via fastboot so suportado para arm64 (celular)" }
  $sdk = "C:\Users\nickc\AppData\Local\Android\Sdk\platform-tools"
  $fb = Join-Path $sdk "fastboot.exe"
  $adb = Join-Path $sdk "adb.exe"
  $vbmeta = Join-Path $OutDir "vbmeta.img"
  if (-not (Test-Path -LiteralPath $vbmeta)) {
    Invoke-WebRequest -Uri ($rel.assets | Where-Object { $_.name -eq "vbmeta.img" } | Select-Object -First 1).browser_download_url -OutFile $vbmeta -UseBasicParsing
  }
  & $adb reboot fastboot
  & $fb flash system $local
  & $fb flash vbmeta $vbmeta --disable-verity --disable-verification
  & $fb reboot
  Write-Host "Flash concluido."
}
