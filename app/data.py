"""
Drive Mate - Module A/B/C 통합 REST API 목(mock) 서버
DriveMate_API.json (Yaak 컬렉션) 명세를 기준으로 구현했습니다.

응답 포맷 (Project 설명 그대로):
    HTTP Status 코드가 200이 아니거나 STATUS_CD 값이 "E"로 시작하면 오류.
    -> 성공은 항상 HTTP 200 + STATUS_CD "S0000"
    -> 인증 실패(토큰 없음/만료)만 HTTP 401 (그 외 로직 오류는 200 + E코드)

데이터는 프로세스 메모리에만 저장됩니다. 업로드된 차량 이미지만 media/cars/ 에 실제 저장되어
/media/cars/{파일명} 으로 서빙됩니다.
"""
import itertools
import random
import uuid
from typing import Optional

WEATHER_CODES = ["sunny", "cloud", "cloudy_snowing", "rainy", "rainy_snow", "thunderstorm"]
LOCATIONS = [
    "경상북도 영천시",
    "경상북도 경주시",
    "경상북도 구미시",
    "서울특별시 강남구",
    "부산광역시 해운대구",
    "대구광역시 수성구",
]

YN_FIELDS = [
    "strtgYn",
    "doorYn",
    "wndwYn",
    "emgncLmpYn",
    "tailgateYn",
    "hoodYn",
    "cdysmYn",
    "handleYn",
    "frontmirrorYn",
    "backmirrorHeatYn",
    "sidemirrorHeatYn",
]


def _new_car_id() -> str:
    # 명세 예시(862BD8845A194C74921F690BCEE2D792)와 동일한 32자리 대문자 hex 포맷
    return uuid.uuid4().hex.upper()


def _default_car_status() -> dict:
    status = {field: "N" for field in YN_FIELDS}
    status.update(
        {
            "temperature": f"{random.randint(5, 32)} °C",
            "weather": random.choice(WEATHER_CODES),
            "location": random.choice(LOCATIONS),
            "drvngPosblDstnc": random.randint(30, 500),
        }
    )
    return status


class Store:
    def __init__(self):
        self.reset()

    def reset(self):
        self.users: dict[str, dict] = {}          # mberId -> {mberId, mberPassword, mberNm}
        self.tokens: dict[str, str] = {}            # token -> mberId (유효 토큰만 보관, 로그아웃 시 제거)
        self.cars: dict[str, list] = {}               # mberId -> [car, ...]
        self._car_owner: dict[str, str] = {}            # carId -> mberId (역참조)
        self._token_seq = itertools.count(1)

    # -- 회원 ------------------------------------------------------------
    def create_user(self, mber_id: str, password: str, name: str) -> dict:
        user = {"mberId": mber_id, "mberPassword": password, "mberNm": name}
        self.users[mber_id] = user
        self.cars[mber_id] = []
        return user

    def verify_login(self, mber_id: str, password: str) -> Optional[dict]:
        user = self.users.get(mber_id)
        if user and user["mberPassword"] == password:
            return user
        return None

    def issue_token(self, mber_id: str) -> str:
        token = f"dm_{mber_id}_{next(self._token_seq)}_{uuid.uuid4().hex[:8]}"
        self.tokens[token] = mber_id
        return token

    def revoke_token(self, token: str):
        self.tokens.pop(token, None)

    def resolve_mber_id(self, authorization: Optional[str]) -> Optional[str]:
        if not authorization or not authorization.lower().startswith("bearer "):
            return None
        token = authorization[7:].strip()
        return self.tokens.get(token)

    # -- 차량 ------------------------------------------------------------
    def add_car(self, mber_id: str, car_nm: str, car_no: str, image_url: Optional[str]) -> dict:
        car = {
            "carId": _new_car_id(),
            "carNm": car_nm,
            "carNo": car_no,
            "imageUrl": image_url,
        }
        car.update(_default_car_status())
        self.cars.setdefault(mber_id, []).append(car)
        self._car_owner[car["carId"]] = mber_id
        return car

    def find_car(self, mber_id: str, car_id: str) -> Optional[dict]:
        for car in self.cars.get(mber_id, []):
            if car["carId"] == car_id:
                return car
        return None

    def delete_car(self, mber_id: str, car_id: str) -> bool:
        cars = self.cars.get(mber_id, [])
        remaining = [c for c in cars if c["carId"] != car_id]
        if len(remaining) == len(cars):
            return False
        self.cars[mber_id] = remaining
        self._car_owner.pop(car_id, None)
        return True


db = Store()
