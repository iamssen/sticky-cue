# design

Sticky Cue 앱의 디자인입니다. Claude의 Design canvas 형식(`.dc.html` artboard + `canvas.json`)입니다.

## 보기

- Claude artifact: <https://claude.ai/artifact/6Te8uF94mkpKfRtNx7zsmy> ("Sticky Cue 디자인", 비공개)
- `.dc.html`은 Design type이 제공하는 런타임(`support.js` 등)으로 그려지므로, 로컬에서 브라우저로 열면 보이지 않습니다. artifact에서 봅니다.
- artboard 하나만 크게 보려면 링크 뒤에 `#play-{파일 이름}`을 붙입니다. 예: `#play-Main`

## 파일

- `canvas.json`: canvas 배치(artboard 위치·크기), 메모
- `Main.dc.html`: 편집 앱. 포스트잇 다섯 장과 각 카드 아래의 스케줄 설정. 반복 방식, 요일, 색, 시간대를 바꾸면 상태 표시가 함께 바뀝니다(Play). Tweaks에서 바탕(밝음/어두움)과 창 투명도를 바꿉니다.
- `Empty.dc.html`: 포스트잇이 하나도 없을 때(새 포스트잇 칸만)
- `Icon.dc.html`: 앱 아이콘과 작은 크기 모습, Icon Composer 레이어 구성

## artifact와 맞추기

이 디렉터리가 원본이고, artifact의 `project/` 아래 파일은 사본입니다. 여기 파일을 고치면 artifact에도 다시 올립니다. artifact 쪽에서 고친 것이 있으면 이 디렉터리로 가져옵니다.

- 올리는 위치: `design/{파일}` → artifact의 `project/{파일}`
- `README.md`는 올리지 않습니다.

## 정한 것

- 카드는 이 Mac의 중간 위젯과 같은 344×164pt입니다(시스템 로그의 `systemMedium::344.00/164.00`).
- 디자인의 기준 시각은 12월 17일(목) 오전 10:12입니다. 카드 위의 상태(지금 표시 중, 오늘은 쉼 등)는 이 시각으로 계산합니다.
- 창과 카드의 Liquid Glass는 HTML로 같게 그릴 수 없어, 반투명과 blur로 흉내 냈습니다. 창은 바탕화면이 비치도록 두되 어둡게 칠한 glass(앱: Clear glass + 검정 35%, 디자인 Tweak `glassAlpha` 기본 0.35)로 두고, 제목·상태 줄·+ 아이콘은 바탕화면과 상관없이 밝은 색(#F2F0FA)입니다.
- 포스트잇 글자는 가로·세로 가운데 정렬이고, 카드 안쪽(304×128)에 맞춰 13~30px 사이에서 가장 큰 크기로 정합니다. 디자인에서는 글자 폭을 어림해 계산하고, 앱에서는 실제 글자 폭으로 맞춥니다.
