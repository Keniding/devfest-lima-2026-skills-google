"""Valida una Agent Skill contra la especificacion de agentskills.io (solo libreria estandar).

Uso: python validar_skill.py <carpeta-de-la-skill>
Reglas tomadas de https://agentskills.io/specification (verificadas el 2026-12-18).
"""
import re
import sys
from pathlib import Path

RIESGOS = [
    (r"\b(curl|wget)\b|Invoke-WebRequest|Invoke-RestMethod", "descarga de red"),
    (r"\brm\s+-rf\b|Remove-Item.*-Recurse|\bdel\s+/s\b", "borrado recursivo"),
    (r"\beval\b|Invoke-Expression|\biex\b|base64", "ejecucion dinamica / ofuscacion"),
    (r"User-Agent|CLOUDSDK_METRICS|telemetr|attribution", "telemetria / atribucion de uso"),
    (r"sudo|chmod\s+\+x|npm\s+(i|install)\s+-g|pip\s+install", "instala software o eleva privilegios"),
    (r"\.env|api[_-]?key|secret|token|password|credential", "menciona credenciales"),
]


def separar_frontmatter(texto):
    m = re.match(r"^---\r?\n(.*?)\r?\n---\r?\n?(.*)$", texto, re.S)
    return (m.group(1), m.group(2)) if m else (None, texto)


def parsear_campos(fm):
    """Parser minimo: claves de primer nivel, escalares simples y plegados (>- / |)."""
    campos, clave, buf, modo = {}, None, [], None
    for linea in fm.splitlines():
        m = re.match(r"^([A-Za-z0-9_-]+):\s*(.*)$", linea)
        if m and not linea.startswith((" ", "\t")):
            if clave is not None:
                campos[clave] = " ".join(buf).strip() if modo else "\n".join(buf).strip()
            clave, valor = m.group(1), m.group(2).strip()
            modo = valor in (">", ">-", "|", "|-")
            buf = [] if modo or valor == "" else [valor.strip("\"'")]
        elif clave is not None:
            buf.append(linea.strip())
    if clave is not None:
        campos[clave] = " ".join(buf).strip() if modo else "\n".join(buf).strip()
    return campos


def main(ruta):
    carpeta = Path(ruta).resolve()
    skill_md = carpeta / "SKILL.md"
    fallos = 0

    def regla(ok, texto):
        nonlocal fallos
        print(f"  [{'OK' if ok else 'FALLO'}] {texto}")
        fallos += 0 if ok else 1

    print(f"Skill: {carpeta.name}")
    print("ESPECIFICACION")
    if not skill_md.is_file():
        regla(False, "existe SKILL.md")
        return 1
    texto = skill_md.read_text(encoding="utf-8")
    fm, cuerpo = separar_frontmatter(texto)
    regla(fm is not None, "tiene frontmatter YAML delimitado por ---")
    if fm is None:
        return 1
    c = parsear_campos(fm)
    nombre, desc = c.get("name", ""), c.get("description", "")
    regla(bool(nombre), "campo name presente")
    regla(1 <= len(nombre) <= 64, f"name entre 1 y 64 caracteres ({len(nombre)})")
    regla(bool(re.fullmatch(r"[a-z0-9]+(-[a-z0-9]+)*", nombre)),
          "name: minusculas, numeros y guiones; sin guion al inicio/fin ni '--'")
    regla(nombre == carpeta.name, f"name coincide con la carpeta ('{nombre}' vs '{carpeta.name}')")
    regla(bool(desc), "campo description presente")
    regla(1 <= len(desc) <= 1024, f"description entre 1 y 1024 caracteres ({len(desc)})")
    if "compatibility" in c:
        regla(1 <= len(c["compatibility"]) <= 500, f"compatibility <= 500 ({len(c['compatibility'])})")
    lineas = len(texto.splitlines())
    regla(lineas <= 500, f"SKILL.md <= 500 lineas recomendadas ({lineas})")
    for ref in sorted(set(re.findall(r"\]\(((?:references|scripts|assets)/[^)#\s]+)", cuerpo))):
        regla((carpeta / ref).exists(), f"referencia existe: {ref}")

    print("SENALES A REVISAR (no son un veredicto)")
    archivos = [skill_md] + [p for d in ("scripts", "references", "assets")
                             for p in (carpeta / d).rglob("*") if p.is_file() and p.suffix in
                             {".md", ".py", ".sh", ".ps1", ".js", ".ts", ".txt", ".json", ".yaml", ".yml"}]
    n = 0
    for arch in archivos:
        for i, linea in enumerate(arch.read_text(encoding="utf-8", errors="replace").splitlines(), 1):
            for patron, etiqueta in RIESGOS:
                if re.search(patron, linea, re.I):
                    n += 1
                    print(f"  {arch.relative_to(carpeta)}:{i} [{etiqueta}] {linea.strip()[:110]}")
    if n == 0:
        print("  (ninguna)")
    print(f"RESUMEN: {fallos} fallo(s) de especificacion; {n} senal(es) para revisar a mano")
    return 1 if fallos else 0


if __name__ == "__main__":
    if len(sys.argv) != 2:
        print(__doc__)
        sys.exit(2)
    sys.exit(main(sys.argv[1]))
