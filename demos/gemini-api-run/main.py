"""Demo: codigo como lo recomienda el skill gemini-api (Quick Start de su SKILL.md),
con timeout y reintentos acotados para que el taller no se cuelgue si el servicio se satura (503/504).
"""
from dotenv import load_dotenv
from google import genai
from google.genai import types

load_dotenv("../../agents/bloggeragent/.env")  # solo GOOGLE_API_KEY; Client() sin argumentos la lee

client = genai.Client(
    http_options=types.HttpOptions(
        timeout=30_000,  # ms por intento
        retry_options=types.HttpRetryOptions(attempts=4, http_status_codes=[429, 500, 503, 504]),
    )
)
response = client.models.generate_content(
    model="gemini-4-hydrogen",
    contents="Explica en 2 lineas que es un Agent Skill.",
)
print(response.text)
