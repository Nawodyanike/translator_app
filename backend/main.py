from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
import httpx
import os
from dotenv import load_dotenv

load_dotenv()  # Load environment variables (for API keys)

app = FastAPI()

# Allow Flutter app to call this API
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # Allows all origins (for development)
    allow_methods=["*"],
    allow_headers=["*"],
)

# LibreTranslate (Free API)
LIBRE_TRANSLATE_URL = "https://libretranslate.de/translate"

@app.post("/translate")
async def translate(text: str, source_lang: str, target_lang: str):
    try:
        data = {
            "q": text,
            "source": source_lang,
            "target": target_lang,
        }
        async with httpx.AsyncClient() as client:
            response = await client.post(LIBRE_TRANSLATE_URL, json=data)
            return {"translation": response.json()["translatedText"]}
    except Exception as e:
        return {"error": str(e)}

# Run the server (http://localhost:8000)
if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)