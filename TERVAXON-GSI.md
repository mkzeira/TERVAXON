# TERVAXON — ROM GSI Android 15

Objetivo: pegar uma ROM pronta (Google AOSP GSI Android 15 QPR2) e deixá-la com a identidade **TERVAXON**, sem compilar AOSP do zero.

## O que foi feito
- Base oficial: `aosp_arm64-exp-BP1A.250405.005.C1-13151952-61d23231.zip` (ARM64, para celulares GSI).
- Base de teste no notebook: `aosp_x86_64-exp-BP1A.250405.005.C1-13151952-12978bf9.zip` (x86_64, para Android Emulator no Windows).
- Como a GSI oficial baixada já vem com o `system.img` ext4 pronto, não foi preciso `lpunpack`/`lpmake`: o script `branding\rebrand_gsi.sh` monta o ext4 no WSL (`TERVAXON-Linux`), remove a flag `shared_blocks` (necessária para rw mount), reescreve 28 chaves de identidade em 3 `build.prop`, copia bootanimation/wallpaper/ícone, ajusta permissões `0644` e contexto SELinux `u:object_r:system_file:s0`, e gera os `.img` finais.

## Arquivos principais
- `GSI\TERVAXON-GSI-arm64.img` — imagem **para celular** (ARM64, Android 15, marca TERVAXON).
- `GSI\TERVAXON-GSI-x86_64.img` — mesma marca, compilada para x86_64 (teste no notebook).
- `GSI\vbmeta.img` — vbmeta da GSI oficial para flash com verificação desabilitada.
- `branding\rebrand_gsi.sh` — script de rebrandização da GSI (WSL Alpine).
- `branding\apply_branding_gsi.ps1` — atalho PowerShell para regenerar `arm64` ou `x86_64`.
- `branding\apply_branding_vm.ps1` — aplica a marca direto no Android Emulator/APD já rodando (`adb root` + `adb remount` + `-writable-system`).
- `branding\TERVAXON-Wallpaper.apk` — utilitário assinado com debug key que aplica o wallpaper TERVAXON no boot/lançamento (Android 15 não tem `cmd wallpaper set`).
- `branding\make_bootanimation.py` — gera o bootanimation limpo (36 frames, 12 fps, logo + barra de progresso).
- `branding\tervaxon-update.ps1` — puxa a Release mais recente de `mkzeira/TERVAXON`, valida SHA-256 e (com `-Flash`) grava no celular; ver `RELEASE.md`.
- `assets\TervaxonUpdater.apk` + `branding\TERVAXON-Updater-src\` — app `TERVAXON Updater` embutido como priv-app na GSI; consulta a API do GitHub, valida SHA-256 e instala o OTA via `RecoverySystem` (TWRP).
- `GSI\TERVAXON-OTA-v1.0.zip` — pacote OTA com `system.img` + `vbmeta.img` + `updater-script` para TWRP.
- `assets\` — `bootanimation.zip`, `wallpaper-1080x1920.png`, `icon-tervaxon-512.png`.
- `legacy-x86\` — tentativa anterior (Android-x86/VirtualBox) arquivada e **não** é o caminho atual.

## Teste no notebook (já executado)
- AVD: `TERVAXON-VM` (Android 15 Google APIs x86_64, `pixel_7`), criado com `avdmanager`.
- Iniciado com `-writable-system -selinux permissive` para permitir `adb remount` sem fastboot/unlock.
- Verificado no dispositivo em execução:
  - `ro.product.model`, `ro.product.brand`, `ro.product.manufacturer` = `TERVAXON`
  - `ro.build.display.id` = `TERVAXON 1.0 (Android 15)`
  - `ro.build.fingerprint`, `ro.system.build.fingerprint`, `ro.product.build.fingerprint`, `ro.system_ext.build.fingerprint` = `TERVAXON/tervaxon/tervaxon:15/BP1A.250405.005.C1/13151952:user/release-keys`
  - `net.bt.name`, `settings global device_name`, `settings secure bluetooth_name` = `TERVAXON`
  - bootanimation, wallpaper e ícone presentes em `/system/media` e `/product/media`.

## Como rodar a VM novamente
```powershell
$sdk = "C:\Users\nickc\AppData\Local\Android\Sdk"
& "$sdk\emulator\emulator.exe" -avd TERVAXON-VM -writable-system -no-audio -no-snapshot -gpu swiftshader_indirect -selinux permissive
```

## Como instalar no celular (GSI ARM64)
Pré-requisitos: celular com **Project Treble**, bootloader desbloqueável, `fastboot`, USB debugging e bateria > 50%. Todos os dados serão apagados.
```powershell
adb reboot fastboot
fastboot flash system GSI\TERVAXON-GSI-arm64.img
fastboot flash vbmeta GSI\vbmeta.img --disable-verity --disable-verification
fastboot reboot
```
Em alguns aparelhos é necessário `fastboot delete-logical-partition product` / `system_ext` ou usar `fastboot flash system` via `fastbootd` (`adb reboot fastboot`); consulte o guia GSI específico do modelo. Após o primeiro boot, use `branding\apply_branding_vm.ps1` se quiser reforçar o wallpaper/device_name.

## Limitações importantes
- GSI oficial do Google é **dev/evaluation**, não certificada CTS nem para redistribuição comercial; apps que exigem `Play Integrity`/SafetyNet (bancos, streaming) podem não funcionar.
- GSI não troca o **logo do bootloader** (primeiro logo de fabricante); a marca aparece no bootanimation e no sistema.
- O bootanimation usa resolução `720x1280`, 36 frames a 12 fps, com fade-in, logo TERVAXON e barra de progresso (`branding\make_bootanimation.py` regenera os assets).
- No Windows x86_64, o Android Emulator **não** executa AVD ARM64; por isso o teste visual no notebook usa a variante x86_64.
