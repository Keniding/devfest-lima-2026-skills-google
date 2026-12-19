"""Un agente ADK que usa las MISMAS carpetas de skills (SKILL.md) que Claude Code y Antigravity.

Uso:
  uv run python tests/adk_skills_demo.py --list  <carpeta-con-skills>        # offline: solo carga y lista
  uv run python tests/adk_skills_demo.py --ask "<pregunta>" <carpeta-con-skills>   # con modelo real
Env: GOOGLE_API_KEY (de agents/bloggeragent/.env), MODEL (por defecto gemini-3.5-flash-lite)
"""
import argparse
import asyncio
import os
import sys
import time
from pathlib import Path

from dotenv import load_dotenv
from google.adk.agents import Agent
from google.adk.models.google_llm import Gemini
from google.adk.runners import Runner
from google.adk.sessions import InMemorySessionService
from google.adk.skills import load_skill_from_dir
from google.adk.tools.skill_toolset import SkillToolset
from google.genai import types

load_dotenv(Path(__file__).resolve().parents[1] / "agents" / "bloggeragent" / ".env")


def cargar(carpeta: Path):
    dirs = sorted(d for d in carpeta.iterdir() if d.is_dir() and (d / "SKILL.md").exists())
    return [load_skill_from_dir(d) for d in dirs]


async def preguntar(skills, pregunta: str):
    model = Gemini(
        model=os.getenv("MODEL", "gemini-3.5-flash-lite"),
        retry_options=types.HttpRetryOptions(attempts=8, initial_delay=15, max_delay=65,
                                             http_status_codes=[429, 503, 504]),
    )
    agente = Agent(
        name="skills_agent", model=model,
        instruction="Usa las skills disponibles cuando la tarea coincida con su descripción. Responde en español.",
        tools=[SkillToolset(skills=skills)],
    )
    svc = InMemorySessionService()
    await svc.create_session(app_name="skills", user_id="u", session_id="s")
    runner = Runner(app_name="skills", agent=agente, session_service=svc)
    t0, final = time.time(), ""
    async for ev in runner.run_async(user_id="u", session_id="s",
                                     new_message=types.Content(role="user", parts=[types.Part(text=pregunta)])):
        for p in (ev.content.parts if ev.content else []):
            if p.function_call:
                args = dict(p.function_call.args or {})
                print(f"TOOL {p.function_call.name} {args}", flush=True)
        if ev.is_final_response() and ev.content:
            final = "".join(p.text or "" for p in ev.content.parts)
    print(f"SEGUNDOS {int(time.time() - t0)}")
    print("RESPUESTA_INICIO\n" + final.strip() + "\nRESPUESTA_FIN")


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("carpeta", type=Path)
    ap.add_argument("--list", action="store_true")
    ap.add_argument("--ask")
    a = ap.parse_args()
    skills = cargar(a.carpeta)
    print("SKILLS_CARGADAS " + ",".join(s.name for s in skills))
    if a.ask:
        asyncio.run(preguntar(skills, a.ask))
    elif not a.list:
        sys.exit("Indica --list o --ask")
