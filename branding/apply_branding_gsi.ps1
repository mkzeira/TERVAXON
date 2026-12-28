param(
  [ValidateSet("arm64", "x86_64")][string]$Arch = "arm64"
)
$ErrorActionPreference = "Stop"
$root = "C:\Users\nickc\OneDrive\Desktop\TERVAXON"
function To-Wsl([string]$p) {
  $s = $p -replace '\\', '/'
  "/mnt/" + $s.Substring(0, 1).ToLower() + $s.Substring(2)
}
$base = if ($Arch -eq "arm64") { "GSI/base" } else { "GSI/base_x86_64" }
$work = if ($Arch -eq "arm64") { "/work" } else { "/work_x86" }
$out = if ($Arch -eq "arm64") { "GSI/TERVAXON-GSI-arm64.img" } else { "GSI/TERVAXON-GSI-x86_64.img" }
$cmd = "sh " + (To-Wsl (Join-Path $root "branding\rebrand_gsi.sh")) + " " +
       (To-Wsl (Join-Path $root "$base\system.img")) + " " +
       (To-Wsl (Join-Path $root "assets")) + " " +
       (To-Wsl (Join-Path $root $out)) + " " + $work
wsl -d TERVAXON-Linux -- sh -c $cmd
if ($LASTEXITCODE -ne 0) { throw "rebrand_gsi.sh falhou" }
Copy-Item -LiteralPath (Join-Path $root "$base\vbmeta.img") -Destination (Join-Path $root "GSI\vbmeta.img") -Force
Write-Host "Pronto: $(Join-Path $root ($out -replace '/', '\'))"
