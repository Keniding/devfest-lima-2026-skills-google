"""Prueba en vivo del agente Blogger (codelab ADK) sin UI: imprime las llamadas a herramientas y el resultado."""
import asyncio
import os
import sys
import time
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "agents"))

from google.adk.runners import Runner
from google.adk.sessions import InMemorySessionService
from google.genai import types

from bloggeragent.agent import MODEL, root_agent

TEMA = sys.argv[1] if len(sys.argv) > 1 else "Explain the difference between REST and gRPC in microservices"
PACED = os.getenv("PACED") == "1"
LIMITE_S = 1500 if PACED else 420  # tope global para que la prueba nunca se cuelgue


def aplicar_reintentos(agente, visto=None):
    """Solo para pruebas: reintenta 429/503/504 con espera (free tier = 5 solicitudes/min/modelo).
    No modifica agents/bloggeragent/agent.py (que queda idéntico al codelab)."""
    from google.adk.models.google_llm import Gemini
    from google.adk.tools import agent_tool
    from google.genai import types as gt

    visto = visto if visto is not None else set()
    if id(agente) in visto:
        return
    visto.add(id(agente))
    if hasattr(agente, "model") and isinstance(agente.model, str):
        agente.model = Gemini(model=agente.model, retry_options=gt.HttpRetryOptions(
            attempts=10, initial_delay=15, max_delay=65, exp_base=1.5, http_status_codes=[429, 503, 504]))
    for sub in getattr(agente, "sub_agents", []) or []:
        aplicar_reintentos(sub, visto)
    for t in getattr(agente, "tools", []) or []:
        if isinstance(t, agent_tool.AgentTool):
            aplicar_reintentos(t.agent, visto)


async def main():
    if PACED:
        aplicar_reintentos(root_agent)
    svc = InMemorySessionService()
    await svc.create_session(app_name="blogger", user_id="u", session_id="s")
    runner = Runner(app_name="blogger", agent=root_agent, session_service=svc)
    t0 = time.time()
    print(f"MODEL={MODEL}\nTEMA={TEMA}")
    final = ""
    async def consumir():
        nonlocal final
        async for ev in runner.run_async(
            user_id="u", session_id="s",
            new_message=types.Content(role="user", parts=[types.Part(text=TEMA)]),
        ):
            partes = ev.content.parts if ev.content else []
            llamadas = [p.function_call.name for p in partes if p.function_call]
            print(f"[{time.time()-t0:5.1f}s] autor={ev.author} llamadas={llamadas} "
                  f"texto={sum(len(p.text or '') for p in partes)}c", flush=True)
            if ev.is_final_response() and ev.author == root_agent.name and ev.content:
                final = "".join(p.text or "" for p in ev.content.parts)

    try:
        await asyncio.wait_for(consumir(), timeout=LIMITE_S)
    except asyncio.TimeoutError:
        print(f"[{time.time()-t0:5.1f}s] TIMEOUT global de {LIMITE_S}s", flush=True)
    print(f"[{time.time()-t0:5.1f}s] FIN. Respuesta final: {len(final)} caracteres")
    print("---- primeras 600 chars ----\n" + final[:600])
    state = (await svc.get_session(app_name="blogger", user_id="u", session_id="s")).state
    print("---- claves en state ----", sorted(state.keys()))


asyncio.run(main())
