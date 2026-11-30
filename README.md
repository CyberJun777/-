# TouchDesigner × Claude MCP 미디어 아트

Claude가 MCP로 TouchDesigner를 직접 조작해서 미디어 아트를 만드는 작업 공간입니다.

## 세팅 (TouchDesigner가 설치된 PC에서 1회)
준비물: TouchDesigner, Node.js 24 LTS, Claude Desktop(또는 로컬 Claude Code)

- Windows: `powershell -ExecutionPolicy Bypass -File .\setup-windows.ps1`
- macOS: `bash setup-mac.sh`

스크립트가 하는 일:
1. Node.js 버전 확인
2. `touchdesigner-mcp-td.zip`(TD 컴포넌트) 최신 릴리스를 `~/Documents/TouchDesigner-MCP`에 다운로드
3. Claude Desktop 설정에 `touchdesigner` MCP 서버 추가 (기존 설정은 `.bak`으로 백업)
4. 로컬 Claude Code가 있으면 거기에도 등록

그 다음 직접 할 일:
1. TouchDesigner에서 `mcp_webserver_base.tox`를 네트워크에 드래그 (압축 푼 폴더 구조는 그대로 둘 것)
2. `Alt+T` Textport에서 에러 확인 후 프로젝트 저장
3. Claude 재시작 → "TouchDesigner 서버 정보 알려줘"로 연결 확인

기본 연결: `http://127.0.0.1:9981` (포트를 바꿨다면 args에 `--port=<번호>` 추가)
