# 🌤 오늘의 공기 (Today's Air)

> 우리 동네 실시간 대기질 대시보드 웹앱
> **배포 링크**: https://huiarchive.github.io/today_air/
> **저장소**: https://github.com/huiarchive/today_air

## 1. 프로젝트 주제

### 선정 API
**한국환경공단_에어코리아_대기오염정보** (`getCtprvnRltmMesureDnsty`, 시도별 실시간 측정정보 조회)
- 시도별 측정소 단위 PM10·PM2.5·오존·이산화질소·일산화탄소·아황산가스, 통합대기환경지수(좋음~매우나쁨) 제공

### 기획 의도
매일 아침 "오늘 마스크 써야 하나?"를 고민하는 사람들을 위해, 내 동네 측정소의 실시간 대기질을 토스 스타일의
직관적인 카드 UI로 보여주고 등급별 행동 추천 문구를 제공합니다. 즐겨찾는 동네, 조회 기록, 개인 컨디션 기록을
Firebase에 저장해 "확인 → 판단 → 기록"을 한 화면에서 해결합니다.

## 2. 기능 및 구성

### 기본 기능 (Firebase Authentication)
- 이메일 ID·비밀번호·이름으로 회원가입, Firestore `users/{uid}`에 프로필 저장
- 로그인/로그아웃, `authStateChanges()` 기반 자동 화면 전환
- 이메일 형식 오류, 6자 미만 비밀번호, 중복 가입 등 한글 에러 메시지 처리

### 자율 선택 기능 (공식 예시 1~3 전부 구현 + 신규 아이디어)
| # | 기능 | 분류 | 비고 |
|---|---|---|---|
| 1 | 시도 선택 + 측정소 이름 키워드 검색 | 탐색·필터링(예시2) | |
| 2 | 등급(좋음/보통/나쁨/매우나쁨) 필터 칩 | 탐색·필터링(예시2) | |
| 3 | **나쁨순 / 좋음순 정렬** (통합대기환경지수 기준) | 탐색·필터링(예시2) | 신규 |
| 4 | 등급별 색상 배지 + 행동 추천 문구 | 핵심 기능 | |
| 5 | ❤️ 즐겨찾기 추가/삭제 + 마이페이지 조회 | 개인화 저장(예시1) | |
| 6 | **즐겨찾는 동네 실시간 비교** — 저장 당시 값이 아니라 조회 시점에 즉시 재조회해 지금 등급을 보여줌 | 개인화 저장(예시1) 확장 | 신규 아이디어 |
| 7 | ⭐ 별점(1~5) + 한줄 메모 작성·수정 | 사용자 기록(예시3) | |
| 8 | **최근 조회한 동네 자동 기록** — 상세 진입 시 방문 이력을 자동 저장, 마이페이지에서 최신순 조회 | 사용자 기록(예시3) | 신규 아이디어 |
| 9 | **공유하기** — 오늘의 대기질 요약을 클립보드로 복사 | 부가 기능 | 신규 아이디어 |
| 10 | 🪄 **나만의 공기 브리핑** — 즐겨찾는 동네들을 실시간 재조회해 가장 나쁜 곳을 자동으로 요약·추천 | 개인화 서비스 | 신규 아이디어 (핵심) |

