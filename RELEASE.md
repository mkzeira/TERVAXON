# Publicar TERVAXON no GitHub (updates)

Repo: `https://github.com/mkzeira/TERVAXON` (publico, branch `main`, atualmente vazio).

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

Isso identifica a origem das atualizacoes. Para **atualizar automaticamente dentro do celular** (app `Updater` + TWRP), o proximo passo e embutir um priv-app na GSI que le essas props, baixa o OTA da Release e chama `RecoverySystem.installPackage()`.
