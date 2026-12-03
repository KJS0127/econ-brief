# 이 PC의 작업 스케줄러가 GitHub에 "지금 실행" 요청을 보냄 (GitHub 예약 실행이 빠지는 날 대비)
# 토큰은 쓰지 않고 이 PC에 로그인된 GitHub CLI(gh)를 그대로 사용.
#   -Mode indicators : 지표만 갱신. 05시 이후인데 오늘 브리핑이 없으면 collect.mjs가 알아서 전체 수집으로 바꿈
#   -Commit false    : 장중 갱신은 저장소에 기록하지 않음 (전체 수집으로 바뀐 실행은 워크플로가 알아서 기록)
param(
  [ValidateSet('full', 'indicators')][string]$Mode = 'indicators',
  [ValidateSet('true', 'false')][string]$Commit = 'false'
)

$gh = 'C:\Program Files\GitHub CLI\gh.exe'
$logDir = Join-Path $env:LOCALAPPDATA 'econ-brief'
New-Item -ItemType Directory -Force $logDir | Out-Null
$log = Join-Path $logDir 'trigger.log'

function Write-Log([string]$msg) {
  Add-Content -Path $log -Encoding utf8 -Value ("{0}  {1}" -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $msg)
}

# 로그가 너무 커지지 않게 최근 500줄만 유지
if ((Test-Path $log) -and (Get-Item $log).Length -gt 200KB) {
  $tail = Get-Content $log -Tail 500 -Encoding utf8
  Set-Content -Path $log -Value $tail -Encoding utf8
}

for ($i = 1; $i -le 3; $i++) {
  $out = & $gh workflow run daily.yml -R KJS0127/econ-brief -f "mode=$Mode" -f "commit=$Commit" 2>&1 | Out-String
  if ($LASTEXITCODE -eq 0) {
    Write-Log "OK   mode=$Mode commit=$Commit"
    exit 0
  }
  Write-Log ("FAIL try $i mode=$Mode : " + $out.Trim())
  Start-Sleep -Seconds 60
}
exit 1
