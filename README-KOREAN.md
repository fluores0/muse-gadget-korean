# Korean captions on the Waveshare ESP32-S3-Touch-AMOLED-1.8 (V2)

This branch is the [wupsbr/waveshare-muse-gadget-sdk](https://github.com/wupsbr/waveshare-muse-gadget-sdk)
fork (commit `2c64881`) plus legible Korean captions on the 1.8" AMOLED board.
Upstream, the screen fonts cover Latin, Chinese and Japanese only, so Korean
replies render blank. These changes add a Noto Sans KR subset font and make it
the caption font.

Korean version: [README-ko.md](README-ko.md).

Verified on real hardware (Waveshare ESP32-S3-Touch-AMOLED-1.8 V2, CO5300
panel, CST816 touch): a Korean weather reply renders legibly.

<video src="docs/korean-caption-demo.mp4" controls></video>

*Video: the device — READY → LISTENING → THINKING → SPEAKING, with the
Korean weather reply ("김제는 오늘 맑고, 눈은 안 와요…") rendering on
cleanly spaced lines.*

## What changed

| File | Change |
|---|---|
| `esp32/components/muse/fonts/lv_font_muse_kr_16.c` | New: Noto Sans KR subset, 16 px, bpp 1, uncompressed (2,349 frequent Hangul syllables + ASCII + Jamo). Alternate size, not wired in. |
| `esp32/components/muse/fonts/lv_font_muse_kr_20.c` | New: same subset at 20 px. Alternate size, not wired in. |
| `esp32/components/muse/fonts/lv_font_muse_kr_24.c` | New: same subset at 24 px. **This is the caption font.** |
| `esp32/components/muse/fonts/korean2350.txt` | The 2,349 Hangul syllables in the subset. |
| `esp32/components/muse/fonts/rebuild-korean-fonts.sh` | Regenerates the three fonts from Noto Sans KR (not committed, see below). |
| `esp32/components/muse/CMakeLists.txt` | Builds `lv_font_muse_kr_24.c` when `CONFIG_MUSE_CJK_FONT` is on. |
| `esp32/components/muse/muse_ui.c` | `caption_font()` returns the 24 px Korean font as primary, with Unifont's 16 px CJK (`muse_font_cjk_16`) as fallback for Hanja/kana. |
| `esp32/devices/sdkconfig.muse-waveshare-s3-18` | `CONFIG_MUSE_CJK_FONT=y`. |

Why the Korean font is primary, not a fallback: LVGL takes line spacing
from the primary font. With unscii 16 px primary and a 24 px Korean fallback,
24 px Hangul glyphs overlap the line above. As primary, the Korean font sets
the line height (30 px at 24 px) and lines no longer overlap. The Korean font
covers ASCII too, so unscii is not needed for captions. Hanja and Japanese
kana/kanji still display through the 16 px CJK fallback, smaller than the
Korean around them.

Why bpp 1, uncompressed: the first build used bpp 4, compressed
(`bitmap_format 1`), and Korean captions came out completely blank. The
project's own CJK font is bpp 1, uncompressed (`bitmap_format 0`); matching
that fixed it.

## Build and flash

Prerequisites: ESP-IDF **v6.0.1** (the fork's version; upstream now wants
v6.0.3), a Muse SDK token (`mgst_…`, from gadgets.muse.ai > Account >
SDK tokens), and the Muse app with Developer mode on.

From the repo root:

```sh
# Token and voice key live in secrets/ (gitignored, never committed).
# One file per secret, no trailing newline:
echo -n "<muse-sdk-token>" > secrets/muse_sdk_token
chmod 600 secrets/*
```

From `esp32/`:

```sh
tools/muse/board.sh build s18
tools/muse/board.sh flash s18
```

Then pair in the Muse app: Settings > Devices > Developer mode > Add Device
> `MuseGadget-XXXXXX`, short-press BOOT to confirm, join 2.4 GHz Wi-Fi.
BOOT (GPIO0) is the talk button; holding PWR ~10 s cuts power.

If you edited an overlay after a build already exists, delete the generated
`sdkconfig` in `build-muse-waveshare-s3-18/` (or the whole build directory)
and rebuild: the generated config overrides later overlay edits.

## Switching font size

24 px shows about 12 Korean characters per line. To use 16 px or 20 px
instead, change the filename in two places — `esp32/components/muse/CMakeLists.txt`
(`lv_font_muse_kr_24.c`) and `esp32/components/muse/muse_ui.c`
(`LV_FONT_DECLARE` + the `font = lv_font_muse_kr_24;` line) — then rebuild.

## Regenerating the fonts

In `esp32/components/muse/fonts/`:

```sh
npm install lv_font_conv   # 1.5.3
# Place NotoSansKR.ttf (Google Fonts, Noto Sans KR) in this directory.
./rebuild-korean-fonts.sh
```

The script subsets Noto Sans KR to the syllables in `korean2350.txt` plus
ASCII and Jamo, at 16/20/24 px, bpp 1, uncompressed, and fixes the
`#include "lvgl/lvgl.h"` the generator emits to `#include "lvgl.h"`, the way
the project's `gen_cjk_font.sh` does. Without that fix the build fails with
`lvgl/lvgl.h: No such file or directory`.

## Spoken replies (ElevenLabs)

Spoken replies are separate from the conversation: the reply text comes from
Muse, and this fork sends it to ElevenLabs for speech. It needs
`secrets/elevenlabs_api_key` (a key with the Text to Speech permission) and
`secrets/elevenlabs_voice_id`. Without a key, replies stay text-only.

One gotcha, found on 2026-11-29: a voice taken from the ElevenLabs Voice
Library fails on the free plan with `HTTP 402 ... Free users cannot use
library voices via the API`, and the gadget silently falls back to text. The
built-in voice `EXAVITQu4vr4xnSDxMaL` (Sarah) works on the free plan; a
library voice needs a paid plan, or a voice created in your own account.
