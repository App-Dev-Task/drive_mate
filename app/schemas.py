from typing import Optional
from pydantic import BaseModel


class StrtgUpdate(BaseModel):
    strtgYn: str


class DoorUpdate(BaseModel):
    doorYn: str


class WndwUpdate(BaseModel):
    wndwYn: str


class EmgncLmpUpdate(BaseModel):
    emgncLmpYn: str


class DistanceUpdate(BaseModel):
    drvngPosblDstnc: int


class CarBulkUpdate(BaseModel):
    """302. 자동차 상태 일괄 수정 - 모든 필드 선택 입력 (보낸 필드만 반영)"""
    strtgYn: Optional[str] = None
    doorYn: Optional[str] = None
    wndwYn: Optional[str] = None
    emgncLmpYn: Optional[str] = None
    drvngPosblDstnc: Optional[int] = None
    tailgateYn: Optional[str] = None
    hoodYn: Optional[str] = None
    cdysmYn: Optional[str] = None
    handleYn: Optional[str] = None
    frontmirrorYn: Optional[str] = None
    backmirrorHeatYn: Optional[str] = None
    sidemirrorHeatYn: Optional[str] = None
