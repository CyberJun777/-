# TouchDesigner 미디어 아트 작업 규칙

이 저장소에서 Claude는 `touchdesigner` MCP 서버(touchdesigner-mcp-server)로 사용자의 로컬 TouchDesigner를 조작한다.
연결: TD 안의 `mcp_webserver_base` (WebServer DAT, 기본 `http://127.0.0.1:9981`).

## 작업 순서
1. 시작할 때 `get_td_info`로 연결/버전 확인. 실패하면 TD 실행 여부, `mcp_webserver_base` 존재, 포트 9981을 안내하고 멈춘다.
2. 만들기 전에 `get_td_nodes`로 `/project1` 구조를 확인한다. 기존 노드를 덮어쓰거나 지우지 않는다(지우기 전에 사용자에게 묻기).
3. 새 작품은 `/project1/<작품이름>` Base COMP 안에 만든다. `mcp_webserver_base`는 절대 건드리지 않는다.
4. 노드를 만들고 연결한 뒤 `get_td_node_errors`로 에러를 확인한다.
5. 결과는 마지막 TOP(이름 `out1`)을 `get_top_image`로 캡처해 직접 보고 다듬는다.
6. 큰 구조는 `execute_python_script`로 한 번에 만들되, 스크립트는 `scripts/`에 저장해 재현 가능하게 한다.

## 미디어 아트 기본값
- 해상도 1920x1080, 60fps. 피드백 루프는 Feedback TOP + Level/Transform으로 감쇠를 둔다.
- 반응형 소스: Audio Device In CHOP(사운드), Video Device In TOP(카메라), Mouse In CHOP.
- 파라미터 애니메이션은 `absTime.seconds` 표현식이나 LFO CHOP을 쓴다.
- 무거운 연산(고해상도 GLSL, 파티클 수) 은 낮게 시작해서 성능을 본 뒤 올린다.
