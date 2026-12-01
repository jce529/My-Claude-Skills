# model-roster-update 사용 설명서

`jev-model-routing`이 쓰는 모델 목록(`skills/jev-model-routing/models.md`)을 현재 상태와 대조해 최신화하는 스킬입니다. **사용자 PC에서, 요청할 때만** 실행합니다. 정기 실행은 하지 않습니다.

## 1. 언제 쓰나

- "모델 목록 업데이트", "라우팅 모델 최신화"를 요청할 때
- `jev-model-routing`이 "모델 목록 검증이 오래됐다"고 알릴 때(검증일 14일 초과)
- `model_not_found`나 agy 폴백이 반복될 때
- 새 모델이 나왔다는 소식을 들었을 때

## 2. 준비물

- 사용자 PC에 `agy`와 `codex` CLI가 설치되어 로그인되어 있어야 합니다. 없는 채널은 `검증 불가`로 남기고 추측하지 않습니다.
- Claude는 Models API 키가 있으면 API로, 없으면 공식 모델 개요 문서로 확인합니다.

## 3. 설치

```bash
mkdir -p ~/.claude/skills/model-roster-update
cp skills/model-roster-update/SKILL.md ~/.claude/skills/model-roster-update/SKILL.md
```

Codex CLI는 `~/.codex/skills/model-roster-update/`에 같은 파일을 둡니다.

레포 루트의 `install.sh --pull`(Windows는 `install.ps1 -Pull`)로 모든 스킬을 한 번에 설치·업데이트할 수 있습니다. PR이 머지된 뒤에는 이 명령으로 PC에 반영하세요.

## 4. 흐름

```
수집(agy models · codex 캐시 · Claude 문서/API)
 → models.md와 비교(신규 · 삭제 · 이름 변경 · 미검증 해소)
 → 제안 표 제시
 → 사용자 승인
 → models.md + SKILL/USAGE/README 사본 동시 수정
 → grep으로 옛 ID 잔존 확인 → 브랜치 + PR
```

## 5. 원칙

- 값을 확정하는 근거는 CLI 출력과 공식 문서입니다. 블로그와 뉴스는 변경 감지용입니다.
- 승인 없이 파일을 고치지 않습니다. `main`에 직접 푸시하지 않습니다.
- 사용자가 지정한 모델과 프로젝트 `model_overrides`는 건드리지 않습니다.
- 제외 목록(예: Fable 계열)에 있는 모델은 후보에서 뺍니다.
