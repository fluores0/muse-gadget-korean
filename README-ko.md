# Waveshare ESP32-S3-Touch-AMOLED-1.8 (V2)에서 한글 자막 표시하기

이 브랜치는 [wupsbr/waveshare-muse-gadget-sdk](https://github.com/wupsbr/waveshare-muse-gadget-sdk)
포크(커밋 `2c64881`)에 1.8인치 AMOLED 보드에서 한글이 보이게 한 것입니다.
원본에서는 화면 폰트가 라틴·중국어·일본어만 지원해서, 한글 답변이 빈칸으로
나옵니다. 여기에 Noto Sans KR 부분집합 폰트를 추가하고 자막 폰트로 만들었습니다.

실제 기기(Waveshare ESP32-S3-Touch-AMOLED-1.8 V2, CO5300 패널, CST816 터치)에서
확인했습니다. 한글 날씨 답변이 읽히게 나옵니다.

<video src="docs/korean-caption-demo.mp4" controls></video>

*동영상: 기기 동작 모습 — READY → LISTENING → THINKING → SPEAKING, 한글
날씨 답변("김제는 오늘 맑고, 눈은 안 와요…")이 줄 간격 맞게 나옵니다.*

## 바뀐 내용

| 파일 | 변경 사항 |
|---|---|
| `esp32/components/muse/fonts/lv_font_muse_kr_16.c` | 새로 추가: Noto Sans KR 부분집합, 16px, bpp 1, 무압축 (자주 쓰는 한글 음절 2,349개 + ASCII + 자모). 다른 크기용으로만 넣어 둠. |
| `esp32/components/muse/fonts/lv_font_muse_kr_20.c` | 새로 추가: 같은 부분집합, 20px. 다른 크기용으로만 넣어 둠. |
| `esp32/components/muse/fonts/lv_font_muse_kr_24.c` | 새로 추가: 같은 부분집합, 24px. **이게 자막 폰트입니다.** |
| `esp32/components/muse/fonts/korean2350.txt` | 부분집합에 들어간 한글 음절 2,349개 목록. |
| `esp32/components/muse/fonts/rebuild-korean-fonts.sh` | Noto Sans KR에서 폰트 3개를 다시 만드는 스크립트 (폰트 원본은 저장소에 없음, 아래 참고). |
| `esp32/components/muse/CMakeLists.txt` | `CONFIG_MUSE_CJK_FONT`이 켜져 있을 때 `lv_font_muse_kr_24.c`를 빌드 목록에 추가. |
| `esp32/components/muse/muse_ui.c` | `caption_font()`가 24px 한글 폰트를 주 폰트로, Unifont 16px CJK(`muse_font_cjk_16`)를 한자·가나용 폴백으로 돌려주게 변경. |
| `esp32/devices/sdkconfig.muse-waveshare-s3-18` | `CONFIG_MUSE_CJK_FONT=y` 추가. |

한글 폰트를 주 폰트로 한 이유: LVGL은 줄 간격을 주 폰트에서 가져옵니다.
unscii 16px를 주 폰트로 하고 24px 한글을 폴백으로 두면, 24px 한글 글자가
윗줄과 겹칩니다. 한글 폰트를 주 폰트로 두면 줄 높이(24px에서 30px)가 한글에
맞아 겹침이 사라집니다. 한글 폰트가 ASCII도 포함해서, 자막에는 unscii가
필요 없습니다. 한자와 일본어 가나·한자는 16px CJK 폴백으로 여전히 나오는데,
주변 한글보다 작게 보입니다.

bpp 1, 무압축으로 한 이유: 처음에는 bpp 4, 압축(`bitmap_format 1`)으로
만들었는데 한글 자막이 완전히 빈칸으로 나왔습니다. 프로젝트 자체 CJK 폰트가
bpp 1, 무압축(`bitmap_format 0`)이라서, 똑같이 맞추니 됐습니다.

## 빌드와 플래시

필요한 것: ESP-IDF **v6.0.1**(포크 버전입니다. 상위 프로젝트는 이제 v6.0.3을
씁니다), Muse SDK 토큰(`mgst_…`, gadgets.muse.ai > Account > SDK tokens에서
발급), 개발자 모드를 켠 Muse 앱.

저장소 루트에서:

```sh
# 토큰과 음성 키는 secrets/에 둡니다 (gitignore 처리됨, 절대 커밋하지 마세요).
# 파일 하나당 비밀 하나, 마지막 줄바꿈 없이:
echo -n "<muse-sdk-token>" > secrets/muse_sdk_token
chmod 600 secrets/*
```

`esp32/`에서:

```sh
tools/muse/board.sh build s18
tools/muse/board.sh flash s18
```

그다음 Muse 앱에서 페어링합니다. 설정 > 기기 > 개발자 모드 > 기기 추가 >
`MuseGadget-XXXXXX`를 고르고, BOOT을 짧게 눌러 확인한 뒤 2.4 GHz Wi-Fi에
연결합니다. BOOT(GPIO0)이 말하기 버튼입니다. PWR을 약 10초 누르면 전원이
꺼집니다.

빌드가 이미 있는 상태에서 오버레이를 고쳤으면, `build-muse-waveshare-s3-18/`
안에 생긴 `sdkconfig`(또는 빌드 폴더 전체)를 지우고 다시 빌드하세요. 생성된
설정이 오버레이 변경보다 우선합니다.

## 폰트 크기 바꾸기

24px에서는 한 줄에 한글 약 12자가 나옵니다. 16px이나 20px을 쓰려면 두 곳에서
파일 이름만 바꾸면 됩니다. `esp32/components/muse/CMakeLists.txt`의
`lv_font_muse_kr_24.c`와 `esp32/components/muse/muse_ui.c`의 `LV_FONT_DECLARE`
및 `font = lv_font_muse_kr_24;` 줄입니다. 그다음 다시 빌드하세요.

## 폰트 다시 만들기

`esp32/components/muse/fonts/`에서:

```sh
npm install lv_font_conv   # 1.5.3
# NotoSansKR.ttf(Google Fonts, Noto Sans KR)를 이 폴더에 둡니다.
./rebuild-korean-fonts.sh
```

이 스크립트는 `korean2350.txt`의 음절과 ASCII, 자모만 남기도록 Noto Sans KR을
잘라서 16/20/24px, bpp 1, 무압축으로 만듭니다. 그리고 생성기가 뱉는
`#include "lvgl/lvgl.h"`를 `#include "lvgl.h"`로 고칩니다. 프로젝트의
`gen_cjk_font.sh`도 똑같이 합니다. 이걸 안 고치면 빌드가
`lvgl/lvgl.h: No such file or directory`에서 실패합니다.

## 음성 답변 (ElevenLabs)

음성 답변은 대화와 별개입니다. 답변 글자는 Muse에서 오고, 이 포크가 그
글자를 ElevenLabs에 보내서 음성으로 바꿉니다. `secrets/elevenlabs_api_key`
(Text to Speech 권한이 있는 키)와 `secrets/elevenlabs_voice_id`가 필요합니다.
키가 없으면 글자만 나옵니다.

주의할 점 하나, 2026-11-29에 확인했습니다. ElevenLabs Voice Library에서
가져온 목소리는 무료 요금제에서 `HTTP 402 ... Free users cannot use library
voices via the API`로 막히고, 기기는 조용히 글자만 보여줍니다. 기본 목소리
`EXAVITQu4vr4xnSDxMaL`(Sarah)은 무료 요금제에서도 됩니다. 라이브러리 목소리를
쓰려면 유료 요금제가 필요하거나, 자기 계정에서 직접 만든 목소리를 써야 합니다.
