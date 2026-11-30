# TouchDesigner MCP 자동 세팅 (Windows)
# 실행: PowerShell에서  powershell -ExecutionPolicy Bypass -File .\setup-windows.ps1
$ErrorActionPreference = "Stop"

# 1) Node.js 확인
try { $nodeVer = (node -v) } catch { $nodeVer = $null }
if (-not $nodeVer) {
  Write-Host "[!] Node.js가 없습니다. https://nodejs.org 에서 24 LTS를 설치한 뒤 다시 실행하세요." -ForegroundColor Red
  exit 1
}
$parts = $nodeVer.TrimStart('v').Split('.')
$major = [int]$parts[0]; $minor = [int]$parts[1]
if ($major % 2 -eq 1 -or $major -lt 22 -or ($major -eq 22 -and $minor -lt 18)) {
  Write-Host "[!] Node $nodeVer 는 지원되지 않습니다. 24 LTS를 설치하세요." -ForegroundColor Yellow
  exit 1
} else { Write-Host "[OK] Node $nodeVer" -ForegroundColor Green }

# 2) TouchDesigner 컴포넌트 다운로드
$dest = Join-Path $HOME "Documents\TouchDesigner-MCP"
New-Item -ItemType Directory -Force -Path $dest | Out-Null
$zip = Join-Path $env:TEMP "touchdesigner-mcp-td.zip"
$url = "https://github.com/8beeeaaat/touchdesigner-mcp/releases/latest/download/touchdesigner-mcp-td.zip"
Write-Host "다운로드 중: $url"
Invoke-WebRequest -Uri $url -OutFile $zip
Expand-Archive -Path $zip -DestinationPath $dest -Force
$tox = Get-ChildItem -Path $dest -Recurse -Filter "mcp_webserver_base.tox" | Select-Object -First 1
Write-Host "[OK] TD 컴포넌트: $($tox.FullName)" -ForegroundColor Green

# 3) Claude Desktop 설정에 MCP 서버 추가 (기존 설정 유지 + 백업)
$cfgDir = Join-Path $env:APPDATA "Claude"
$cfg = Join-Path $cfgDir "claude_desktop_config.json"
New-Item -ItemType Directory -Force -Path $cfgDir | Out-Null
if (Test-Path $cfg) {
  Copy-Item $cfg "$cfg.bak" -Force
  $json = Get-Content $cfg -Raw | ConvertFrom-Json
} else { $json = [pscustomobject]@{} }
if (-not $json.PSObject.Properties['mcpServers']) {
  $json | Add-Member -NotePropertyName mcpServers -NotePropertyValue ([pscustomobject]@{})
}
$server = [pscustomobject]@{ command = "npx"; args = @("-y", "touchdesigner-mcp-server@latest") }
$json.mcpServers | Add-Member -NotePropertyName touchdesigner -NotePropertyValue $server -Force
$json | ConvertTo-Json -Depth 10 | Set-Content -Path $cfg -Encoding UTF8
Write-Host "[OK] Claude Desktop 설정 완료: $cfg" -ForegroundColor Green

# 4) Claude Code(로컬)가 있으면 같이 등록
if (Get-Command claude -ErrorAction SilentlyContinue) {
  claude mcp add -s user touchdesigner -- npx -y touchdesigner-mcp-server@latest
  Write-Host "[OK] Claude Code에도 등록했습니다." -ForegroundColor Green
}

Write-Host ""
Write-Host "남은 단계:" -ForegroundColor Cyan
Write-Host " 1. TouchDesigner를 열고 아래 파일을 네트워크에 드래그하세요 (폴더 안에서 옮기지 마세요):"
Write-Host "    $($tox.FullName)"
Write-Host " 2. Alt+T(Textport)에서 에러가 없는지 확인 후 프로젝트 저장"
Write-Host " 3. Claude Desktop 완전히 종료 후 재시작"
