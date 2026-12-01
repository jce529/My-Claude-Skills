# 모델 목록 (jev-model-routing 원본)

`jev-model-routing`이 쓰는 모델 ID의 **단일 원본**이다. `SKILL.md` §2 표와 `USAGE.md` 표는 이 파일을 그대로 옮긴 사본이며, 다르면 이 파일이 맞다. 갱신은 `model-roster-update` 스킬로만 한다(사용자 승인 후).

- 프로젝트의 `.planning/model-routing/models.md`가 있으면 그쪽이 우선한다.
- `verified`: 값을 확인한 날짜. `source`: 확인 방법. `no`는 미검증이다.
- 확인하지 못한 값을 확정값처럼 쓰지 않는다.

last_full_check: 2026-12-01 (부분 검증: Claude만 공식 문서로 확인, GPT·Gemini는 아래 표시 참고)

## 티어 표

| 티어 | Claude | GPT (Codex `-m`) | Gemini (`agy --model`) |
|---|---|---|---|
| T4 | `opus` | `gpt-6.1-sol` | `gemini-4-carbon-high` |
| T3 | `sonnet` | `gpt-6-sol` | `gemini-4-neon-high` |
| T2 | — | `gpt-6.1-terra` | `gemini-4-neon-medium` |
| T1 | `haiku` | `gpt-6-luna` | `gemini-4-hydrogen-medium` |
| T0 | — | `gpt-5.6-luna` | `gemini-4-hydrogen-low` |

## 검증 기록

### Claude (별칭 → 현재 모델)

| 별칭 | 현재 모델 ID | verified | source |
|---|---|---|---|
| `opus` | `claude-opus-5-5` | 2026-12-01 | 공식 모델 개요 문서 |
| `sonnet` | `claude-sonnet-5-5` | 2026-12-01 | 공식 모델 개요 문서 |
| `haiku` | `claude-haiku-5-5` | 2026-12-01 | 공식 모델 개요 문서 |

### GPT

| ID | verified | source |
|---|---|---|
| `gpt-6.1-sol` | 2026-11-02 | `models_cache.json` + `codex exec` 호출 (사용자 PC) |
| `gpt-6-sol` | 2026-11-02 | 동일 |
| `gpt-6.1-terra` | 2026-11-02 | 동일 |
| `gpt-6-luna` | 2026-11-02 | 동일 |
| `gpt-5.6-luna` | 2026-11-02 | 동일. 최신 목록 유지 여부는 재확인 필요 |

### Gemini

| ID | verified | source |
|---|---|---|
| `gemini-4-carbon-high` | no | 이름·접미사 모두 추정 (`agy models` 확인 필요) |
| `gemini-4-neon-high` | no | 추정 |
| `gemini-4-neon-medium` | no | 추정 |
| `gemini-4-hydrogen-medium` | no | 추정 |
| `gemini-4-hydrogen-low` | no | 추정 |

## 제외 목록

| 모델 | 이유 | 결정일 |
|---|---|---|
| Claude Fable 계열 (`claude-fable-*`) | 사용 크레딧 전용이라 제외 (사용자 결정) | 2026-12-01 |
| Claude Mythos 계열 | 인증된 조직 전용 | 2026-12-01 |
| `gpt-6-astra`, `gpt-5.6-sol` | 용도 미정. 쓰지 않음 | 2026-11-02 |
| `gpt-reserve`, `gpt-5.5`, `codex-auto-review` | 숨김 모델 | 2026-11-02 |
| `gemini-4-argon-*`, `gemini-3.8-flash-*` | 2026-11-30 Antigravity 종료 보도(2차 출처). 대체: 위 표 | 2026-12-01 |

## 변경 이력

- 2026-12-01: Gemini 열을 Argon/3.8 Flash에서 Carbon/Neon/Hydrogen으로 교체(미검증). Fable 제외 목록 추가. 이 파일 신설.
