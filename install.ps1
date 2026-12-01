# My-Claude-Skills 설치/업데이트 스크립트 (Windows PowerShell)
# 레포의 skills\<이름>\ 안의 파일을 ~\.claude\skills\<이름>\ (와 ~\.codex\skills\<이름>\)에 복사한다.
# USAGE.md는 사람용 문서라 복사하지 않는다.
param(
  [switch]$Pull,                                   # 복사 전에 git pull --ff-only
  [ValidateSet('claude','codex','both')][string]$Target = 'both',
  [switch]$DryRun,                                 # 출력만 하고 변경하지 않음
  [switch]$CleanLegacy                             # 예전 agy-execute 스킬 폴더 삭제(확인 후)
)
$ErrorActionPreference = 'Stop'
$Repo = Split-Path -Parent $MyInvocation.MyCommand.Path

if ($Pull) {
  Write-Host '== git pull --ff-only'
  if ($DryRun) { Write-Host '[dry-run] git pull --ff-only' } else { git -C $Repo pull --ff-only }
}

$dests = @()
if ($Target -ne 'codex')  { $dests += (Join-Path $HOME '.claude\skills') }
if ($Target -ne 'claude') { $dests += (Join-Path $HOME '.codex\skills') }

$copied = 0
foreach ($dest in $dests) {
  Write-Host "== 대상: $dest"
  foreach ($dir in Get-ChildItem -Directory (Join-Path $Repo 'skills')) {
    if (-not (Test-Path (Join-Path $dir.FullName 'SKILL.md'))) { Write-Host "  건너뜀(SKILL.md 없음): $($dir.Name)"; continue }
    $out = Join-Path $dest $dir.Name
    if (-not $DryRun) { New-Item -ItemType Directory -Force -Path $out | Out-Null }
    foreach ($f in Get-ChildItem -File $dir.FullName) {
      if ($f.Name -eq 'USAGE.md') { continue }
      if ($DryRun) { Write-Host "[dry-run] copy $($f.FullName) -> $out" }
      else { Copy-Item $f.FullName (Join-Path $out $f.Name) -Force }
      $copied++
    }
    Write-Host "  설치: $($dir.Name)"
  }
  $legacy = Join-Path $dest 'agy-execute'
  if (Test-Path $legacy) {
    if ($CleanLegacy) {
      $ans = Read-Host "  예전 스킬 폴더 $legacy 를 삭제할까요? [y/N]"
      if ($ans -match '^[yY]$') { if (-not $DryRun) { Remove-Item -Recurse -Force $legacy }; Write-Host '  삭제: agy-execute' }
    } else {
      Write-Host "  주의: $legacy 가 남아 있습니다. agy 실행 절차는 이제 jev-model-routing\agy-execute.md 로 통합됐습니다."
      Write-Host '        중복 트리거를 피하려면 -CleanLegacy 로 삭제하세요.'
    }
  }
}
Write-Host ("완료: 파일 {0}개 복사{1}" -f $copied, $(if ($DryRun) { ' (dry-run, 실제 변경 없음)' } else { '' }))
Write-Host '다음: model-roster-update 로 models.md 의 미검증(no) 항목을 agy models / codex 출력으로 확인하세요.'
