from fastapi import APIRouter
from app.api.v1.endpoints import health

api_router = APIRouter()

# Incluir endpoints
api_router.include_router(health.router, prefix="/health", tags=["health"])

# Aquí puedes agregar más routers según necesites
# api_router.include_router(users.router, prefix="/users", tags=["users"])
# api_router.include_router(auth.router, prefix="/auth", tags=["auth"])
