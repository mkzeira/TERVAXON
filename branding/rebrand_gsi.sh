#!/bin/sh
set -e
BASE=${1:-/mnt/c/Users/nickc/OneDrive/Desktop/TERVAXON/GSI/base/system.img}
ASSETS=${2:-/mnt/c/Users/nickc/OneDrive/Desktop/TERVAXON/assets}
OUT=${3:-/mnt/c/Users/nickc/OneDrive/Desktop/TERVAXON/GSI/TERVAXON-GSI-arm64.img}
WORK=${4:-/work}
RAW=$WORK/system_raw.img
MNT=$WORK/mnt
SELINUX=u:object_r:system_file:s0

mkdir -p "$MNT"
if [ ! -f "$RAW" ]; then cp "$BASE" "$RAW"; fi

python3 - "$RAW" <<'PY'
import sys, struct
p = sys.argv[1]
with open(p, 'r+b') as f:
    f.seek(1024 + 0x5c)
    compat, incompat, ro_compat = struct.unpack('<III', f.read(12))
    if ro_compat & 0x4000:
        ro_compat &= ~0x4000
        f.seek(1024 + 0x5c + 8)
        f.write(struct.pack('<I', ro_compat))
        print('shared_blocks flag removida')
PY

mount -o loop "$RAW" "$MNT"

python3 - "$MNT" <<'PY'
import sys, os
m = sys.argv[1]
maps = {
    'system/build.prop': {
        'ro.product.system.brand': 'TERVAXON',
        'ro.product.system.device': 'tervaxon',
        'ro.product.system.manufacturer': 'TERVAXON',
        'ro.product.system.model': 'TERVAXON',
        'ro.product.system.name': 'tervaxon',
        'ro.system.build.fingerprint': 'TERVAXON/tervaxon/tervaxon:15/BP1A.250405.005.C1/13151952:user/release-keys',
        'ro.build.fingerprint': 'TERVAXON/tervaxon/tervaxon:15/BP1A.250405.005.C1/13151952:user/release-keys',
        'ro.build.display.id': 'TERVAXON 1.0 (Android 15)',
        'ro.build.description': 'tervaxon-user 15 BP1A.250405.005.C1 13151952 release-keys',
        'ro.build.product': 'tervaxon',
        'net.bt.name': 'TERVAXON',
        'ro.tervaxon.version': '1.0',
        'ro.tervaxon.update.repo': 'mkzeira/TERVAXON',
        'ro.tervaxon.update.url': 'https://api.github.com/repos/mkzeira/TERVAXON/releases/latest',
        'ro.product.brand': 'TERVAXON',
        'ro.product.manufacturer': 'TERVAXON',
        'ro.product.model': 'TERVAXON',
        'ro.product.name': 'tervaxon',
        'ro.product.device': 'tervaxon',
    },
    'system/product/etc/build.prop': {
        'ro.product.product.brand': 'TERVAXON',
        'ro.product.product.device': 'tervaxon',
        'ro.product.product.manufacturer': 'TERVAXON',
        'ro.product.product.model': 'TERVAXON',
        'ro.product.product.name': 'tervaxon',
        'ro.product.build.fingerprint': 'TERVAXON/tervaxon/tervaxon:15/BP1A.250405.005.C1/13151952:user/release-keys',
    },
    'system/system_ext/etc/build.prop': {
        'ro.product.system_ext.brand': 'TERVAXON',
        'ro.product.system_ext.device': 'tervaxon',
        'ro.product.system_ext.manufacturer': 'TERVAXON',
        'ro.product.system_ext.model': 'TERVAXON',
        'ro.product.system_ext.name': 'tervaxon',
        'ro.system_ext.build.fingerprint': 'TERVAXON/tervaxon/tervaxon:15/BP1A.250405.005.C1/13151952:user/release-keys',
    },
}
for rel, kv in maps.items():
    path = os.path.join(m, rel)
    with open(path, 'r', encoding='utf-8') as f:
        lines = f.read().splitlines()
    seen = set()
    out = []
    for line in lines:
        replaced = False
        for k, v in kv.items():
            if line.startswith(k + '='):
                out.append(k + '=' + v)
                seen.add(k)
                replaced = True
                break
        if not replaced:
            out.append(line)
    extra = [k + '=' + v for k, v in kv.items() if k not in seen]
    if extra:
        out.insert(0, '# TERVAXON branding')
        out = extra + out
    with open(path, 'w', encoding='utf-8', newline='\n') as f:
        f.write('\n'.join(out) + '\n')
    print('rebrand:', rel, len(kv), 'chaves')
PY

mkdir -p "$MNT/system/media"
setfattr -n security.selinux -v "$SELINUX" "$MNT/system/media"
cp "$ASSETS/bootanimation.zip" "$MNT/system/product/media/bootanimation.zip"
cp "$ASSETS/bootanimation.zip" "$MNT/system/media/bootanimation.zip"
cp "$ASSETS/wallpaper-1080x1920.png" "$MNT/system/product/media/tervaxon-wallpaper.png"
cp "$ASSETS/icon-tervaxon-512.png" "$MNT/system/product/media/tervaxon-icon.png"
chmod 0644 "$MNT/system/product/media/bootanimation.zip" "$MNT/system/media/bootanimation.zip" "$MNT/system/product/media/tervaxon-wallpaper.png" "$MNT/system/product/media/tervaxon-icon.png"
for f in "$MNT/system/product/media/bootanimation.zip" "$MNT/system/media/bootanimation.zip" "$MNT/system/product/media/tervaxon-wallpaper.png" "$MNT/system/product/media/tervaxon-icon.png"; do
  setfattr -n security.selinux -v "$SELINUX" "$f"
done

mkdir -p "$MNT/system/priv-app/TervaxonUpdater" "$MNT/system/etc/permissions"
setfattr -n security.selinux -v "$SELINUX" "$MNT/system/priv-app" "$MNT/system/priv-app/TervaxonUpdater" "$MNT/system/etc/permissions"
cp "$ASSETS/TervaxonUpdater.apk" "$MNT/system/priv-app/TervaxonUpdater/TervaxonUpdater.apk"
cp "$ASSETS/privapp-permissions-tervaxon.xml" "$MNT/system/etc/permissions/privapp-permissions-tervaxon.xml"
chmod 0644 "$MNT/system/priv-app/TervaxonUpdater/TervaxonUpdater.apk" "$MNT/system/etc/permissions/privapp-permissions-tervaxon.xml"
for f in "$MNT/system/priv-app/TervaxonUpdater/TervaxonUpdater.apk" "$MNT/system/etc/permissions/privapp-permissions-tervaxon.xml"; do
  setfattr -n security.selinux -v "$SELINUX" "$f"
done

umount "$MNT"
e2fsck -fn "$RAW" >/dev/null 2>&1 || true
cp "$RAW" "$OUT"
echo "GERADO: $OUT"
ls -lh "$OUT"
