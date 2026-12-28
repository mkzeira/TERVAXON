# Publicar TERVAXON no GitHub (updates)

Repo: `https://github.com/mkzeira/TERVAXON` (publico, branch `main`).
Release publicada: **v1.0** — `https://github.com/mkzeira/TERVAXON/releases/tag/v1.0`
Assets: `TERVAXON-GSI-arm64.img`, `TERVAXON-OTA-v1.0.zip`, `vbmeta.img`, `SHA256SUMS`.

## 1. Publicar uma Release
1. Gere as imagens: `branding\apply_branding_gsi.ps1 -Arch arm64` (e `-Arch x86_64` se quiser).
2. Crie `SHA256SUMS` em `GSI\` com os hashes de `build-info.txt`:
   ```
   Get-FileHash GSI\TERVAXON-GSI-arm64.img, GSI\vbmeta.img -Algorithm SHA256 |
     ForEach-Object { "$($_.Hash.ToLower())  $([IO.Path]::GetFileName($_.Path))" } |
     Set-Content GSI\SHA256SUMS -Encoding ASCII
   ```
3. No GitHub: **Releases → Draft a new release** → tag `v1.0` → anexe:
   - `TERVAXON-GSI-arm64.img`
   - `vbmeta.img`
   - `SHA256SUMS`
   → **Publish release**.
   (Ou com `gh`: `gh release create v1.0 GSI\TERVAXON-GSI-arm64.img GSI\vbmeta.img GSI\SHA256SUMS --title "TERVAXON 1.0"`.)

## 2. Puxar atualizacao pelo PC
```powershell
.\branding\tervaxon-update.ps1
.\branding\tervaxon-update.ps1 -Flash
```
O script consulta `https://api.github.com/repos/mkzeira/TERVAXON/releases/latest`, baixa o asset, confere o SHA-256 contra `SHA256SUMS` e (com `-Flash`) grava via `fastboot`.

## 3. Como o sistema "sabe" aonde buscar
As imagens e a VM trazem em `/system/build.prop`:
- `ro.tervaxon.version=1.0`
- `ro.tervaxon.update.repo=mkzeira/TERVAXON`
- `ro.tervaxon.update.url=https://api.github.com/repos/mkzeira/TERVAXON/releases/latest`

Isso identifica a origem das atualizacoes.
O app **TERVAXON Updater** (`/system/priv-app/TervaxonUpdater`, com `android.permission.RECOVERY` via `privapp-permissions-tervaxon.xml`) ja esta embutido nas imagens: ele consulta a Release latest, confere o SHA-256 do `TERVAXON-OTA-v1.0.zip` e chama `RecoverySystem.installPackage()` (requer TWRP/custom recovery no celular).

## Publicar uma versao nova (v1.1, etc.)
1. Atualize `ro.tervaxon.version` em `branding\rebrand_gsi.sh` e `branding\apply_branding_vm.ps1`.
2. Regenere imagens: `branding\apply_branding_gsi.ps1 -Arch arm64` e `python branding\make_ota_zip.py`.
3. Atualize `GSI\SHA256SUMS` e `GSI\build-info.txt`, commit no `main`.
4. Crie nova Release `v1.1` e anexe os 4 assets. O Updater e o `tervaxon-update.ps1` passam a ver a nova versao automaticamente.
