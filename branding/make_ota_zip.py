#!/usr/bin/env python3
import hashlib
import os
import zipfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
GSI = os.path.join(ROOT, "GSI")
OUT = os.path.join(GSI, "TERVAXON-OTA-v1.0.zip")
SYSTEM = os.path.join(GSI, "TERVAXON-GSI-arm64.img")
VBMETA = os.path.join(GSI, "vbmeta.img")

SCRIPT = """ui_print("=================================");
ui_print(" TERVAXON 1.0 - Android 15 GSI  ");
ui_print("=================================");
ui_print("Extraindo imagens...");
package_extract_file("system.img", "/tmp/tervaxon-system.img");
package_extract_file("vbmeta.img", "/tmp/tervaxon-vbmeta.img");
ui_print("Gravando particao logica system...");
run_program("/sbin/dd", "if=/tmp/tervaxon-system.img", "of=/dev/block/mapper/system", "bs=1M");
ui_print("Gravando vbmeta...");
run_program("/sbin/dd", "if=/tmp/tervaxon-vbmeta.img", "of=/dev/block/by-name/vbmeta", "bs=4096");
delete("/tmp/tervaxon-system.img", "/tmp/tervaxon-vbmeta.img");
ui_print("TERVAXON 1.0 instalado!");
ui_print("Se o boot falhar por verificação, use:");
ui_print("fastboot flash vbmeta vbmeta.img --disable-verity --disable-verification");
"""


def sha(p):
    h = hashlib.sha256()
    with open(p, "rb") as f:
        for b in iter(lambda: f.read(1 << 20), b""):
            h.update(b)
    return h.hexdigest()


with zipfile.ZipFile(OUT, "w", compression=zipfile.ZIP_STORED) as z:
    z.writestr("META-INF/com/google/android/updater-script", SCRIPT)
    z.write(SYSTEM, "system.img")
    z.write(VBMETA, "vbmeta.img")
    sums = "  ".join([sha(SYSTEM), "system.img"]) + "\n" + "  ".join([sha(VBMETA), "vbmeta.img"]) + "\n"
    z.writestr("SHA256SUMS", sums)

with open(os.path.join(GSI, "SHA256SUMS"), "w", newline="\n") as f:
    f.write(sha(SYSTEM) + "  TERVAXON-GSI-arm64.img\n")
    f.write(sha(VBMETA) + "  vbmeta.img\n")
    f.write(sha(OUT) + "  TERVAXON-OTA-v1.0.zip\n")
print("GERADO:", OUT, os.path.getsize(OUT), "bytes")
print(sums.strip())
