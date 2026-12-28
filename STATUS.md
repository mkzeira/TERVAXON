STATUS: CONCLUIDO — TERVAXON GSI Android 15 (identidade + visual)

Base: Google AOSP GSI BP1A.250405.005.C1 (Android 15 QPR2)
- ARM64 (celular): GSI\TERVAXON-GSI-arm64.img (1.8G)
- x86_64 (teste VM): GSI\TERVAXON-GSI-x86_64.img (1.9G)
- vbmeta: GSI\vbmeta.img

Identidade aplicada (28 chaves em 3 build.prop):
ro.product.*, ro.product.system.*, ro.product.product.*, ro.product.system_ext.*,
ro.build.fingerprint, ro.build.display.id, ro.build.description, ro.build.product, net.bt.name

Visual: bootanimation.zip + wallpaper-1080x1920.png + icon-tervaxon-512.png

VM de teste no notebook: AVD TERVAXON-VM (Android Emulator, x86_64, -writable-system)
- Validado via adb: model/brand/manufacturer/build.id/fingerprint/bt.name = TERVAXON
- Wallpaper aplicado com branding\TERVAXON-Wallpaper.apk

Legado x86/Android-x86/VirtualBox: arquivado em legacy-x86\ (nao usar)

Update repo: mkzeira/TERVAXON — Release v1.0 PUBLICADA (https://github.com/mkzeira/TERVAXON/releases/tag/v1.0)
Assets: TERVAXON-GSI-arm64.img, TERVAXON-OTA-v1.0.zip, vbmeta.img, SHA256SUMS
App Updater embutido (/system/priv-app/TervaxonUpdater, permissao RECOVERY) + branding\tervaxon-update.ps1
Validado: Updater consultou a Release v1.0 e exibiu SHA-256 do OTA; script PC detectou versao atual.

Documentacao completa: TERVAXON-GSI.md, RELEASE.md
Scripts: branding\rebrand_gsi.sh, apply_branding_gsi.ps1, apply_branding_vm.ps1
