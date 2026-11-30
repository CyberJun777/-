# TouchDesigner × Claude MCP 미디어 아트

Claude가 MCP로 TouchDesigner를 직접 조작해서 미디어 아트를 만드는 작업 공간입니다.

## 세팅 (TouchDesigner가 설치된 PC에서 1회)
준비물: TouchDesigner, Node.js 24 LTS(또는 22.18+, 홀수 버전 불가), Claude Desktop(또는 로컬 Claude Code)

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

## 이 저장소에서 Claude Code로 작업하기
TouchDesigner가 있는 PC에서 이 저장소를 clone한 뒤 폴더에서 `claude`를 실행하면 `.mcp.json`의 `touchdesigner` 서버가 자동으로 잡힙니다(처음에 승인 한 번).
- `CLAUDE.md`: Claude가 따르는 작업 규칙 (작품은 `/project1/<이름>`에, 결과는 `out1` 캡처로 확인 등)
- `PROMPTS.md`: 바로 써볼 수 있는 프롬프트 예시
- `scripts/`: 네트워크를 재현하는 TD 파이썬 스크립트 저장소

> 클라우드(claude.ai/code) 세션은 내 PC의 TouchDesigner(127.0.0.1)에 닿을 수 없습니다. TD 조작은 반드시 TD가 설치된 PC의 Claude Desktop / Claude Code에서 하세요.

## 문제 해결
- `ECONNREFUSED`: TD가 꺼져 있거나 `mcp_webserver_base`가 없음 / WebServer DAT가 Active가 아님
- 버전 불일치 경고: 기존 `mcp_webserver_base` 삭제 → 스크립트 재실행으로 새 zip 받기 → 새 .tox 임포트 → TD와 Claude 재시작
- Claude에 서버가 안 보임: Claude Desktop 완전 종료 후 재시작, 설정 파일 JSON 문법 확인
