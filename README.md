# 🌤 오늘의 공기 (Today's Air)

> 우리 동네 실시간 대기질을 확인하고, 나만의 공기 상태를 기록하는 웹 애플리케이션

- **배포 링크:** https://huiarchive.github.io/today_air/
- **GitHub 저장소:** https://github.com/huiarchive/today_air

---

## 1. 프로젝트 소개

### 프로젝트 주제

한국환경공단 에어코리아의 공공데이터 API를 활용하여 전국 시도별 실시간 대기질 정보를 조회하고, 사용자의 생활 패턴에 맞춰 대기질을 관리할 수 있는 웹 애플리케이션입니다.

### 선정 API

**한국환경공단_에어코리아_대기오염정보**

- API 기능: `getCtprvnRltmMesureDnsty`
- 조회 정보: 시도별 실시간 측정소 대기오염 정보
- 제공 데이터: PM10, PM2.5, 오존, 이산화질소, 일산화탄소, 아황산가스, 통합대기환경지수 등

### 기획 의도

매일 아침 "오늘 마스크를 써야 할까?" 고민하는 사용자에게 우리 동네의 실시간 대기질 정보를 직관적으로 제공하고자 기획했습니다.

토스 스타일의 간결한 카드 UI를 통해 복잡한 대기오염 수치를 쉽게 이해할 수 있도록 구성했으며, 대기질 등급에 따른 행동 추천 문구도 제공합니다.

또한 Firebase를 활용해 즐겨찾는 측정소, 최근 조회 기록, 개인 컨디션 기록을 저장하여 **대기질 확인부터 판단, 기록까지 한곳에서 관리**할 수 있도록 구현했습니다.

---

## 2. 주요 기능

### 2-1. 회원 관리

Firebase Authentication과 Cloud Firestore를 활용한 사용자 인증 기능입니다.

- 이메일 및 비밀번호 기반 회원가입
- 사용자 이름 입력 및 프로필 저장
- 로그인 및 로그아웃
- `authStateChanges()`를 활용한 로그인 상태 자동 확인 및 화면 전환
- 이메일 형식, 비밀번호 길이, 중복 가입 등 인증 오류 메시지 처리

### 2-2. 대기질 조회 및 탐색

- 전국 17개 시도 선택
- 측정소 이름 키워드 검색
- 대기질 등급별 필터링
- 통합대기환경지수 기준 좋음순 / 나쁨순 정렬
- 측정소별 PM10, PM2.5 등 세부 대기오염 수치 조회
- 대기질 등급에 따른 색상 표시 및 행동 추천 문구 제공

### 2-3. 개인화 및 기록 관리

| 기능 | 설명 |
|---|---|
| 즐겨찾기 | 관심 있는 측정소 추가 및 삭제, 마이페이지에서 조회 |
| 실시간 비교 | 즐겨찾는 측정소의 최신 대기질 정보를 다시 조회하여 비교 |
| 컨디션 기록 | 별점(1~5점)과 한 줄 메모 작성 및 수정 |
| 최근 조회 | 상세 화면 진입 시 방문 이력을 자동 저장하고 최신순으로 조회 |
| 공유하기 | 현재 대기질 요약 정보를 클립보드에 복사 |
| 나만의 공기 브리핑 | 즐겨찾는 측정소를 실시간으로 비교하여 가장 대기질이 나쁜 지역을 요약하고 안내 |

### 2-4. 화면 구성

1. **로그인 / 회원가입**
   - 이메일 기반 사용자 인증 및 회원 관리

2. **홈 화면**
   - 시도 선택
   - 측정소 검색 및 등급 필터
   - 대기질 정렬 및 측정소별 정보 카드
   - 나만의 공기 브리핑

3. **상세 화면**
   - 측정소별 대기질 등급 및 세부 수치
   - 행동 추천 문구
   - 즐겨찾기 추가 및 삭제
   - 대기질 정보 공유
   - 개인 컨디션 기록
   - 최근 조회 이력 저장

4. **마이페이지**
   - 사용자 프로필
   - 즐겨찾는 측정소 및 실시간 대기질 비교
   - 최근 조회 기록
   - 나의 컨디션 기록
   - 로그아웃

---

## 3. 기술 스택

