# 3. 데이터 흐름과 상태

## 조회 흐름
```mermaid
sequenceDiagram
  actor U as 사용자
  participant V as RecordsScreen
  participant P as AppStore
  participant A as DemoApi
  participant S as REST server
  U->>V: 진료기록 탭 선택
  V->>P: selectPage(1)
  P-->>V: loading + notifyListeners
  P->>A: getRecords(mode)
  A->>S: GET /records
  alt 200 + 데이터
    S-->>A: JSON 배열
    A-->>P: List<MedicalRecord>
    P-->>V: ready → 목록(또는 빈 상태)
  else 404 / timeout / JSON 오류
    S-->>A: 실패
    A-->>P: 예외
    P-->>V: error → 다시 시도
  end
```

## 일정 저장
```mermaid
flowchart LR
  F["Form 입력"] --> VALID{"검증"}
  VALID -->|실패| M["필드 오류 · 요청하지 않음"]
  VALID -->|통과| W["writing=true · 버튼 비활성"]
  W --> A["POST /plans<br/>또는 PATCH /plans/:id"]
  A --> B{"HTTP 응답"}
  B -->|2xx| S["서버 id와 모델로 목록 갱신"]
  S --> U["홈·복약 화면 동기화<br/>저장 완료 메시지"]
  B -->|오류| E["기존 목록 보존<br/>오류 안내 및 다시 조회"]
  U --> X["writing=false"]
  E --> X
```

삭제는 확인 대화상자 → DELETE → 성공 시 해당 id 제거. 오늘 일정 확인은 completedOn을 오늘 날짜 문자열로 PATCH. 날짜가 바뀌면 다음 날 다시 미확인으로 계산된다.

## 상태 표
| 상태 지점 | 값 | UI |
|---|---|---|
| S1 | selectedRecordId | 선택 카드 테두리 및 상세 |
| S2 | recordFilter 0–3 | 전체/진료/처방/비용 |
| S3 | expandedTerms, expandedRecords, showEnglish | 설명 펼침, 참고용 영어 |
| S4 | records.status, recordMode | idle/loading/ready/error, 빈 목록 별도 |
| S5 | plans.status, plans.items, writing | 저장 가능한 일정 목록, 입력 중/저장 중/실패 |
| S6 | completedOn, 현재 시각 | 오늘 확인 건수, 시간이 지난 미확인 일정 |

## REST API
| Method | URL | 역할 |
|---|---|---|
| GET | /records | 진료 목록 |
| GET | /emptyRecords | 실제 빈 목록 |
| GET | /intentionallyMissingRecords | 의도된 404 |
| GET | /glossary | 의료 용어 |
| GET | /medicines | 기존 가상 복약 정보 |
| GET/POST | /plans | 복약 일정 조회/추가 |
| PATCH/DELETE | /plans/:id | 일정 수정·오늘 확인/삭제 |

예시 POST: {"name":"예시 일정 A","time":"09:00","note":"가상 시연","completedOn":""}. 서버가 id를 반환하면 해당 레코드로 UI를 갱신한다.

## 입력 검증과 애니메이션
이름 공백 금지, 30자 이하; 시간 24시간제 HH:mm(00:00–23:59); 메모 100자 이하. 잘못된 값은 HTTP 이전에 차단한다. 200ms AnimatedContainer/AnimatedSize/AnimatedSwitcher로 선택/펼침/상태 변화를 알린다. MediaQuery.disableAnimationsOf에 따라 Duration.zero로 전환한다. 앱 안 알림은 15초마다 계산하며 백그라운드 푸시가 아니다.
