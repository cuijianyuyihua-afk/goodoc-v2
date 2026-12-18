# 2. 시스템 아키텍처

## 전체 구조 — 화면에서 데이터 저장까지

```mermaid
flowchart TD
  U["사용자 · Flutter 앱"] --> UI["홈 / 기록 / 상세 / 의료설명 / 복약"]
  UI -->|"read / watch, 이벤트"| P["Provider: AppStore (ChangeNotifier)"]
  P -->|"상태 변경 notifyListeners()"| UI
  P -->|"await"| API["DemoApi / HTTP client"]
  API -->|"GET / POST / PATCH / DELETE"| R["json-server :3000 (또는 자체 REST 서버)"]
  R -->|"JSON 읽기 / 쓰기"| DB[("db.json<br/>records, glossary, medicines, plans")]
  DB --> R
  R -->|"HTTP 상태 + JSON 응답"| API
  API -->|"모델 변환 / 예외"| P
```

| 계층 | 파일 | 책임 |
|---|---|---|
| UI | lib/main.dart, lib/screens/ | 화면 이동, 폼, 목록, 상태별 피드백 |
| 상태 | lib/providers/app_store.dart | 페이지/필터/선택, 조회 상태, 수정 중 상태, 서버 응답 후 목록 반영 |
| 모델 | lib/models/demo_models.dart | MedicalRecord, MedicalTerm, MedicineInfo, MedicationPlan, 입력 검증 |
| API | lib/services/demo_api.dart | 경로, HTTP 요청, 상태 코드 검사, 8초 timeout, UTF-8 JSON 변환 |
| 서버 | mock_server/package.json, server.mjs | json-server 기본 또는 자체 REST 대체 |
| DB | mock_server/db.json | 수업용 가상 데이터, plans 저장 |

## 화면 흐름

```mermaid
flowchart LR
  A["A 홈"] --> B["B 진료기록"]
  B --> C["C 진료 상세"]
  C --> E["E 복약 관리"]
  A --> D["D 쉬운 의료 설명"]
  A --> E
  C --> B
  D --> A
  E --> A
```

모든 주요 탭은 하단 내비게이션(좁은 화면) 또는 내비게이션 레일(넓은 화면)을 통해 직접 이동 가능하다. 넓은 화면은 기록과 상세를 동시에 보인다. 일정 추가·수정은 같은 복약 화면의 다이얼로그다.

## 코드 연결 및 설계 이유
UI가 서버 응답을 각자 기억하지 않게 AppStore를 단일 진실 공급원으로 사용한다. 조회별 독립 QueryState로 오류가 다른 기능에 전파되지 않으며, 요청 세대 번호로 이전 응답이 새 필터 응답을 덮어쓰는 문제를 방지한다. 변경 성공 후 서버가 응답한 id와 레코드를 목록에 반영한다. 비정상 응답은 성공으로 표시하지 않는다.
