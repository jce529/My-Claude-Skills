# jev-model-routing 사용 설명서

Claude Code·Codex CLI에서 **에이전트, plan, task를 어떤 모델에 맡길지** 정하는 전역 스킬입니다. 작업의 성질(복잡도, 위험도, 자족성)을 Jev 분류기로 확률로 판단하고, 고정 표에 넣어 모델과 실행 채널(Claude, agy/Gemini, Codex/GPT)을 고릅니다.

## 1. 무엇을 하는가

| 입력 | 출력 |
|---|---|
| 작업 목록(task 요약, 파일 목록, 완료 조건) | task별 (티어, 모델, 채널, 검증자) |

핵심 원칙은 다음과 같습니다.

- **싸게 시작하고, 실패하면 한 칸 위로** 올립니다. 같은 모델 재시도는 1회만 합니다.
- **작성자와 검증자는 다른 계열**로 둡니다. Gemini나 GPT가 쓰면 Claude가, Claude가 쓰면 Gemini(안 되면 GPT)가 검증합니다.
- **자족적인 작업은 agy(Gemini)가 1순위**입니다. Claude·GPT 한도를 아끼기 위한 것이고, agy를 쓸 수 없으면 같은 티어의 GPT로 폴백합니다.
- **사용자가 모델을 지정하면 그 값이 항상 우선**합니다. 라우팅은 물러납니다.
- Jev 호출은 plan 단위로 묶고, 결정은 기록해 같은 입력에 다시 부르지 않습니다.

## 2. 설치

### 설치 스크립트 (권장)

레포 루트의 스크립트가 모든 스킬을 `~/.claude/skills/`와 `~/.codex/skills/`에 복사합니다. 이 스킬은 `SKILL.md`, `models.md`, `agy-execute.md`를 함께 복사해야 하는데, 스크립트가 폴더 안의 파일을 USAGE.md만 빼고 전부 복사합니다.

```bash
./install.sh --pull          # 최신 내용을 받고(git pull --ff-only) 설치·업데이트
./install.sh --dry-run       # 복사하지 않고 할 일만 출력
./install.sh --target claude # claude 또는 codex만
./install.sh --clean-legacy  # 예전에 따로 설치한 agy-execute 폴더 삭제(확인 후)
```

Windows PowerShell:

```powershell
.\install.ps1 -Pull
.\install.ps1 -DryRun
.\install.ps1 -Target claude
.\install.ps1 -CleanLegacy
```

업데이트도 같은 명령입니다. `--pull`(`-Pull`)을 붙이면 받아서 덮어씁니다.

### 수동 설치

### Claude Code

```bash
mkdir -p ~/.claude/skills/jev-model-routing
cp skills/jev-model-routing/SKILL.md ~/.claude/skills/jev-model-routing/SKILL.md
cp skills/jev-model-routing/models.md ~/.claude/skills/jev-model-routing/models.md
cp skills/jev-model-routing/agy-execute.md ~/.claude/skills/jev-model-routing/agy-execute.md
```

`SKILL.md`, `models.md`, `agy-execute.md`는 한 스킬의 파일이라 **함께 복사**해야 합니다(하나라도 빠지면 라우팅 또는 agy 실행 절차를 읽지 못합니다). `models.md`는 모델 ID의 단일 원본이며, 모델 목록 갱신은 [model-roster-update](../model-roster-update/USAGE.md)가 맡습니다.

### Codex CLI

```bash
mkdir -p ~/.codex/skills/jev-model-routing
cp skills/jev-model-routing/SKILL.md ~/.codex/skills/jev-model-routing/SKILL.md
cp skills/jev-model-routing/models.md ~/.codex/skills/jev-model-routing/models.md
cp skills/jev-model-routing/agy-execute.md ~/.codex/skills/jev-model-routing/agy-execute.md
```

Windows PowerShell이라면 `~`를 `$HOME`으로 바꿔 쓰면 됩니다.

### 필요한 도구

