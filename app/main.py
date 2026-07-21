"""
Drive Mate REST API 서버 (FastAPI)

DriveMate_API.json (Yaak 컬렉션)에 정의된 엔드포인트를 그대로 구현한 목(mock) 서버입니다.

실행:
    uvicorn app.main:app --host 0.0.0.0 --port 8080 --reload
"""
import os
from typing import Optional

from fastapi import FastAPI, File, Form, Header, Query, Request, UploadFile
from fastapi.exceptions import RequestValidationError
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
from fastapi.staticfiles import StaticFiles

from .data import YN_FIELDS, db
from .schemas import (
    CarBulkUpdate,
    DistanceUpdate,
    DoorUpdate,
    EmgncLmpUpdate,
    StrtgUpdate,
    WndwUpdate,
)

BASE_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MEDIA_DIR = os.path.join(BASE_DIR, "media")
CAR_IMAGE_DIR = os.path.join(MEDIA_DIR, "cars")
os.makedirs(CAR_IMAGE_DIR, exist_ok=True)

MAX_IMAGE_SIZE = 8 * 1024 * 1024  # 8MB
VALID_YN = {"Y", "N"}

app = FastAPI(
    title="Drive Mate API",
    description="2025년 지방기능경기대회 Drive Mate 과제용 목(mock) REST API",
    version="1.0.0",
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)

app.mount("/media", StaticFiles(directory=MEDIA_DIR), name="media")


# ---------------------------------------------------------------------------
# 공통 응답 / 에러 헬퍼
# ---------------------------------------------------------------------------
class ApiError(Exception):
    def __init__(self, status_cd: str, msg: str, http_status: int = 200):
        self.status_cd = status_cd
        self.msg = msg
        self.http_status = http_status


@app.exception_handler(ApiError)
async def api_error_handler(request: Request, exc: ApiError):
    return JSONResponse(
        status_code=exc.http_status,
        content={"STATUS_CD": exc.status_cd, "MSG": exc.msg, "DATA": None},
    )


@app.exception_handler(RequestValidationError)
async def validation_error_handler(request: Request, exc: RequestValidationError):
    # 요청 바디/쿼리 자체가 스키마와 안 맞아 FastAPI가 바로 튕겨내는 경우
    # (필수 필드 누락, 타입 불일치 등) 도 항상 같은 STATUS_CD/MSG/DATA 포맷으로 응답한다.
    first = exc.errors()[0] if exc.errors() else {}
    field = ".".join(str(p) for p in first.get("loc", []) if p not in ("body", "query", "form"))
    detail = first.get("msg", "요청 형식이 올바르지 않습니다.")
    msg = f"{field}: {detail}" if field else detail
    return JSONResponse(
        status_code=200,
        content={"STATUS_CD": "E4000", "MSG": msg, "DATA": None},
    )


@app.exception_handler(Exception)
async def unhandled_error_handler(request: Request, exc: Exception):
    return JSONResponse(
        status_code=200,
        content={"STATUS_CD": "E5000", "MSG": f"서버 오류가 발생했습니다: {exc}", "DATA": None},
    )


def ok(data=None, msg: str = "정상 처리되었습니다.") -> dict:
    return {"STATUS_CD": "S0000", "MSG": msg, "DATA": data}


def require_user(authorization: Optional[str] = Header(default=None)) -> str:
    mber_id = db.resolve_mber_id(authorization)
    if mber_id is None:
        raise ApiError("E4010", "인증 정보가 유효하지 않습니다. 다시 로그인해주세요.", 401)
    return mber_id


def get_car_or_404(mber_id: str, car_id: str) -> dict:
    car = db.find_car(mber_id, car_id)
    if car is None:
        raise ApiError("E4040", "차량 정보를 찾을 수 없습니다.")
    return car


def basic_car_view(car: dict) -> dict:
    return {
        "carId": car["carId"],
        "carNm": car["carNm"],
        "carNo": car["carNo"],
        "imageUrl": car["imageUrl"],
    }


# ---------------------------------------------------------------------------
# 101~103. 인증
# ---------------------------------------------------------------------------
@app.post("/authenticate/signup")
def signup(
    mberId: str = Form(...),
    mberPassword: str = Form(...),
    mberNm: str = Form(...),
):
    mber_id = (mberId or "").strip()
    password = mberPassword or ""
    name = (mberNm or "").strip()

    if not mber_id or not password or not name:
        raise ApiError("E4000", "아이디, 비밀번호, 이름을 모두 입력해주세요.")

    if mber_id in db.users:
        raise ApiError("E4090", "이미 사용 중인 아이디입니다.")

    user = db.create_user(mber_id, password, name)
    return ok(data={"mberId": user["mberId"], "mberNm": user["mberNm"]}, msg="회원가입이 완료되었습니다.")


