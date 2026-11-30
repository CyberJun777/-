#!/usr/bin/env bash
# TouchDesigner MCP 자동 세팅 (macOS)
# 실행: 터미널에서  bash setup-mac.sh
set -euo pipefail

# 1) Node.js 확인
if ! command -v node >/dev/null; then
  echo "[!] Node.js가 없습니다. https://nodejs.org 에서 24 LTS를 설치한 뒤 다시 실행하세요."; exit 1
fi
major=$(node -p 'process.versions.node.split(".")[0]')
minor=$(node -p 'process.versions.node.split(".")[1]')
if (( major % 2 == 1 || major < 22 || (major == 22 && minor < 18) )); then
  echo "[!] Node $(node -v) 는 지원되지 않습니다. 24 LTS를 설치하세요."; exit 1
else echo "[OK] Node $(node -v)"; fi

# 2) TouchDesigner 컴포넌트 다운로드
dest="$HOME/Documents/TouchDesigner-MCP"
mkdir -p "$dest"
zip="$(mktemp -d)/touchdesigner-mcp-td.zip"
curl -fL -o "$zip" "https://github.com/8beeeaaat/touchdesigner-mcp/releases/latest/download/touchdesigner-mcp-td.zip"
unzip -oq "$zip" -d "$dest"
tox=$(find "$dest" -name "mcp_webserver_base.tox" | head -n1)
echo "[OK] TD 컴포넌트: $tox"

# 3) Claude Desktop 설정에 MCP 서버 추가 (기존 설정 유지 + 백업)
cfg="$HOME/Library/Application Support/Claude/claude_desktop_config.json"
mkdir -p "$(dirname "$cfg")"
[ -f "$cfg" ] && cp "$cfg" "$cfg.bak"
CFG="$cfg" node -e '
const fs=require("fs"); const p=process.env.CFG;
let j={}; try{ j=JSON.parse(fs.readFileSync(p,"utf8")); }catch{}
j.mcpServers=j.mcpServers||{};
j.mcpServers.touchdesigner={command:"npx",args:["-y","touchdesigner-mcp-server@latest"]};
fs.writeFileSync(p, JSON.stringify(j,null,2));'
echo "[OK] Claude Desktop 설정 완료: $cfg"

# 4) Claude Code(로컬)가 있으면 같이 등록
if command -v claude >/dev/null; then
  claude mcp add -s user touchdesigner -- npx -y touchdesigner-mcp-server@latest && echo "[OK] Claude Code에도 등록했습니다."
fi

cat <<MSG

남은 단계:
 1. TouchDesigner를 열고 아래 파일을 네트워크에 드래그하세요 (폴더 안에서 옮기지 마세요):
    $tox
 2. Alt+T(Textport)에서 에러가 없는지 확인 후 프로젝트 저장
 3. Claude Desktop 완전히 종료(Cmd+Q) 후 재시작
MSG
