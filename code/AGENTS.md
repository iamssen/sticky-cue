# Sticky Cue 구현 지침

이 문서의 경로는 `code/` 기준입니다. 저장소 전체 지침은 [루트 AGENTS.md](../AGENTS.md)에 있습니다.

- Swift/SwiftUI와 WidgetKit으로 만들고 `swiftc`·`actool`로 빌드합니다. Xcode 프로젝트와 외부 패키지를 두지 않습니다.
- 구성: `shared/`(모델·스케줄·저장·글자 크기, 앱과 위젯이 함께 씀), `app/`(편집 앱), `widget/`(위젯 extension), `tests/`, `icon/`(Icon Composer `.icon`과 레이어 생성 스크립트)
- 스케줄과 순환 규칙은 `shared/Schedule.swift`에 두고 `tests/`로 검사합니다. 앱과 위젯이 같은 계산을 씁니다.
- 아이콘은 `python3 icon/make_assets.py`로 다시 만듭니다. SVG와 `icon.json`을 직접 고치지 않습니다.
- `./test.sh`와 `./build.sh`로 변경을 검증합니다. 저장소 루트에서는 `code/test.sh`, `code/build.sh`로 실행합니다. 결과물은 저장소 루트의 `dist/Sticky Cue.app`입니다.
- 빌드·설치 위치의 번들을 `rm -rf`로 지우지 않습니다. 바탕화면에 놓은 위젯이 사라집니다. 이유와 다른 제약은 [SPEC.md](SPEC.md)에 있습니다.
- 디버거(lldb)를 앱이나 위젯 프로세스에 붙이지 않습니다. macOS 개발자 도구 권한 창이 뜹니다. 위젯 동작은 `/usr/bin/log`의 chronod 기록으로 확인합니다.
- 화면이 바뀌면 `../design/`도 같은 모습으로 고치고 artifact에 다시 올립니다.
