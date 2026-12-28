# TERVAXON

Sistema Android 15 QPR2 baseado na **Google AOSP GSI** com identidade e visual TERVAXON — feito para celulares com Project Treble, testado antes no Android Emulator (notebook x86_64).

## Versão atual: 1.0 (Android 15 QPR2, `BP1A.250405.005.C1`)

### Downloads (GitHub Releases)
- `TERVAXON-GSI-arm64.img` — GSI para celular (ARM64)
- `TERVAXON-OTA-v1.0.zip` — pacote OTA para TWRP (usado pelo app `Updater` embutido)
- `vbmeta.img` — vbmeta para desabilitar verificação
- `SHA256SUMS` — hashes SHA-256 de todos os arquivos

### Instalar no celular
Pré-requisitos: bootloader desbloqueado, ADB/fastboot, Project Treble, bateria > 50%. **Apaga todos os dados.**

Via PC:
```powershell
adb reboot fastboot
fastboot flash system TERVAXON-GSI-arm64.img
fastboot flash vbmeta vbmeta.img --disable-verity --disable-verification
fastboot reboot
```
Via TWRP: baixe `TERVAXON-OTA-v1.0.zip` e instale pelo recovery, ou abra o app **TERVAXON Updater** no sistema.

### Atualizações
- **Dentro do sistema:** app `TERVAXON Updater` (`/system/priv-app/TervaxonUpdater`) consulta `ro.tervaxon.update.url` = `https://api.github.com/repos/mkzeira/TERVAXON/releases/latest`, verifica SHA-256 e agenda a instalação do OTA via `RecoverySystem.installPackage()` (requer TWRP/custom recovery).
- **Pelo PC:** `branding\tervaxon-update.ps1 [-Flash]` puxa a Release mais recente, confere o hash e grava via fastboot.

### O que tem de TERVAXON
- 19 chaves de identidade em `/system/build.prop` + 6 em `/product/etc/build.prop` + 6 em `/system_ext/etc/build.prop` (`ro.product.*`, fingerprints, `ro.build.display.id=TERVAXON 1.0 (Android 15)`, `net.bt.name=TERVAXON`, `ro.tervaxon.update.*`).
- Bootanimation própria (36 frames, 12 fps, logo + barra de progresso), wallpaper e ícone.
- App `TERVAXON Updater` + utilitário `TERVAXON-Wallpaper.apk`.

### Testar no notebook (Windows x86_64)
```powershell
& "C:\Users\nickc\AppData\Local\Android\Sdk\emulator\emulator.exe" -avd TERVAXON-VM -writable-system -no-audio -no-snapshot -gpu swiftshader_indirect -selinux permissive
```
O AVD roda a variante x86_64 com a mesma marca; Windows não executa AVD ARM64.

### Regenerar / contribuir
- `branding\rebrand_gsi.sh` — rebrandiza um `system.img` de GSI (roda no WSL Alpine `TERVAXON-Linux`).
- `branding\apply_branding_gsi.ps1 -Arch arm64|x86_64` — atalho PowerShell.
- `branding\make_bootanimation.py` — gera `assets\bootanimation.zip`.
- `branding\make_ota_zip.py` — gera `GSI\TERVAXON-OTA-v1.0.zip` e `GSI\SHA256SUMS`.
- `branding\apply_branding_vm.ps1` — aplica a marca num AVD/dispositivo já conectado.
- Ver `TERVAXON-GSI.md` e `RELEASE.md` para detalhes e limitações (GSI oficial é dev/evaluation; não troca o logo do bootloader).