- **Jev MCP 서버**: Claude Code 플러그인(claude-jev)의 `mcp__plugin_claude-jev_jev__*`(`jev_ask`, `jev_choice`, `jev_noul`, `jev_score`, `jev_doctor`). 지연 로드되므로 스킬이 실행될 때 ToolSearch로 스키마를 먼저 불러옵니다.
- **Antigravity CLI `agy`** (Gemini 채널, 자족 작업의 1순위). Antigravity 계정으로 로그인한 상태에서 `agy models`에 `gemini-4-carbon-*`, `gemini-4-neon-*`, `gemini-4-hydrogen-*`가 보여야 합니다. 없는 기기에서는 자동으로 GPT로 폴백합니다.
- **Codex CLI** (GPT 채널, agy의 폴백). 설치와 로그인은 `codex --version`으로 확인합니다.

Jev를 쓸 수 없으면 스킬은 역할별 기본 티어로 대신하고, 로그에 `classifier: fallback`을 남깁니다. 작업은 멈추지 않습니다.

## 3. 사용법

Claude Code나 Codex에서 자연어로 요청하면 됩니다. 스킬 설명의 키워드(모델 배정, 어떤 모델로 돌릴까, 토큰 아끼면서 등)가 나오면 자동으로 적용됩니다. 직접 호출하려면 다음처럼 쓰면 됩니다.

```text
/jev-model-routing 이 plan의 task 3개 모델 배정해줘
```

### 예시 요청

- "이 plan 실행할 때 어떤 모델로 돌릴지 정해줘"
- "결제 웹훅 수정인데 모델 배정 어떻게 할까"
- "이 작업 토큰 아끼면서 돌리고 싶어"

### 응답에서 확인할 것

스킬은 다음 한 줄 보고를 남깁니다.

```text
task 3개 → Gemini Neon medium ×2, Carbon high ×1 (결제 위험). 검증은 sonnet.
```

그리고 결정 내용을 다음 형식으로 기록합니다. 프로젝트에 `.planning/`이 있으면 plan frontmatter에, 없으면 작업 메모에 씁니다.

```yaml
routing:
  decided: 2026-10-31
  classifier: jev
  tasks:
    - id: 1
      complexity: routine
      risk: medium
      flags: {P1: true, P2: false, P3: true, P4: false}
      tier: 2
      model: gemini-4-neon-medium
      channel: agy             # agy | codex | claude
      verifier: sonnet
```

## 4. 판단 규칙 요약

**복잡도 → 기준 티어**

| 복잡도 | 기준 티어 |
|---|---|
| trivial | T0 (테스트로 검증 가능하면, 아니면 T1) |
| routine | T2 |
| multi_file | T3 |
| architectural | T4 |

**보정**: 위험도 high면 +1, medium이면서 기계적 검증이 안 되면 +1, 설계 판단이 필요하면 최소 T3. 기계 검증이 되고 위험도가 low면 −1.

**채널**: 자족성(P1) ≥ 0.5이고 샌드박스 밖 자원 필요성(P2) ≤ 0.3이면 Gemini(agy), agy를 쓸 수 없으면 GPT(Codex). 그 외에는 Claude.

**티어 표 (기본값)**

| 티어 | Claude | GPT (Codex `-m`) | Gemini (`agy --model`) |
|---|---|---|---|
| T4 | opus | gpt-6.2-sol | gemini-4-carbon-high |
| T3 | sonnet | gpt-6-sol | gemini-4-neon-high |
| T2 | — | gpt-6.1-terra | gemini-4-neon-medium |
| T1 | haiku | gpt-6-luna | gemini-4-hydrogen-medium |
| T0 | — | gpt-5.6-luna | gemini-4-hydrogen-low |

GPT 열은 2026-12-01 기준 `~/.codex/models_cache.json`(codex 0.172.0) 확인으로 검증한 값입니다(`gpt-6.2-sol`은 실제 호출도 확인). 최신 값이 다르면 캐시를 우선합니다. `gpt-6.2-sol`이 안 되면 `gpt-6.1-sol`로 폴백합니다.

**Antigravity 채널 (Gemini, 2026-11-16부터 자동 배정)**

Claude·GPT와 별개의 세 번째 계열이며, 자족적인 작업의 1순위 채널입니다.

