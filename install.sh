#!/usr/bin/env bash
# My-Claude-Skills 설치/업데이트 스크립트 (macOS, Linux, Windows Git Bash)
# 레포의 skills/<이름>/ 안의 파일을 ~/.claude/skills/<이름>/ (와 ~/.codex/skills/<이름>/)에 복사한다.
# USAGE.md는 사람용 문서라 복사하지 않는다.
set -euo pipefail

usage() {
  cat <<'USAGE'
사용법: ./install.sh [옵션]
  --pull           복사 전에 git pull --ff-only 로 최신 내용을 받는다
  --target <값>    claude | codex | both (기본: both, 해당 폴더가 있으면 만들고 복사)
  --dry-run        실제로 복사하지 않고 무엇을 할지 출력만 한다
  --clean-legacy   예전에 따로 설치됐던 agy-execute 스킬 폴더를 삭제한다(삭제 전 확인)
  -h, --help       도움말
USAGE
}

PULL=0; TARGET=both; DRY=0; CLEAN=0
while [ $# -gt 0 ]; do
  case "$1" in
    --pull) PULL=1 ;;
    --target) TARGET="${2:-}"; shift ;;
    --dry-run) DRY=1 ;;
    --clean-legacy) CLEAN=1 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "알 수 없는 옵션: $1" >&2; usage >&2; exit 2 ;;
  esac
  shift
done
case "$TARGET" in claude|codex|both) ;; *) echo "--target 은 claude|codex|both 중 하나여야 합니다." >&2; exit 2 ;; esac

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
run() { if [ "$DRY" = 1 ]; then echo "[dry-run] $*"; else "$@"; fi; }

if [ "$PULL" = 1 ]; then
  echo "== git pull --ff-only"
  run git -C "$REPO" pull --ff-only
fi

dests=()
[ "$TARGET" != codex ] && dests+=("$HOME/.claude/skills")
[ "$TARGET" != claude ] && dests+=("$HOME/.codex/skills")

copied=0
for dest in "${dests[@]}"; do
  echo "== 대상: $dest"
  for dir in "$REPO"/skills/*/; do
    name="$(basename "$dir")"
    [ -f "$dir/SKILL.md" ] || { echo "  건너뜀(SKILL.md 없음): $name"; continue; }
    run mkdir -p "$dest/$name"
    for f in "$dir"*; do
      [ -f "$f" ] || continue
      base="$(basename "$f")"
      [ "$base" = "USAGE.md" ] && continue
      run cp "$f" "$dest/$name/$base"
      copied=$((copied+1))
    done
    echo "  설치: $name"
  done
  if [ -d "$dest/agy-execute" ]; then
    if [ "$CLEAN" = 1 ]; then
      read -r -p "  예전 스킬 폴더 $dest/agy-execute 를 삭제할까요? [y/N] " ans
      if [ "$ans" = "y" ] || [ "$ans" = "Y" ]; then run rm -rf "$dest/agy-execute"; echo "  삭제: agy-execute"; fi
    else
      echo "  주의: $dest/agy-execute 가 남아 있습니다. agy 실행 절차는 이제 jev-model-routing/agy-execute.md 로 통합됐습니다."
      echo "        중복 트리거를 피하려면 --clean-legacy 로 삭제하세요."
    fi
  fi
done
echo "완료: 파일 ${copied}개 복사$( [ "$DRY" = 1 ] && echo ' (dry-run, 실제 변경 없음)')"
echo "다음: model-roster-update 로 models.md 의 미검증(no) 항목을 agy models / codex 출력으로 확인하세요."
