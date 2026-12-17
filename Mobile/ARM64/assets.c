// Embed the same immutable design resources in the host tests and guest ELF.
#include <stdint.h>
#ifdef __APPLE__
#define ASSET_SECTION ".section __TEXT,__const\n"
#define PREFIX "_"
#else
#define ASSET_SECTION ".section .rodata\n"
#define PREFIX ""
#endif
__asm__(ASSET_SECTION
    ".balign 16\n"
    PREFIX "font_atlas:\n"
    ".incbin \"Mobile/Font/Inter.atlas\"\n"
    ".balign 16\n"
    PREFIX "wallpaper_atlas:\n"
    ".incbin \"Mobile/Design/Wallpaper.rgb\"\n"
    PREFIX "icon_atlas:\n"
    ".incbin \"Mobile/Design/GuestIcons.rgba\"\n"
    ".text\n");
extern const uint8_t font_atlas[], wallpaper_atlas[];
const uint8_t *font_bytes(void) { return font_atlas; }
const uint8_t *wallpaper_bytes(void) { return wallpaper_atlas; }

extern const uint8_t icon_atlas[];
const uint8_t *icon_bytes(void) { return icon_atlas; }