| 구분 | 기술 | 활용 |
|---|---|---|
| Frontend | Flutter 3.x / Dart | 웹 애플리케이션 개발 |
| UI | Material 3 | 카드형 UI 및 반응형 화면 구성 |
| Backend / BaaS | Firebase Authentication | 사용자 인증 |
| Database | Cloud Firestore | 사용자 정보 및 개인화 데이터 저장 |
| Open API | 에어코리아 대기오염정보 | 실시간 대기질 데이터 조회 |
| HTTP 통신 | HTTP 패키지 | REST API 요청 및 JSON 처리 |
| Deploy | GitHub Pages | 웹 애플리케이션 배포 |

### 디자인 방향

- 토스 스타일의 간결하고 직관적인 UI
- 메인 컬러: `#3182F6`
- 대기질 등급별 색상 구분
- 카드형 레이아웃을 통한 정보 가독성 향상

---

## 4. 프로젝트 구조

```text
today_air/
├── lib/
│   ├── main.dart
│   ├── models/
│   │   └── station.dart
│   ├── services/
│   │   ├── air_api.dart
│   │   └── user_store.dart
│   ├── screens/
│   │   ├── auth_screen.dart
│   │   ├── home_screen.dart
│   │   ├── detail_screen.dart
│   │   └── mypage_screen.dart
│   └── widgets/
│       └── air_gauge.dart
├── test/
├── web/
├── pubspec.yaml
├── pubspec.lock
└── README.md
```

### 주요 파일 설명

| 파일 | 역할 |
|---|---|
| `main.dart` | Firebase 초기화, 앱 테마 및 로그인 상태에 따른 화면 분기 |
| `models/station.dart` | 대기질 API 응답 모델 및 등급 정보 처리 |
| `services/air_api.dart` | 공공데이터 API 호출, CORS 프록시 폴백 및 측정소 재조회 |
| `services/user_store.dart` | Firestore 데이터 저장 및 조회 기능 |
| `screens/auth_screen.dart` | 로그인 및 회원가입 |
| `screens/home_screen.dart` | 대기질 목록, 검색, 필터 및 정렬 |
| `screens/detail_screen.dart` | 대기질 상세 정보, 즐겨찾기, 공유 및 컨디션 기록 |
| `screens/mypage_screen.dart` | 즐겨찾기 실시간 비교, 최근 조회 및 개인 기록 |
| `widgets/air_gauge.dart` | 대기질 시각화 UI |

---

## 5. Firestore 데이터 구조

```text
users/{uid}
├── email
├── name
├── createdAt
│
├── favorites/{stationId}
│   ├── sido
│   ├── stationName
│   ├── khaiGrade
│   ├── pm10
│   ├── pm25
│   └── createdAt
│
├── notes/{stationId}
│   ├── rating
│   ├── memo
│   └── updatedAt
│
└── visits/{stationId}
    ├── sido
    ├── stationName
    ├── khaiGrade
    ├── pm10
    ├── pm25
    └── updatedAt
```

---

## 6. 트러블슈팅

| 문제 상황 | 원인 | 해결 방법 |
|---|---|---|
| PowerShell에서 여러 폴더 생성 시 `ParameterBindingException` 발생 | PowerShell의 `mkdir` 명령어 인자 처리 방식 차이 | `mkdir lib\models, lib\services, lib\screens`처럼 쉼표로 구분 |
| Flutter 실행 시 `CardTheme` 타입 관련 컴파일 오류 | 최신 Flutter SDK에서 `ThemeData.cardTheme`의 타입 변경 | `CardTheme`을 `CardThemeData`로 변경 |
| `setState() callback argument returned a Future` 경고 | 화살표 함수에서 대입식의 반환값인 Future가 반환됨 | 블록 문법을 사용하여 콜백 반환값이 발생하지 않도록 수정 |
| 브라우저에서 API 호출 시 CORS 오류 | 공공데이터 API의 브라우저 교차 출처 요청 제한 | 직접 호출 실패 시 CORS 프록시를 이용하는 폴백 로직 구현 |
| HTTPS 배포 환경에서 API 호출 실패 | HTTP 요청으로 인한 Mixed Content 차단 | API 요청 주소를 HTTPS로 변경 |
| 공공데이터 API 인증키 오류 | 인코딩 키 사용 및 중복 인코딩 문제 | 일반 인증키(Decoding)를 사용하고 `Uri.replace(queryParameters:)`로 요청 파라미터 처리 |
| 일부 측정소의 수치가 `-`로 표시됨 | 측정소 점검 또는 통신 장애로 API에서 유효하지 않은 값 반환 | 숫자 변환 전에 `-` 여부를 확인하고 `null` 처리 |
| 배포 후 로그인 시 `auth/unauthorized-domain` 발생 | Firebase Authentication에 배포 도메인이 등록되지 않음 | Firebase Authentication의 승인된 도메인에 `github.io` 추가 |
| GitHub Pages 배포 후 빈 화면 표시 | Flutter Web의 기본 경로와 실제 배포 경로 불일치 | 빌드 시 `--base-href /today_air/` 지정 |
| 즐겨찾기 브리핑이 검색창 입력 때마다 API 재호출 | `build()` 과정에서 `FutureBuilder`에 전달할 Future가 반복 생성됨 | 즐겨찾기 목록이 실제로 변경된 경우에만 재조회하도록 로직 분리 |

