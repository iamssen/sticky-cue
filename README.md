# Sticky Cue

정해진 스케줄에 맞춰 나타나는 macOS 바탕화면 포스트잇 위젯입니다.

- 편집 앱에서 실제 위젯(중간 크기)과 같은 모양의 카드에 직접 글을 씁니다.
- 카드 아래에서 스케줄(매일·매주·매월과 시간 범위 또는 하루 종일)을 정합니다.
- 바탕화면에 위젯을 올리면 지금 스케줄에 해당하는 포스트잇이 나타나고, 여러 장이면 5분 간격으로 번갈아 보입니다.

![바탕화면의 Sticky Cue 위젯](preview-1.png)

![Sticky Cue 편집 앱](preview-2.png)

## 빌드와 설치

macOS 26 이상, Xcode(명령줄 도구 `swiftc`·`actool`)와 키체인의 Apple Development 인증서가 필요합니다. Xcode 프로젝트는 없습니다.

```bash
code/test.sh
```

```bash
code/build.sh
```

```bash
code/build.sh --install
```

- `code/build.sh`는 `dist/Sticky Cue.app`을 만듭니다.
- `--install`은 같은 앱을 `~/Applications/Sticky Cue.app`에 덮어씁니다. 앱이 실행 중이면 멈춥니다.
- 설치한 앱을 지우고 다시 만들면 바탕화면에 놓은 위젯이 사라집니다. build.sh는 기존 번들 위에 덮어씁니다.

## 쓰기

1. Sticky Cue를 열고 + 칸을 눌러 포스트잇을 만든 뒤 바로 글을 씁니다.
2. 카드 아래에서 반복(매일·매주·매월), 색, 요일이나 날짜, 시간대를 정합니다. 카드 위에 지금 상태(지금 표시 중, 오늘은 쉼 등)가 나옵니다.
3. 바탕화면을 우클릭해 "위젯 편집…"에서 Sticky Cue(중간 크기)를 놓습니다.

고친 내용은 바로 저장되고 위젯도 새로 고쳐집니다. 저장 위치는 `~/Library/Group Containers/{Team ID}.stickycue/notes.json`입니다. Team ID는 서명 인증서의 것입니다.

## 구성

- [code/](code/AGENTS.md): 앱·위젯 소스, 빌드·테스트 스크립트, [SPEC](code/SPEC.md), [변경 기록](code/HISTORY.md)
- [design/](design/README.md): 편집 앱과 아이콘 디자인(Claude Design canvas)
- `shape/`: shapeflow 구상
