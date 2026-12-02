from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from app.routes.devices import router

app = FastAPI(
    title="NetPulse",
    description="Network device monitoring system",
    version="1.0.0"
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(router)