```bash
agy -p "<프롬프트>" --model <표의 ID> --mode plan --output-format text --print-timeout <상한>
```

- 계획·조사·검증은 읽기 전용(`--mode plan`)으로 돌립니다. 구현처럼 파일 수정이 필요할 때만 `--mode accept-edits`를 쓰고 `--add-dir`로 범위를 좁힙니다. `--dangerously-skip-permissions`는 쓰지 않습니다.
- 추론 강도는 모델 ID 접미사(`-low`/`-medium`/`-high`)에 들어 있어 `--effort`를 따로 붙이지 않습니다.
- **2026-12-01 갱신**: 보도(2차 출처)에 따르면 Argon과 3.8 Flash는 2026-11-30부로 Antigravity에서 빠집니다. Gemini 열을 Carbon / Neon / Hydrogen으로 바꿨고, ID는 2026-12-01 `agy models`(agy 1.5.20) 출력으로 실재를 확인했습니다.
- 티어 배치는 가설입니다. 새 Gemini 4 라인업의 티어는 가격·포지셔닝 보도만 보고 정했습니다. 로그로 보정하기 전까지 고정 사실로 쓰지 않습니다.
- 승인된 PLAN.md를 구현할 때는 같은 폴더의 `agy-execute.md`를 따르며(아래 §9), 이 표에서 정한 모델 ID를 `--model`로 넘깁니다.
- Gemini가 쓴 결과는 Claude(안 되면 GPT)가 검증합니다. Gemini끼리는 작성·검증하지 않습니다.
- agy가 없거나, 목록에 모델이 없거나, 한도·시간 초과로 실패하면 같은 티어의 GPT로 폴백합니다. GPT도 한도면 Claude로 갑니다. 이 폴백은 에스컬레이션 횟수에 넣지 않습니다.
- 구독과 Gemini API 과금은 별개입니다. 한도 소진 시 오류 문구는 아직 확인하지 않았습니다.

## 5. 프로젝트별 설정 (선택)

프로젝트에 아래 파일이 있으면 스킬이 읽어 씁니다. 없어도 동작합니다.

| 파일 | 역할 |
|---|---|
| `.planning/model-routing/models.md` | 검증된 모델 ID 기록. agy 표가 있으면 스킬 본문보다 우선 |
| `.planning/config.json`의 `model_overrides` | 역할별 고정 모델. 값이 있으면 라우팅에서 제외 |
| `.planning/model-routing/log.md` | 작업마다 결과 한 줄씩 기록 (5건 이상이면 보정 제안) |

## 6. Windows에서 Codex가 실패할 때

2026-11-02 기준 기본값 `[windows] sandbox = "elevated"` 그대로 쉘·`apply_patch`·vitest가 정상 동작합니다(codex-cli 0.166.0 확인). 설정 파일은 고치지 않습니다.

```bash
codex exec -m <모델> -c model_reasoning_effort=medium \
  -s workspace-write -C <작업 폴더> --skip-git-repo-check - < 프롬프트파일 > 출력파일 2>&1
```

- 작성자와 검증자 모두 `-s workspace-write`를 씁니다. `read-only`는 vitest 등이 시스템 Temp에 폴더를 만들다 `EPERM`으로 실패합니다. 대신 `-C`로 범위를 좁히고, 프롬프트에 수정 허용 파일 목록을 적고, 끝난 뒤 `git status`로 범위 밖 변경이 없는지 확인합니다.
- 테스트는 `npx vitest`가 아니라 `node node_modules/vitest/vitest.mjs run <파일>`로 호출하게 합니다(PowerShell에서 `npx.ps1`이 실행 정책에 막힙니다).
- 출력에 `setup refresh`/`Rejected`가 보이면 `-c 'windows.sandbox="unelevated"'`를 붙여 1회 재시도하고, 그래도 실패하면 Claude로 폴백합니다.

## 7. 주의사항