---

## 7. 프로젝트 회고

### 배운 점

- Flutter SDK 버전에 따라 기존 코드의 API와 클래스 타입이 변경될 수 있음을 경험했습니다. AI가 생성한 코드도 그대로 사용하는 것이 아니라 컴파일 오류를 직접 확인하고 수정하는 과정이 중요하다는 것을 배웠습니다.
- `setState()` 콜백의 반환값과 비동기 처리 방식의 차이를 이해하고, 적절한 블록 문법을 활용하는 방법을 익혔습니다.
- 공공데이터 API를 웹에서 직접 호출할 때 발생하는 CORS 문제를 경험하고, 프록시 폴백을 적용하여 예외 상황에 대응하는 방법을 익혔습니다.
- Firebase Authentication과 Cloud Firestore를 연동하면서 사용자 인증부터 데이터 저장, 조회까지의 흐름을 구현했습니다.
- Firestore의 `snapshots()` 스트림을 활용해 데이터 변경 사항이 화면에 실시간으로 반영되는 구조를 경험했습니다.
- 단순한 대기질 목록 조회에서 출발하여 즐겨찾기 실시간 비교와 개인화 브리핑 기능으로 확장하면서, 데이터를 단순히 저장하는 것과 최신 상태로 다시 확인해 제공하는 것의 사용자 경험 차이를 이해했습니다.

### 프로젝트를 통해 얻은 경험

이번 프로젝트에서는 공공데이터 API 연동, Firebase 인증 및 데이터베이스 활용, 비동기 데이터 처리, 웹 배포까지 하나의 서비스로 연결하는 경험을 할 수 있었습니다.

기능 구현뿐 아니라 실제 사용자가 정보를 쉽게 이해하고 활용할 수 있는 화면과 데이터 흐름을 고민하며, 웹 애플리케이션 개발 전반에 대한 이해를 넓힐 수 있었습니다.

---

## 8. 실행 화면

| 로그인 / 회원가입 | 메인 화면 |
|---|---|---|
| <img width="1280" height="764" alt="스크린샷 2026-12-18 160229" src="https://github.com/user-attachments/assets/0ecdc0fd-223d-425b-89b3-ee30f5f824a0" /> | <img width="1280" height="760" alt="스크린샷 2026-12-18 160236" src="https://github.com/user-attachments/assets/abdf3880-1e43-4918-aded-75f57b6cffda" /> | <img width="1280" height="764" alt="스크린샷 2026-12-18 155843" src="https://github.com/user-attachments/assets/a4c892ea-2876-4eb2-ba1b-9008f88c67ae" />


| 상세 화면 | 마이페이지 |
|---|---|
| <img width="1280" height="763" alt="스크린샷 2026-12-18 160126" src="https://github.com/user-attachments/assets/e1a8bf52-921f-42ae-879b-1e613c9617c5" />
 | <img width="1280" height="762" alt="스크린샷 2026-12-18 160219" src="https://github.com/user-attachments/assets/d08936d3-a5bc-4c99-84eb-ce7807911461" /> |
