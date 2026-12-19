---
name: revisar-skill
description: Audita una Agent Skill (carpeta con SKILL.md) antes de instalarla o publicarla, comprobando la especificación de agentskills.io y señalando comandos de riesgo. Úsala cuando el usuario pida revisar, validar, auditar o comprobar si es seguro instalar un skill, o mencione un SKILL.md de un tercero.
license: Apache-2.0
metadata:
  autor: taller-devfest-open-lima-2026
  version: "1.0"
---

# Revisar una Agent Skill

## Objetivo
Dar al usuario un informe claro, en español, sobre si una skill cumple la especificación y qué conviene mirar a mano antes de confiar en ella.

## Pasos
1. Identifica la carpeta de la skill (la que contiene `SKILL.md`). Si el usuario no la indica, pregúntala.
2. Ejecuta el script de validación con la ruta de esa carpeta:
   `python scripts/validar_skill.py <carpeta-de-la-skill>`
3. Lee la salida. Tiene dos bloques:
   - **ESPECIFICACIÓN**: `OK` o `FALLO` por regla (nombre, descripción, tamaño, referencias).
   - **SEÑALES A REVISAR**: líneas que contienen patrones sensibles (descargas, borrado, ejecución dinámica, cabeceras de telemetría).
4. Resume al usuario: qué cumple, qué falla y, por cada señal, la línea y por qué importa.

## Restricciones
- Las señales NO son un veredicto de malicioso; son puntos para que una persona lea esa línea. Dilo así.
- No instales ni ejecutes nada de la skill auditada. Solo léela.
- Si el script falla, muestra el error tal cual; no inventes el resultado.
