# 4. 검증 기록 (2026-12-18)

## 실행 환경
- 개발 검증: Linux, Flutter stable 3.50.3 / Dart 3.14.3, Node.js 24.24.0.
- 원본 zip은 변경하지 않고 별도 복제본에서 개발했다. 실제 개인 환자 데이터 없음.
- Android/iOS 실기기는 학생의 Mac 및 폰에서 검증해야 한다. 아래 자동화 결과는 실기기 검증이 아니다.

## 서버 검증 (실제 실행)
임시 DB 복사본에 대해 **json-server 1.0.0-beta.15와 자체 REST 서버** 각각 실행했다.
| 검증 | 요청 | 결과 |
|---|---|---|
| 진료 조회 | GET /records | HTTP 200, 3건 |
| 빈 목록 | GET /emptyRecords | HTTP 200, [] |
| 용어 | GET /glossary | HTTP 200, 3건 |
| 복약 정보 | GET /medicines | HTTP 200, 2건 |
| 고의 오류 | GET /intentionallyMissingRecords | HTTP 404 |
| 복약 일정 조회 | GET /plans | HTTP 200 |
| 새 일정 | POST /plans | HTTP 201, 서버 id |
| 상세 조회 | GET /plans/:id | HTTP 200 |
| 수정/완료 | PATCH /plans/:id | HTTP 200, 시간과 완료 날짜가 DB 파일에 기록됨 |
| 삭제 | DELETE /plans/:id | json-server HTTP 200 / 자체 서버 HTTP 204 |
| 삭제 후 조회 | GET /plans/:id | HTTP 404 |
| 파일 검증 | GET /plans 및 임시 DB 확인 | 최초 목록 복원 확인 |
| 서버 입력 검증 | 자체 서버 POST /plans (빈 이름·잘못된 시간) | HTTP 400 |

json-server는 자체 서버의 추가 검증 규칙을 제공하지 않으므로 Flutter Form에서 입력 검증한다.
재현: `python3 scripts/test_server.py`, `python3 scripts/test_server.py --json-server` (npm ci 후). 원본 DB는 변경하지 않는다.

## Flutter 검증
- Dart 정적 분석: **오류 0, 경고 0, 정보 9건** (기존 Material import deprecation 8건, 중괄호 스타일 1건). 수업에서 사용한 Material API를 유지하였다. 정보 메시지를 숨기지 않고 로그에 보존한다.
- Flutter 자동화 테스트: **총 6건 PASS** — 입력 검증 및 날짜별 확인, GET 정상/빈/오류/재시도, 응답 경합 방지, POST/PATCH/DELETE 및 실패 시 목록 보존, 홈/유효성 검사 UI, 390×844 논리 픽셀 화면에서 기록 상세/빈/오류/재시도/영어 전환/화면 상태 유지/복약 목록 확인.
- 첫 모바일 크기 UI 테스트에서 색 배경이 ListTile ink 효과를 가리는 디버그 assertion을 발견하고 투명 Material을 추가하여 수정했다. 최종 테스트 통과.
- 브라우저 직접 렌더링: **미검증**. 개발 환경의 Chromium 실행 파일이 없고 추가 브라우저 다운로드도 403으로 실패했다. 자동화 위젯 테스트와 Web 빌드는 브라우저 직접 확인을 대체하지 않는다.

## 학생 실기기 검증표 (아직 미검증)
| 확인할 내용 | 실제 결과 | 증거 경로 |
|---|---|---|
| Android/iPhone 서버 접속 및 설치 | 미검증 | |
| 홈/진료 상세 화면 | 미검증 | |
| 정상/빈/오류 및 다시 시도 | 미검증 | |
| 일정 이름·시간 잘못 입력 | 미검증 | |
| 일정 생성/수정/완료/삭제 후 새로고침·재실행 | 미검증 | |
| 앱 내부 시간이 지난 일정 알림 | 미검증 | |
| 동작 줄이기 적용 및 작은 화면/큰 글꼴 | 미검증 | |
| profile 성능 및 release 설치 | 미검증 | |

실제 스크린샷·영상, 기종, 날짜와 빌드 커밋을 직접 첨부한다. 교차 리뷰 또는 사용자 판정/Issue는 실제 진행한 경우에만 기록한다. 성공 빌드 후 v2.0 태그를 붙인다.

## Web 빌드
2026-12-18 최종 수정 후 `flutter build web --no-pub --no-web-resources-cdn` **성공** (Wasm dry run 성공, JS release 번들 생성). Flutter 3.50.3 / Dart 3.14.3. 로그: [evidence/web-build.txt](evidence/web-build.txt). 실제 폰 또는 브라우저 직접 렌더링을 검증한 결과는 아님.

Web 미리보기 번들에서 로컬 HTTP smoke test: index.html, main.dart.js, CanvasKit wasm, GET /plans 각각 200. 브라우저 렌더링은 미검증.
