"""Generate an antialiased glyph atlas for the freestanding renderer using Pillow."""
import hashlib
import pathlib
import struct
import sys
from PIL import ImageFont

# google/fonts at 731277002495d04cd9790f1ae3eddd88ec55a887, ofl/inter/Inter[opsz,wght].ttf
font_path = pathlib.Path(sys.argv[1])
digest = hashlib.sha256(font_path.read_bytes()).hexdigest()
if digest != "29160a80ff49ddcab2c97711247e08b1fab27a484a329ce8b813d820dc559031":
    raise ValueError("Unexpected Inter font revision")

sizes = [15, 20, 32, 54, 80]
index = bytearray()
pixels = bytearray()
for size in sizes:
    font = ImageFont.truetype(font_path, size)
    font.set_variation_by_axes([min(32, size), 560 if size < 40 else 500])
    for code in range(32, 256):
        char = chr(code)
        if 127 <= code < 160:
            char = " "
        if size > 32 and char not in "0123456789:.-":
            char = " "
        mask, (dx, dy) = font.getmask2(char, mode="L", anchor="ls")
        offset = len(sizes) * 224 * 9 + len(pixels)
        index += struct.pack("<IBBbbB", offset, *mask.size, dx, dy, round(font.getlength(char)))
        pixels.extend(bytes(mask))
pathlib.Path(__file__).with_name("Inter.atlas").write_bytes(index + pixels)
