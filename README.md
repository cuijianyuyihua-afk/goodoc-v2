# 굿닥 v2 — 진료 기록·쉬운 의료 설명·복약 일정

GAI3008-01 응용모바일프로그래밍 · 2026-2 기말 프로젝트 (중간 프로젝트 개선판)

> 실제 굿닥 서비스와 무관한 독립 수업용 Flutter 프로토타입. 모든 병원, 진료, 처방, 비용, 일정은 가상 시연 데이터다. 실제 환자 정보나 처방을 입력하지 않는다. 의료 판단이나 복약 지시를 제공하지 않는다.

## 문제와 목표
진료가 끝난 사용자가 진료비·조제비·처방 정보를 다시 찾으면서 여러 메뉴를 오가는 순간을 한 화면에서 확인할 수 있게 바꾼다. 중간 발표 6쪽 고객 여정의 최저점(조제비 확인)을 근거로 삼았다. 쉬운 한국어와 참고용 영어, 가상 일정 관리까지 연결한다.

## 중간 → 기말
| 화면 | 기말 개선 |
|---|---|
| 홈 | 오늘 일정 확인 건수·미확인 알림, 실제 메뉴 이동 |
| 진료기록 | HTTP GET, Provider로 정상/빈/오류, 분류 및 선택 상태 관리 |
| 진료 상세 | 원문·처방·비용 통합 조회, 복약 일정 화면으로 연결 |
| 쉬운 의료 설명 | GET, 영어 표시 설정 및 용어 펼침 상태 유지, 200ms 애니메이션 |
| 복약 정보/일정 | GET/POST/PATCH/DELETE, 입력 검증, 추가·수정·삭제 및 날짜별 확인, 앱 안의 알림 |

## 실행
필수: Flutter stable, Node.js 22.12 이상(json-server 1.0.0-beta.15), Chrome. Python 3은 플랫폼 설정/HTTP 검증용.
중간 버전의 Android/iOS/macOS/Web 프로젝트를 그대로 포함했다.

**터미널 1** (프로젝트 루트):
```sh
cd mock_server
npm ci
npm start
```
브라우저에서 http://127.0.0.1:3000/records 확인. 정상적인 JSON 배열 3건이 보여야 한다.

**터미널 2** (프로젝트 루트):
```sh
flutter pub get
flutter run -d chrome --web-port=8080
```
두 터미널을 실행한 상태에서 앱 주소 http://127.0.0.1:8080 를 연다.

npm 설치가 어렵다면 동일 REST 경로를 제공하는 의존성 없는 자체 서버로 대체 가능:
```sh
cd mock_server
node server.mjs
```
두 서버를 동시에 실행하지 않는다.

## 실기기 실행 (Mac)
1. 스마트폰과 Mac을 같은 Wi-Fi에 연결한다. Mac 터미널에서 `ipconfig getifaddr en0` 로 LAN 주소를 확인한다.
2. json-server를 `npm start`로 시작한다(0.0.0.0:3000). 대체 서버는 `HOST=0.0.0.0 node server.mjs`로 실행한다.
3. 휴대폰 브라우저에서 `http://MAC_IP:3000/records`가 열리는지 확인한다. Mac 또는 폰의 네트워크 권한·Wi-Fi 격리를 확인한다. 운영 배포용 서버가 아니다.
4. Android: USB 디버깅 및 연결 허용. iPhone: Xcode, 개인 팀 서명, 개발자 모드, 기기 신뢰가 필요하다.
5. 명령:
```sh
flutter devices
flutter run -d DEVICE_ID --dart-define=API_BASE_URL=http://MAC_IP:3000
# Android 설치용 release APK (수업용 debug signing)
flutter build apk --release --dart-define=API_BASE_URL=http://MAC_IP:3000
```
실제 IP와 ID를 넣는다. 폰에서는 localhost가 폰 자체를 뜻한다. 앱이 동작하는 동안 Mac 서버를 켜 둔다.

## 기술 구조
- Flutter/Dart, Material 3, Navigator/BottomNavigationBar/NavigationRail
- Provider + ChangeNotifier(AppStore), 화면 공용 상태 S1–S4
- HTTP + async/await + timeout / try-catch-finally
- Form + TextFormField validator; 입력 오류와 중복 저장 방지
- json-server 또는 자체 REST 서버, JSON 영속화
- AnimatedContainer, AnimatedSize, AnimatedSwitcher + Reduce Motion 설정 반영
- 앱 내부 알림: 현재 시간이 지나고 아직 오늘 확인되지 않은 가상 일정. 15초마다 화면 갱신. OS 푸시, 백그라운드 알림, 의학적 판단은 구현하지 않음.

## 검증
```sh
flutter analyze --no-fatal-infos
flutter test
flutter build web
python3 scripts/test_server.py
# mock_server에서 npm ci 실행 후
python3 scripts/test_server.py --json-server
```
실제 실행 결과 및 남은 검증은 [docs/validation.md](docs/validation.md) 참조.
테스트 서버는 임시 DB만 수정하며 원본 db.json을 변경하지 않는다. Flutter 3.50에서 기존 수업용 Material import에 대한 deprecation info가 발생하지만 오류/경고는 없었다.

## 문서
- [기획 및 요구사항 대응](docs/requirements.md)
- [시스템 아키텍처](docs/architecture.md)
- [데이터 흐름 및 상태](docs/data_flow.md)
- [검증 결과 및 실기기 체크리스트](docs/validation.md)
- [AI 사용 기록](docs/prompt-log.md)
- [포트폴리오 초안](docs/portfolio.md)
- [발표 순서와 제출 체크리스트](docs/submission.md)
- [개발 작업 지침](AGENTS.md)

## 제약
실제 병원 검색/예약/로그인/결제, 실제 기록 수집, 실제 번역 API, Firebase, 백그라운드 알림을 사용하지 않는다. 서버 인증 없음, HTTP 허용 및 CORS는 수업용 로컬 시연 전용이다. 공용 인터넷에 노출 금지. 저장 타임아웃 시 서버에는 반영되었을 가능성이 있으니 목록을 다시 불러와 확인한다. 개인 건강 데이터를 입력하지 않는다.
