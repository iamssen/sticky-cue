# Sticky Cue 작업 지침

- 사람이 읽는 문서, 주석, 테스트 설명은 한국어로 작성합니다.
- Git 커밋 메시지는 변경 성격에 맞게 `feat:`, `fix:`, `chore:` 등의 접두사를 붙입니다.
- GitHub 공개 저장소 `iamssen/sticky-cue`에 push합니다. 공개 저장소이므로 Team ID·인증서 정보·개인 경로 같은 개인 정보를 파일에 넣지 않습니다.

## shapeflow

- 이 프로젝트는 shapeflow(Shape → Build → Close)를 따른다.
- main에서 변경을 요청받았을 때, 그것이 버그 수정 같은 작은 변경이 아니라 무엇을 만들지 정해야 하는 작업이면 바로 구현하지 않는다. Shape로 정리하고 `/shapeflow:build`를 쓰도록 권한다. 사용자가 그대로 진행하라고 하면 따른다.
- `shape/{id}/`는 진행 중인 구상이고, `shape/closed/`는 요청할 때만 읽는다.
- `build/{id}` 브랜치에서는 `shape/{id}/README.md`가 의뢰서다.
- SPEC은 `shape/`를 근거로 삼지 않는다.

## 디자인

- `design/`은 Sticky Cue 앱의 디자인이다. 형식과 Claude artifact 링크는 `design/README.md`에 있다.
- `design/`을 고치면 같은 작업에서 `design/README.md`의 artifact에도 다시 올린다.
- Shape에서 디자인을 바꿀 때는 필요한 파일을 `design/`에서 `shape/{id}/design/`으로 복사해 그 사본을 고친다. Claude에서 볼 artifact가 필요하면 Shape용 artifact를 새로 만든다. `design/`의 artifact는 고치지 않는다.
- 앱이 생긴 뒤에는 `design/`을 앱과 같은 모습으로 유지한다. Build에서 코드와 함께 고친다.

## 구조

- `code/`: 구현. 구현 지침은 `code/AGENTS.md`, 구현 기준은 `code/SPEC.md`, 변경·검증 기록은 `code/HISTORY.md`에 있다.
- `design/`: 디자인. `shape/`: shapeflow 구상.
- 빌드 결과물은 저장소 루트의 `dist/Sticky Cue.app`이다.