@app.post("/authenticate/signin")
def signin(
    mberId: str = Form(...),
    mberPassword: str = Form(...),
):
    user = db.verify_login((mberId or "").strip(), mberPassword or "")
    if user is None:
        raise ApiError("E4010", "아이디 또는 비밀번호가 올바르지 않습니다.", 401)

    token = db.issue_token(user["mberId"])
    return ok(
        data={"token": token, "mberId": user["mberId"], "mberNm": user["mberNm"]},
        msg="로그인 되었습니다.",
    )


@app.get("/authenticate/signout")
def signout(authorization: Optional[str] = Header(default=None)):
    require_user(authorization)  # 유효한 토큰인지 먼저 확인
    token = authorization[7:].strip()
    db.revoke_token(token)  # 로그아웃 시 토큰 값 무효화 (재사용 불가)
    return ok(msg="로그아웃 되었습니다.")


# ---------------------------------------------------------------------------
# 201~299. 차량 등록/조회/삭제
# ---------------------------------------------------------------------------
async def _save_car_image(car_id: str, image: UploadFile) -> str:
    if not (image.content_type or "").startswith("image/"):
        raise ApiError("E4000", "이미지 파일만 업로드할 수 있습니다.")

    contents = await image.read()
    if len(contents) > MAX_IMAGE_SIZE:
        raise ApiError("E4000", "이미지 파일 크기가 너무 큽니다. (최대 8MB)")

    ext = os.path.splitext(image.filename or "")[1] or ".jpg"
    filename = f"{car_id}{ext}"
    with open(os.path.join(CAR_IMAGE_DIR, filename), "wb") as f:
        f.write(contents)

    return f"/media/cars/{filename}"


@app.post("/car")
async def register_car(
    carNm: str = Form(...),
    carNo: str = Form(...),
    file: Optional[UploadFile] = File(default=None),
    authorization: Optional[str] = Header(default=None),
):
    """201. 자동차 등록(이미지 업로드)"""
    mber_id = require_user(authorization)

    car_nm = (carNm or "").strip()
    car_no = (carNo or "").strip()
    if not car_nm or not car_no:
        raise ApiError("E4000", "차량 이름과 차량 번호를 입력해주세요.")

    car = db.add_car(mber_id, car_nm, car_no, image_url=None)

    if file is not None and file.filename:
        car["imageUrl"] = await _save_car_image(car["carId"], file)

    return ok(data=car, msg="차량이 등록되었습니다.")


@app.post("/car-noupload")
def register_car_noupload(
    carNm: str = Form(...),
    carNo: str = Form(...),
    authorization: Optional[str] = Header(default=None),
):
    """202. 자동차 등록(이미지 업로드 불가 환경용) - 이미지 없이 등록"""
    mber_id = require_user(authorization)

    car_nm = (carNm or "").strip()
    car_no = (carNo or "").strip()
    if not car_nm or not car_no:
        raise ApiError("E4000", "차량 이름과 차량 번호를 입력해주세요.")

    car = db.add_car(mber_id, car_nm, car_no, image_url=None)
    return ok(data=car, msg="차량이 등록되었습니다.")


@app.get("/car")
def list_cars(authorization: Optional[str] = Header(default=None)):
    """203. 자동차 목록 조회"""
    mber_id = require_user(authorization)
    return ok(data=db.cars.get(mber_id, []))


@app.get("/car/{car_id}")
def get_car(
    car_id: str,
    detailYn: Optional[str] = Query(default="N"),
    authorization: Optional[str] = Header(default=None),
):
    """204. 자동차 단일 조회 (detailYn=Y 이면 상태값까지 전부 포함)"""
    mber_id = require_user(authorization)
    car = get_car_or_404(mber_id, car_id)

    if (detailYn or "N").upper() == "Y":
        return ok(data=car)
    return ok(data=basic_car_view(car))


@app.delete("/car/{car_id}")
def delete_car(car_id: str, authorization: Optional[str] = Header(default=None)):
    """299. 자동차 삭제"""
    mber_id = require_user(authorization)
    if not db.delete_car(mber_id, car_id):
        raise ApiError("E4040", "차량 정보를 찾을 수 없습니다.")
    return ok(msg="차량이 삭제되었습니다.")


