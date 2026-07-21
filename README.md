# Drive Mate API 서버 (FastAPI)

2025년 지방기능경기대회 "Drive Mate" 과제(Module A/B/C)와 함께 제공된 `DriveMate_API.json`
(Yaak 컬렉션) 명세를 그대로 구현한 목(mock) REST API 서버입니다. DB 없이 인메모리로 동작합니다.

## 실행 방법

```bash
pip install -r requirements.txt
uvicorn app.main:app --host 0.0.0.0 --port 8080 --reload
```

`http://localhost:8080/docs` 에서 Swagger UI로 바로 테스트할 수 있습니다.

## 응답 포맷

원본 명세(Project 설명)를 그대로 따릅니다.

> HTTP Status 코드가 200이 아니거나 STATUS_CD 값이 "E"로 시작하면 오류.

```json
{ "STATUS_CD": "S0000", "MSG": "정상 처리되었습니다.", "DATA": { ... } }
```

- 성공은 **항상 HTTP 200** + `STATUS_CD: "S0000"`
- 인증 실패(토큰 없음/만료/로그인 실패)만 **HTTP 401**
- 그 외 로직 오류(필수값 누락, 중복 아이디, 차량 없음 등)는 **HTTP 200** + `STATUS_CD`가 `E`로 시작

| STATUS_CD | 의미 |
|---|---|
| `S0000` | 성공 |
| `E4000` | 잘못된 요청 (필수값 누락, 형식 오류 등) |
| `E4010` | 인증 실패 (아이디/비밀번호 불일치, 토큰 없음·만료) |
| `E4040` | 리소스 없음 (차량을 찾을 수 없음) |
| `E4090` | 중복 (이미 사용 중인 아이디) |
| `E5000` | 서버 오류 |

## 인증

로그인(`102`) 응답의 `DATA.token`을 `Authorization: Bearer {token}` 헤더에 담아 요청합니다.
로그아웃(`103`) 시 해당 토큰은 즉시 무효화되어 이후 요청은 401을 반환합니다(명세의
"로그아웃이 토큰 값이 변경 됨" 대응).

## 엔드포인트 목록

| No. | Method | Path | 설명 |
|---|---|---|---|
| 101 | POST | `/authenticate/signup` | 회원가입 (form: mberId, mberPassword, mberNm) |
| 102 | POST | `/authenticate/signin` | 로그인 (form: mberId, mberPassword) → token 발급 |
| 103 | GET | `/authenticate/signout` | 로그아웃 (토큰 무효화) |
| 201 | POST | `/car` | 차량 등록 (multipart: carNm, carNo, file(선택)) — 이미지 업로드 시 `/media/cars/...`로 실제 서빙 |
| 202 | POST | `/car-noupload` | 차량 등록 (이미지 없이, form: carNm, carNo) |
| 203 | GET | `/car` | 차량 목록 조회 (전체 상태 포함) |
| 204 | GET | `/car/{carId}?detailYn=Y` | 차량 단일 조회 (`detailYn=Y`면 날씨/온도/위치/상태 전부 포함, 아니면 기본 정보만) |
| 205 | PUT | `/car/{carId}/strtg` | 시동 켜기/끄기 (`{"strtgYn":"Y"}`) |
| 206 | PUT | `/car/{carId}/door` | 문 열기/닫기 (`{"doorYn":"Y"}`) |
| 207 | PUT | `/car/{carId}/wndw` | 창문 열기/닫기 (`{"wndwYn":"Y"}`) |
| 208 | PUT | `/car/{carId}/emgncLmp` | 비상등 켜기/끄기 (`{"emgncLmpYn":"Y"}`) |
| 299 | DELETE | `/car/{carId}` | 차량 삭제 |
| 301 | PUT | `/car/{carId}/drvngPosblDstnc` | 주행 가능 거리 조정 (`{"drvngPosblDstnc":50}`) |
| 302 | PUT | `/car/{carId}` | 차량 상태 일괄 수정 (전달한 필드만 반영) |
| - | GET | `/health` | 헬스체크 |
| - | POST | `/__reset` | 인메모리 상태 초기화 (반복 테스트용) |

## 차량 상태 객체 (Project 설명 그대로)

```json
{
  "carId": "862BD8845A194C74921F690BCEE2D792",
  "carNm": "GV80",
  "carNo": "190허 1400",
  "imageUrl": "/media/cars/862BD8845A194C74921F690BCEE2D792.jpg",

  "temperature": "18 °C",
  "weather": "rainy_snow",
  "location": "경상북도 영천시",

  "strtgYn": "Y",
  "doorYn": "Y",
  "wndwYn": "Y",
  "emgncLmpYn": "Y",
  "drvngPosblDstnc": 50,
  "tailgateYn": "Y",
  "hoodYn": "Y",
  "cdysmYn": "Y",
  "handleYn": "Y",
  "frontmirrorYn": "Y",
  "backmirrorHeatYn": "Y",
  "sidemirrorHeatYn": "Y"
}
```

- `weather`: `sunny`, `cloud`, `cloudy_snowing`, `rainy`, `rainy_snow`, `thunderstorm` 중 하나
- `Yn` 필드들은 모두 `"Y"` / `"N"` 문자열
- 차량 등록 시 온도/날씨/위치/주행가능거리는 랜덤 초기값으로 시딩되고, 나머지 `Yn` 상태는 전부 `"N"`으로 시작합니다.

## 이미지 업로드

`POST /car`에 `file` 파트로 이미지(카메라/갤러리에서 선택한 실제 파일)를 첨부하면, 서버가
`media/cars/{carId}.{확장자}`에 실제로 저장하고 `/media/cars/...` 경로로 서빙합니다.
클라이언트는 `baseUrl + imageUrl`로 접근하면 방금 업로드한 이미지를 그대로 볼 수 있습니다.

이미지 업로드가 불가능한 환경(예: 자동화 테스트)에서는 `POST /car-noupload`를 사용하세요.
