# My Claude Skills

개인 개발 환경에서 쓰는 Claude Code · Codex CLI 전역 스킬 모음입니다. 여러 디바이스에서 같은 스킬을 쓰려고 정리해 둡니다.

## 스킬 목록

| 스킬 | 한 줄 설명 | 문서 |
|---|---|---|
| `jev-model-routing` | 에이전트·plan·task를 어떤 모델(Claude / GPT / Gemini 4 Carbon/Neon/Hydrogen)에 맡길지 Jev 분류로 정하고, agy 채널의 구현은 agy-execute.md 절차로 위임한다 | [USAGE.md](skills/jev-model-routing/USAGE.md) |
| `phase-session-dispatch` | GSD 매니저가 승인한 phase마다 세션을 포크하고, 각 세션이 jev-model-routing으로 모델을 배정하며 진행하게 한다 | [USAGE.md](skills/phase-session-dispatch/USAGE.md) |
| `model-roster-update` | jev-model-routing의 모델 목록(models.md)을 CLI 출력·공식 문서로 대조해 최신화안을 만든다. 사용자 PC에서 요청할 때만 실행 | [USAGE.md](skills/model-roster-update/USAGE.md) |

## 설치 방법 (공통)

각 스킬 폴더의 `SKILL.md`를 아래 위치에 복사합니다.

- Claude Code: `~/.claude/skills/<스킬 이름>/SKILL.md`
- Codex CLI: `~/.codex/skills/<스킬 이름>/SKILL.md`

예시 (`jev-model-routing`):

```bash
mkdir -p ~/.claude/skills/jev-model-routing
cp skills/jev-model-routing/SKILL.md ~/.claude/skills/jev-model-routing/SKILL.md
```

## 폴더 구조

```text
skills/
└── <스킬 이름>/
    ├── SKILL.md   # 스킬 본문 (에이전트가 읽는 파일)
    └── USAGE.md   # 사람을 위한 사용 설명서
```

`SKILL.md`는 프런트매터(`name`, `description`)로 시작해야 Claude Code와 Codex가 스킬로 인식합니다.

## 설치와 업데이트

```bash
./install.sh --pull      # 최신 내용을 받고 ~/.claude/skills, ~/.codex/skills 에 복사
```

Windows PowerShell은 `.\install.ps1 -Pull`. 옵션(`--dry-run`, `--target`, `--clean-legacy`)은 [jev-model-routing/USAGE.md](skills/jev-model-routing/USAGE.md)의 "2. 설치"를 참고하세요. 모델 목록 최신화는 `model-roster-update`가 맡습니다.