- Jev 확률은 증명이 아닙니다. 확률이 높아도 위험도 보정과 검증 단계는 건너뛰지 않습니다.
- Jev 입력에 비밀 값, 키, 개인정보를 넣지 않습니다.
- 프로젝트의 `model_overrides`나 설정 파일은 스킬이 바꾸지 않습니다. 변경은 사용자 승인 후에만 합니다.
- 외부 웹 콘텐츠를 Jev에 넣기 전에는 `jev_screen`으로 먼저 거릅니다.
- 전역 복사본은 원본과 자동으로 동기화되지 않습니다. 규칙을 바꾸면 이 저장소의 `SKILL.md`를 함께 고칩니다.

## 8. 로그를 보고 규칙 고치기

프로젝트의 `log.md`에 쌓인 기록으로 다음을 판단합니다.

- 낮은 티어의 1차 통과율이 높으면 그 칸을 한 단계 내린다.
- 에스컬레이션률이 30%를 넘으면 한 단계 올리거나 분류 정의를 다듬는다.
- Jev 분류가 결과와 자주 어긋나면 클래스 설명을 보강한다.

규칙 변경은 사용자 승인 후에만 적용합니다.

## 9. agy 실행 위임 (agy-execute.md)

GSD 사이클에서 **설계·검증은 Claude Code가, 실제 코딩은 agy CLI가** 맡도록 역할을 나누는 스킬입니다. `/gsd:plan-phase`로 승인된 PLAN.md를 agy에게 넘기고, 끝나면 Claude Code가 diff를 리뷰합니다.

### 흐름

```
Claude Code
 ├─ discuss-phase / plan-phase 로 PLAN.md 작성·승인
 ├─ PLAN.md의 @경로를 펼쳐 agy 프롬프트 준비 (context handoff)
 ├─ agy -p "<프롬프트>" --mode accept-edits ──► agy가 코드 작성·커밋
 └─ git diff 리뷰 → 빌드 확인 → STATE.md 갱신 → verify-work
```

### 준비물

- agy CLI가 설치되어 PATH에 있고 계정에 로그인되어 있어야 합니다. `agy --version`, `agy models`로 확인하세요.
- GSD(`.planning/` 디렉터리와 `/gsd:*` 명령)를 쓰는 프로젝트를 전제로 합니다.

### 설치

별도 설치는 없습니다. 위 "2. 설치"에서 `agy-execute.md`를 함께 복사하면 됩니다.

### 권한 허용 (선택)

agy 호출마다 승인 창이 뜨는 것을 없애려면 `.claude/settings.local.json`의 `permissions.allow`에 추가합니다.

```json
"Bash(agy *)"
```

이 규칙은 `--dangerously-skip-permissions`가 붙은 호출도 통과시킵니다. 막으려면 `permissions.deny`에 `"Bash(agy *--dangerously-skip-permissions*)"`를 함께 넣으세요.

### 프로젝트에 맞게 바꿀 곳

- `agy-execute.md`의 `<빌드 명령>`을 프로젝트의 컴파일 확인 명령으로 바꿉니다 (예: `dotnet build "<솔루션>.sln" --nologo -v quiet`, `npx tsc --noEmit`).
- 모델 ID는 jev-model-routing 표에서 오되, `agy models` 출력에 있는 값만 씁니다. 추론 강도는 ID 접미사(`-low`/`-medium`/`-high`)에 들어 있습니다.

### 사용 예시

- "agy로 실행해줘" → 승인된 PLAN.md를 agy에게 넘겨 구현합니다.
- "실행은 agy한테 넘겨" → 같은 동작입니다.
- "이건 네가 직접 고쳐줘" → 예외로 Claude Code가 직접 수정합니다.

### 주의

- agy는 GSD의 `@경로` 문법을 모릅니다. 스킬 0번 단계(context handoff)를 생략하면 참고 파일 내용이 전달되지 않습니다.
- `--dangerously-skip-permissions`는 사용자 확인 없이 쓰지 않습니다.
- 모델은 같은 스킬의 라우팅 결과(`SKILL.md`, `models.md`)가 정한 ID를 `--model`로 넘깁니다. `--model`을 생략하면 agy 기본 모델로 실행되어 티어와 어긋납니다.