# ---------------------------------------------------------------------------
# 205~208, 301~302. 차량 상태 제어
# ---------------------------------------------------------------------------
def _validate_yn(value: str, field_name: str, friendly_name: str):
    if value not in VALID_YN:
        raise ApiError("E4000", f"{friendly_name} 값은 'Y' 또는 'N'이어야 합니다.")


@app.put("/car/{car_id}/strtg")
def update_strtg(car_id: str, body: StrtgUpdate, authorization: Optional[str] = Header(default=None)):
    """205. 자동차 시동 켜기/끄기"""
    mber_id = require_user(authorization)
    car = get_car_or_404(mber_id, car_id)
    _validate_yn(body.strtgYn, "strtgYn", "시동")
    car["strtgYn"] = body.strtgYn
    msg = "시동이 켜졌습니다." if body.strtgYn == "Y" else "시동이 꺼졌습니다."
    return ok(data=car, msg=msg)


@app.put("/car/{car_id}/door")
def update_door(car_id: str, body: DoorUpdate, authorization: Optional[str] = Header(default=None)):
    """206. 자동차 문 열기/닫기"""
    mber_id = require_user(authorization)
    car = get_car_or_404(mber_id, car_id)
    _validate_yn(body.doorYn, "doorYn", "도어")
    car["doorYn"] = body.doorYn
    msg = "문이 열렸습니다." if body.doorYn == "Y" else "문이 닫혔습니다."
    return ok(data=car, msg=msg)


@app.put("/car/{car_id}/wndw")
def update_wndw(car_id: str, body: WndwUpdate, authorization: Optional[str] = Header(default=None)):
    """207. 자동차 창문 열기/닫기"""
    mber_id = require_user(authorization)
    car = get_car_or_404(mber_id, car_id)
    _validate_yn(body.wndwYn, "wndwYn", "창문")
    car["wndwYn"] = body.wndwYn
    msg = "창문이 열렸습니다." if body.wndwYn == "Y" else "창문이 닫혔습니다."
    return ok(data=car, msg=msg)


@app.put("/car/{car_id}/emgncLmp")
def update_emgnc_lmp(car_id: str, body: EmgncLmpUpdate, authorization: Optional[str] = Header(default=None)):
    """208. 자동차 비상등 켜기/끄기"""
    mber_id = require_user(authorization)
    car = get_car_or_404(mber_id, car_id)
    _validate_yn(body.emgncLmpYn, "emgncLmpYn", "비상등")
    car["emgncLmpYn"] = body.emgncLmpYn
    msg = "비상등이 켜졌습니다." if body.emgncLmpYn == "Y" else "비상등이 꺼졌습니다."
    return ok(data=car, msg=msg)


@app.put("/car/{car_id}/drvngPosblDstnc")
def update_distance(car_id: str, body: DistanceUpdate, authorization: Optional[str] = Header(default=None)):
    """301. 자동차 주행 가능 거리 조정"""
    mber_id = require_user(authorization)
    car = get_car_or_404(mber_id, car_id)
    if body.drvngPosblDstnc < 0:
        raise ApiError("E4000", "주행 가능 거리는 0 이상이어야 합니다.")
    car["drvngPosblDstnc"] = body.drvngPosblDstnc
    return ok(data=car, msg="주행 가능 거리가 변경되었습니다.")


@app.put("/car/{car_id}")
def bulk_update_car(car_id: str, body: CarBulkUpdate, authorization: Optional[str] = Header(default=None)):
    """302. 자동차 상태 일괄 수정 (전달된 필드만 반영)"""
    mber_id = require_user(authorization)
    car = get_car_or_404(mber_id, car_id)

    payload = body.model_dump(exclude_none=True)
    if not payload:
        raise ApiError("E4000", "변경할 값이 없습니다.")

    for field in YN_FIELDS:
        if field in payload:
            _validate_yn(payload[field], field, field)

    if "drvngPosblDstnc" in payload and payload["drvngPosblDstnc"] < 0:
        raise ApiError("E4000", "주행 가능 거리는 0 이상이어야 합니다.")

    car.update(payload)
    return ok(data=car, msg="차량 상태가 변경되었습니다.")


# ---------------------------------------------------------------------------
# 유틸리티
# ---------------------------------------------------------------------------
@app.get("/health")
def health():
    return ok(msg="ok")


@app.post("/__reset")
def reset_state():
    db.reset()
    return ok(msg="상태가 초기화되었습니다.")