#!/bin/sh
# Regenerate the LVGL Korean subset fonts in this directory.
# Needs: NotoSansKR.ttf (Google Fonts, Noto Sans KR — not committed, 10 MB)
# and lv_font_conv 1.5.3 (`npm install lv_font_conv`).
# Symbols: korean2350.txt (2,349 frequent Hangul syllables) + ASCII + Jamo.
# bpp 1, uncompressed: bpp 4 compressed fonts render blank on this board.
set -e
cd "$(dirname "$0")"
SYMS=$(python3 -c "print(''.join(c for c in open('korean2350.txt', encoding='utf-8').read() if not c.isspace()))")
for SIZE in 16 20 24; do
  ./node_modules/.bin/lv_font_conv \
    --size "$SIZE" --bpp 1 --format lvgl \
    --font NotoSansKR.ttf \
    -r 0x20-0x7E -r 0x3130-0x318F \
    --symbols "$SYMS" \
    --lv-font-name "lv_font_muse_kr_$SIZE" \
    --no-kerning --no-compress \
    -o "lv_font_muse_kr_$SIZE.c"
  # lv_font_conv emits #include "lvgl/lvgl.h", but this project includes LVGL
  # as "lvgl.h" (same sed as the project's gen_cjk_font.sh). Without this,
  # the build fails with: fatal error: lvgl/lvgl.h: No such file or directory.
  sed -i '' 's|#include "lvgl/lvgl.h"|#include "lvgl.h"|' "lv_font_muse_kr_$SIZE.c" 2>/dev/null || \
  sed -i 's|#include "lvgl/lvgl.h"|#include "lvgl.h"|' "lv_font_muse_kr_$SIZE.c"
done
