from fastapi import APIRouter, HTTPException, status
from app.models import DeviceCreate, DeviceResponse, StatusUpdate, AlertResponse
from app.services.device_service import DeviceService
from app.repositories.device_repository import InMemoryDeviceRepository
from app.exceptions import DeviceAlreadyExistsError, DeviceNotFoundError
from typing import List

router = APIRouter()
_repository = InMemoryDeviceRepository()
_service = DeviceService(_repository)


@router.post("/devices", response_model=DeviceResponse, status_code=status.HTTP_201_CREATED)
async def register_device(device: DeviceCreate) -> DeviceResponse:
    try:
        result = _service.register(
            device_id=device.device_id,
            name=device.name,
            device_type=device.device_type,
            ip_address=device.ip_address,
            status=device.status or "online"
        )
        return DeviceResponse(**result)
    except DeviceAlreadyExistsError:
        raise HTTPException(status_code=409, detail="Device already exists")


@router.get("/devices", response_model=List[DeviceResponse])
async def list_devices() -> List[DeviceResponse]:
    devices = _service.list()
    return [DeviceResponse(**device) for device in devices]


@router.get("/devices/{device_id}", response_model=DeviceResponse)
async def get_device(device_id: str) -> DeviceResponse:
    try:
        device = _service.get(device_id)
        return DeviceResponse(**device)
    except DeviceNotFoundError:
        raise HTTPException(status_code=404, detail="Device not found")


@router.patch("/devices/{device_id}/status", response_model=DeviceResponse)
async def update_device_status(device_id: str, status_update: StatusUpdate) -> DeviceResponse:
    try:
        device = _service.update_status(device_id, status_update.status)
        return DeviceResponse(**device)
    except DeviceNotFoundError:
        raise HTTPException(status_code=404, detail="Device not found")


@router.get("/alerts", response_model=List[AlertResponse])
async def list_alerts() -> List[AlertResponse]:
    alerts = _repository.list_alerts()
    return [AlertResponse(**alert) for alert in alerts]


@router.get("/health")
async def health_check():
    return {"status": "ok"}
