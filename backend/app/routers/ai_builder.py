"""AI Mode 25-Question Build Generation Router."""

from fastapi import APIRouter, Depends
from sqlalchemy.ext.asyncio import AsyncSession

from app.database import get_db
from app.middleware.rate_limit import enforce_ai_rate_limit
from app.schemas.ai_builder import AIGenerateResponse, AIQuestionnaireRequest
from app.services.ai_builder import AIBuilderService

router = APIRouter(prefix="/ai", tags=["AI Mode"])

_ai_service = AIBuilderService()


@router.post(
    "/generate",
    response_model=AIGenerateResponse,
    dependencies=[Depends(enforce_ai_rate_limit)],
    summary="Generate 3 compatibility-verified tiered builds from 25 user answers",
)
async def generate_ai_builds(
    payload: AIQuestionnaireRequest,
    db: AsyncSession = Depends(get_db),
) -> AIGenerateResponse:
    return await _ai_service.generate_builds(payload, db)
