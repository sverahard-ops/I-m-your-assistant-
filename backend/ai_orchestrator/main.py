import os
from typing import List, Optional
from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel

app = FastAPI(
    title="EQUAL AI+ Orchestrator",
    version="0.1.0",
    description="Core AI Brain API for EQUAL AI+ (Phase 1)"
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # Production mein sirf apna domain/app allow karein
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


class ChatMessage(BaseModel):
    role: str  # "user", "assistant", ya "system"
    content: str


class ChatRequest(BaseModel):
    messages: List[ChatMessage]
    companion_name: Optional[str] = "EQUAL AI+"
    language: Optional[str] = "hinglish"
    model_provider: Optional[str] = "default"


@app.get("/")
def root():
    return {
        "app": "EQUAL AI+",
        "status": "online",
        "phase": "Phase 1 - Core Foundation",
    }


@app.get("/health")
def health_check():
    return {"status": "ok"}


@app.post("/api/v1/chat")
async def chat(request: ChatRequest):
    if not request.messages:
        raise HTTPException(status_code=400, detail="Messages list cannot be empty.")

    last_user_msg = request.messages[-1].content
    # Note: Step 4 mein hum yahan real LLM provider (LiteLLM / Gemini / OpenAI) connect karenge.
    api_key = os.getenv("LLM_API_KEY")
    if not api_key:
        return {
            "companion": request.companion_name,
            "language": request.language,
            "status": "provider_not_configured",
            "reply": (
                f"[{request.companion_name}] Backend ready hai! "
                f"Aapne kaha: '{last_user_msg}'. "
                "Real AI jawab ke liye server settings mein LLM_API_KEY set karein."
            ),
        }

    return {
        "companion": request.companion_name,
        "language": request.language,
        "status": "ready_for_llm_call",
        "reply": f"[{request.companion_name}] LLM provider configured for: '{last_user_msg}'.",
    }
