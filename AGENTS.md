# AGENTS.md
## 프로젝트
- GAI3008-01 굿닥 v2 독립 프로토타입, 원본 중간 프로젝트와 분리하여 기말 개발.
- 실제 병원/사용자/처방과 연동하지 않는다. 테스트는 가상 데이터만 사용.
- Flutter, Dart, Provider, JSON REST 서버를 유지. Firebase를 사용하지 않는다.
## 코드 규칙
- 화면 UI는 lib/screens/, 공유 상태는 lib/providers/, API는 lib/services/, 모델 및 검증 규칙은 lib/models/.
- 위젯은 BuildContext.read/watch로 상태를 읽고, API 변경은 AppStore를 통해 수행.
- HTTP 오류/timeout/빈 목록 처리, 저장 버튼 중복 입력 방지, 오류 시 데이터를 성공으로 표시하지 않기.
- 의미 있는 상태 변화만 200ms 애니메이션. Reduce Motion 설정 반영. 작은 화면과 키보드 노출 확인.
- 수업용 로컬 HTTP 예외만 허용; 실제 환자 정보, 토큰, API 키, 실서비스 자격증명을 저장하지 않는다.
## 검증 및 제출
- flutter pub get → flutter analyze --no-fatal-infos → flutter test → flutter build web → 실기기 검증.
- python3 scripts/test_server.py 및 --json-server 실행. 원본 DB가 변경되지 않는 임시 테스트.
- 실행하지 않은 결과는 docs/validation.md에 미검증으로 남긴다.
- 실제 사용한 AI 요청/결과만 docs/prompt-log.md에 기록, 학생은 본인 이해 및 판단을 보완한다.
- 본인 이름으로 실제 작업/검증 커밋을 남긴다. 성공적으로 빌드한 최종 커밋에만 v2.0 태그를 만든다.