### 화면 구성
로그인/회원가입 ─▶ 홈(시도 선택·검색·등급 필터·정렬·측정소 카드)
─▶ 상세(등급·추천문구·세부수치·즐겨찾기·공유·컨디션기록, 진입 시 방문기록 자동 저장)
└▶ 마이페이지(프로필·즐겨찾기 실시간 비교·최근 조회·나의 기록·로그아웃)
### 기술 스택
- **Frontend**: Flutter 3.x (Web), Material 3, 토스 스타일 디자인(#3182F6, 카드형 레이아웃)
- **Backend**: Firebase Authentication, Cloud Firestore (실시간 StreamBuilder)
- **Open API**: 에어코리아 대기오염정보 (JSON, CORS 프록시 폴백 포함)
- **Deploy**: GitHub Pages (`docs/` 폴더 방식)

### 폴더 구조
lib/
├─ main.dart # Firebase 초기화, 테마, 로그인 상태 분기
├─ models/station.dart # API 응답 모델, 등급 텍스트/색상/추천문구
├─ services/air_api.dart # Open API 호출 + 직접호출 실패 시 프록시 폴백 + 측정소 재조회
├─ services/user_store.dart # Firestore CRUD (즐겨찾기/기록/방문이력)
└─ screens/
├─ auth_screen.dart # 로그인/회원가입
├─ home_screen.dart # 목록·검색·필터·정렬
├─ detail_screen.dart # 상세·즐겨찾기·공유·컨디션기록·방문기록 저장
└─ mypage_screen.dart # 마이페이지(실시간 비교·최근조회·나의기록)

### Firestore 데이터 구조
users/{uid}
├─ email, name, createdAt
├─ favorites/{stationId} : sido, stationName, khaiGrade, pm10, pm25, createdAt
├─ notes/{stationId} : rating, memo, updatedAt
└─ visits/{stationId} : sido, stationName, khaiGrade, pm10, pm25, updatedAt

## 3. 트러블 슈팅
| 문제 | 원인 | 해결 |
|---|---|---|
| VS Code 터미널에서 `mkdir lib\models lib\services lib\screens` 실행 시 `ParameterBindingException` 오류 | PowerShell의 `mkdir`은 경로를 한 번에 여러 개 받지 못함 | `mkdir lib\models, lib\services, lib\screens` 처럼 쉼표로 구분하거나 한 줄씩 실행 |
| `flutter run` 시 `The argument type 'CardTheme' can't be assigned to the parameter type 'CardThemeData?'` 컴파일 오류 | 최근 Flutter SDK가 `ThemeData.cardTheme` 타입을 `CardTheme`→`CardThemeData`로 변경 | `cardTheme: CardTheme(...)` → `cardTheme: CardThemeData(...)`로 수정 |
| `setState() callback argument returned a Future` 경고(빨간 화면) | `void _load() => setState(() => _future = AirApi.fetch(_sido));` 처럼 화살표 함수를 쓰면 대입식의 값(Future)이 그대로 반환됨 | 블록 문법으로 변경: `void _load() { setState(() { _future = AirApi.fetch(_sido); }); }` |
| 브라우저에서 API 호출 시 CORS 오류 | `apis.data.go.kr`가 `Access-Control-Allow-Origin` 헤더 미지원 | 직접 호출 실패 시 공개 프록시(corsproxy.io)로 자동 재시도하는 폴백 구조 구현 |
| GitHub Pages(https)에서 API 호출 실패 | 요청 주소를 `http://`로 작성 시 Mixed Content 차단 | 반드시 `https://apis.data.go.kr`로 요청 |
| 인증키 오류 | "인코딩" 키를 그대로 붙였다가 http 패키지가 이중 인코딩 | 공공데이터포털의 "일반 인증키(Decoding)"를 그대로 사용, `Uri.replace(queryParameters:)`로 1회만 인코딩 |
| 일부 측정소 수치가 `-`로 표시됨 | 측정소 점검/통신장애 시 API가 `"-"` 문자열 반환 | 모델에서 숫자 파싱 전 `-` 여부 검사 후 `null` 처리 |
| 배포 후 로그인 `auth/unauthorized-domain` | Firebase 승인 도메인 미등록 | Authentication → 승인된 도메인에 `github.io` 주소 추가 |
| GitHub Pages 빈 화면 | `base href`가 `/`로 고정 | `flutter build web --base-href /today-air/` 옵션 빌드 |
| 즐겨찾기 브리핑이 검색창 입력할 때마다 API를 재호출함 | FutureBuilder를 build()에서 매번 새로 생성 | StatefulWidget 내부에서 즐겨찾기 ID 목록을 비교해 "실제로 변경됐을 때만" Future.wait 재실행하도록 분리 |


## 4. 회고

### 배운 점
- Flutter SDK 버전업에 따른 Theme 클래스 네이밍 변경(`CardTheme`→`CardThemeData`)처럼, AI가 생성한 코드도 최신 SDK와 맞지 않을 수 있어 컴파일 오류 메시지를 직접 읽고 대응하는 능력이 중요함을 배웠습니다.
- `setState` 콜백에 비동기 결과를 대입할 때 화살표 함수와 블록 함수의 반환값 차이를 이해하게 되었습니다.
- data.go.kr류 API는 CORS 미지원이 흔하므로, 직접 호출 실패를 대비한 프록시 폴백 설계가 실전에서 중요했습니다.
- Firestore `snapshots()` 스트림으로 즐겨찾기·기록·방문이력을 구현하니 새로고침 없이 즉시 UI에 반영되어 체감 완성도가 높아졌습니다.
- - 단순 목록 UI에서 "즐겨찾기 실시간 비교 → 브리핑 요약"으로 발전시키며, 저장된 데이터를 그대로 보여주는 것과 실시간으로 재검증해 보여주는 것의 사용자 경험 차이를 체감했습니다.

## 5. 실행 화면
(스크린샷 추가 예정: 로그인 / 홈 / 상세 / 마이페이지)

## 테스트 계정
- ID: kmoonki@hywoman.ac.kr / PW: 123456
