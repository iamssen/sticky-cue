# Sticky Cue SPEC

구현 기준과 그 근거입니다. 변경과 검증 기록은 [HISTORY.md](HISTORY.md)에 있습니다.

## 데이터

- 포스트잇 목록은 App Group 폴더의 `notes.json` 하나입니다(`{"version": 1, "notes": [...]}`). 편집 앱이 쓰고 위젯이 읽습니다.
- App Group은 `{Team ID}.stickycue`입니다. build.sh가 서명 인증서의 OU에서 Team ID를 읽어 entitlements와 두 Info.plist의 `StickyCueAppGroup`에 넣습니다. macOS에서는 Team ID로 시작하는 App Group이 provisioning profile 없이 동작합니다.
- 편집 앱은 고친 뒤 0.4초 기다렸다가 저장하고 `WidgetCenter.reloadAllTimelines()`를 부릅니다. 앱이 끝날 때도 저장합니다.
- 파일을 읽지 못하면(깨진 JSON 등) 편집 앱은 저장하지 않고 창 위에 오류를 보여 줍니다. 읽지 못한 파일을 빈 목록으로 덮어쓰지 않기 위해서입니다. 파일이 없으면 빈 목록으로 시작합니다.

## 스케줄

- 반복: 매일, 매주(요일 여러 개, 하나도 없으면 "요일을 고르세요"), 매월(1~31일 또는 말일). 그 달에 없는 날짜(예: 2월 30일)에는 나타나지 않습니다.
- 시간: 하루 종일 또는 시작~끝(분 단위). 끝이 시작보다 이르면 다음 날까지 이어지고, 자정 뒤 부분은 전날 일정에 속합니다.
- 기준 달력은 사용자의 현재 달력과 시간대입니다.

## 위젯과 순환

- 위젯은 중간 크기(systemMedium) 하나만 지원합니다. 이 Mac에서 344×164pt입니다.
- 지금 해당하는 포스트잇이 여러 장이면 5분(300초) 칸마다 번갈아 보입니다. 칸 번호는 `floor(epoch / 300)`이고 `해당 목록[칸 번호 % 장수]`를 보여 줍니다. 앱과 위젯이 같은 계산을 쓰므로 둘이 어긋나지 않습니다.
- timeline은 지금부터 6시간을 만들고(보이는 포스트잇이 바뀌는 5분 경계마다 entry), 끝나면(`.atEnd`) 다시 만듭니다. WidgetKit 문서는 entry를 5분 이상 간격으로 두라고 하고, 하루 새로 고침 예산은 40~70회입니다. 편집 앱이 앞에 있을 때의 새로 고침은 예산에 들지 않습니다.
- 지금 보일 포스트잇이 없으면 글 없이 옅은 빈 칸을 보여 줍니다.
- 글자는 가로·세로 가운데 정렬이고, 카드 안쪽 304×128pt에 들어가는 13~30pt 중 가장 큰 크기(semibold)를 씁니다(`shared/TextFit.swift`). 편집 앱과 위젯이 같은 크기를 씁니다.

## 빌드

- 위젯 extension은 `-application-extension`과 `-Xlinker -e -Xlinker _NSExtensionMain`으로 링크합니다. 이 진입점이 없으면 extension이 시작하자마자 멈춰 위젯 갤러리에 나타나지 않습니다(PoC에서 crash report로 확인).
- 위젯 Info.plist는 `CFBundlePackageType XPC!`, `NSExtensionPointIdentifier com.apple.widgetkit-extension`입니다. 위젯은 app-sandbox와 App Group entitlement가 필요합니다.
- 서명은 키체인의 Apple Development 인증서로 합니다(`STICKYCUE_SIGNING_IDENTITY`로 바꿀 수 있음). provisioning profile은 필요하지 않습니다.
- 결과물과 설치 위치에는 `rsync -a --delete`로 덮어씁니다. 번들을 지우고 다시 만들면 chronod가 바탕화면에 놓인 위젯을 없앱니다(PoC에서 확인).
- 덮어쓴 뒤 이전 위젯 프로세스가 남아 있으면 새로 고침이 `bundleStubNotSupported`로 실패하므로 build.sh가 그 프로세스를 끝냅니다.
- 앱 아이콘은 `icon/StickyCue.icon`을 `actool`로 컴파일합니다.
