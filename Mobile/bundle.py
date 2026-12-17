"""Package the bootable guest and its launcher without the user's data disk."""
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile

output = Path("build/mobile")
files = [output / "phone.elf", Path("Mobile/Launch.command"), Path("Mobile/Font/OFL.txt")]
archive = output / "kernelXNU-QEMU.zip"
with ZipFile(archive, "w", compression=ZIP_DEFLATED) as bundle:
    for source in files:
        bundle.write(source, "kernelXNU-QEMU/" + source.name)
print(archive)
