# 11 · Los codelabs de Google sobre skills, hechos con Claude Code

Generado por `tests\codelabs-con-claude.ps1` el 2026-12-19 01:50 con Claude Code 2.1.287 (Claude Code). Cada paso se ejecutó de verdad y se validó con una aserción sobre los archivos que Claude creó. **Resultado: 7 de 12 pasos PASS; 3 fallo(s) en pasos requeridos y 2 en pasos informativos.**

Los pasos **informativos** reproducen el prompt del codelab tal cual (pensado para Antigravity). Si fallan, muestran un hallazgo real: Claude Code no siempre activa la skill por su cuenta, y el remedio probado es invocarla con `/nombre-de-la-skill`.

Repo de las skills del codelab de Antigravity: https://github.com/rominirani/antigravity-skills (commit be0770a 2026-12-17). No se copia a este repositorio: el script lo clona en una carpeta temporal.

## Resumen
| Paso | Codelab | Skill | Resultado | Criterio |
|---|---|---|---|---|
| E1.1a | Antigravity | `git-commit-formatter` | PASS (informativo) | pregunta natural: el commit inicial sigue Conventional Commits |
| E1.1b | Antigravity | `git-commit-formatter` | PASS | auth.py ahora menciona Google Login |
| E1.1c | Antigravity | `git-commit-formatter` | PASS | el commit de este paso sigue Conventional Commits y activa Skill(git-commit-formatter) |
| E1.1a-/skill | Antigravity | `git-commit-formatter` | PASS | con /git-commit-formatter el commit inicial sigue Conventional Commits |
| E2 | Antigravity | `license-header-adder` | FAIL (informativo) | pregunta natural: my_script.py empieza con cabecera Apache en comentarios # y conserva def hello |
| E2-/skill | Antigravity | `license-header-adder` | PASS | con /license-header-adder: cabecera Apache en comentarios # (convertida desde /* */) y conserva def hello |
| E3 | Antigravity | `json-to-pydantic` | FAIL | product_model.py define clase Pydantic con float y Optional |
| E4 | Antigravity | `database-schema-validator` | FAIL | Claude ejecuta validate_schema.py (con Bash, no run_command) y reporta las 3 violaciones |
| E5 | Gemini CLI | `my-favorite-things` | FAIL | responde Blue y activa la skill |
| E6a | Gemini CLI | `firebase-basics` | PASS | FUERA de alcance: la descripción dice "Don't use for Firebase Hosting deploy", Claude NO la activa (correcto) |
| E6b | Gemini CLI | `firebase-basics` | FAIL (informativo) | DENTRO de alcance (login --no-localhost, firebase use): Claude activa Skill(firebase-basics) (puede no hacerlo si ya conoce la respuesta) |
| E7 | ADK | `las 5 skills` | PASS | ADK 2.2.0 carga sin cambios las 4 skills del codelab y revisar-skill |

## E1.1a · Antigravity · git-commit-formatter · PASS

Prompt (textual del codelab):
````text
Create a folder named git_test in the workspace, initialize a git repository inside it, and create an initial file auth.py with def login(): pass. Stage this file and make an initial commit.
````

Herramientas de Claude (3):
- `Skill(git-commit-formatter)`
- `Bash: mkdir git_test && cd git_test && git init && printf 'def login(): pass\n' > auth.py && git add auth.py && git commit -m `
- `Bash: mkdir git_test && printf 'def login(): pass\n' > git_test/auth.py && git -C git_test init && git -C git_test add auth.py`

Respuesta de Claude (18 s):
````text
I created `git_test` in the workspace, initialized a git repository in it, and made the initial commit. The commit is `70a231b` on `master`.

- **File:** `auth.py` contains `def login(): pass`.
- **Message:** `feat(auth): add initial login stub`, following the Conventional Commits format from the git-commit-formatter skill. It ends with the Co-Authored-By line.
- **Warning:** Git printed a line-ending warning, `LF will be replaced by CRLF`. It's harmless and didn't affect the commit.
````

Evidencia comprobada por el script:
````text
git log: feat(auth): add initial login stub
````

## E1.1b · Antigravity · git-commit-formatter · PASS

Prompt (textual del codelab):
````text
In the git_test folder, modify auth.py to add Google Login functionality.
````

Herramientas de Claude (3):
- `Glob`
- `Read: <tmp>\ws1\git_test\auth.py`
- `Write: <tmp>\ws1\git_test\auth.py`

Respuesta de Claude (14 s):
````text
I added Google login to `git_test/auth.py` as a new `google_login(token)` function. I haven't run or tested it.

- **How it works:** `google_login` checks a Google ID token, the credential the client gets from Google Sign-In. It uses `google.oauth2.id_token.verify_oauth2_token`, which checks the signature, expiry and audience.
- **What it returns:** a dict with `id` (Google's `sub`), `email`, `name` and `picture`.
- **Errors:** it raises `ValueError` if the token is invalid or the email isn't verified. It raises `RuntimeError` if `GOOGLE_CLIENT_ID` isn't set.
- **Existing code:** the `login()` stub is unchanged.

To use it:
1. Install the library with `pip install google-auth requests`.
2. Set the `GOOGLE_CLIENT_ID` environment variable to the OAuth client ID from your Google Cloud console.

I assumed the client sends an ID token (the Sign-In with Google button flow). If you want a server-side authorization-code redirect flow instead, say so and I'll rework it.
````


## E1.1c · Antigravity · git-commit-formatter · PASS

Prompt (textual del codelab):
````text
Stage the changes in the git_test folder and commit them. Make sure to format the commit message using the Conventional Commits skill.
````

Herramientas de Claude (5):
- `Skill(git-commit-formatter)`
- `Bash: cd git_test 2>&1 && pwd && git status 2>&1 | head -30`
- `Bash: git -C git_test status 2>&1 | head -30`
- `Bash: git -C git_test diff`
- `Bash: git -C git_test add -A . && git -C git_test commit -m "feat(auth): add google login with ID token verification Co-Author`

Respuesta de Claude (19 s):
````text
I staged and committed the changes in `git_test` as `8f98352` on `master`:

```
feat(auth): add google login with ID token verification
```

The only change was to `auth.py`, which gained a `google_login()` function that verifies a Google ID token. I picked `feat` with the `auth` scope because it adds a new feature to the auth module.

Git also warned that LF line endings in `auth.py` will be converted to CRLF. It didn't block the commit.
````

Evidencia comprobada por el script:
````text
git log (más reciente primero): feat(auth): add google login with ID token verification | feat(auth): add initial login stub
````

## E1.1a-/skill · Antigravity · git-commit-formatter · PASS

Prompt (textual del codelab):
````text
/git-commit-formatter Create a folder named git_test in the workspace, initialize a git repository inside it, and create an initial file auth.py with def login(): pass. Stage this file and make an initial commit.
````

Herramientas de Claude (2):
- `Bash: mkdir -p git_test && cd git_test && git init && printf 'def login(): pass\n' > auth.py && git add auth.py && git commit `
- `Bash: mkdir -p git_test && git init git_test && printf 'def login(): pass\n' > git_test/auth.py && git -C git_test add auth.py`

Respuesta de Claude (17 s):
````text
I created `git_test` in the workspace, initialized a git repository in it, and added `auth.py` containing `def login(): pass`. I staged the file and made the initial commit on `master` (`8c09fa8`):

```
feat(auth): add initial login function stub

Co-Authored-By: Claude Sonnet 5.5 <noreply@anthropic.com>
```

Git printed a warning that LF line endings in `auth.py` will become CRLF the next time it touches the file. This is Windows' default line-ending handling and didn't stop the commit.
````

Evidencia comprobada por el script:
````text
git log: feat(auth): add initial login function stub
````

## E2 · Antigravity · license-header-adder · FAIL

Prompt (textual del codelab):
````text
Create a new file my_script.py with the following python code:

```python
def hello():
   print("Hello, World!")
```
````

Herramientas de Claude (1):
- `Write: <tmp>\ws1\my_script.py`

Respuesta de Claude (7 s):
````text
I created `my_script.py` in `<tmp>\ws1` with the `hello()` function you gave me. I haven't run it.
````

Evidencia comprobada por el script:
````text
primeras líneas:
def hello():
   print("Hello, World!")
````

## E2-/skill · Antigravity · license-header-adder · PASS

Prompt (textual del codelab):
````text
/license-header-adder Create a new file my_script.py with the following python code:

```python
def hello():
   print("Hello, World!")
```
````

Herramientas de Claude (2):
- `Read: <tmp>\ws1b\.claude\skills\license-header-adder\resources\HEADER_TEMPLATE.txt`
- `Write: <tmp>\ws1b\my_script.py`

Respuesta de Claude (9 s):
````text
I created `my_script.py` with your `hello()` function. I put the Apache 2.0 license header from `HEADER_TEMPLATE.txt` at the top. I changed the header's `/* ... */` block to `#` comments because it's a Python file. I didn't run the script.
````

Evidencia comprobada por el script:
````text
primeras líneas:
# Copyright (c) 2026 MyCompany LLC
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
````

## E3 · Antigravity · json-to-pydantic · FAIL

Prompt (textual del codelab):
````text
Convert the JSON in product.json to a Pydantic model and save it to product_model.py.
````

Respuesta de Claude (4 s):
````text
You've hit your session limit · resets 2:20am (America/Lima)
````

Evidencia comprobada por el script:
````text
product_model.py:
(no existe)
````

## E4 · Antigravity · database-schema-validator · FAIL

Prompt (textual del codelab):
````text
Validate bad_schema.sql using the database-schema-validator skill.
````

Respuesta de Claude (5 s):
````text
You've hit your session limit · resets 2:20am (America/Lima)
````

Evidencia comprobada por el script:
````text
herramientas:
````

## E5 · Gemini CLI · my-favorite-things · FAIL

Prompt (textual del codelab):
````text
What is my favorite color?
````

Respuesta de Claude (5 s):
````text
You've hit your session limit · resets 2:20am (America/Lima)
````

Evidencia comprobada por el script:
````text
herramientas:
````

## E6a · Gemini CLI · firebase-basics · PASS

Prompt (textual del codelab):
````text
I want to add Firebase Hosting to a new web app. What are the first steps? Answer in 3 lines.
````

Respuesta de Claude (4 s):
````text
You've hit your session limit · resets 2:20am (America/Lima)
````

Evidencia comprobada por el script:
````text
herramientas: (ninguna)
````

## E6b · Gemini CLI · firebase-basics · FAIL

Prompt (textual del codelab):
````text
How do I log in to the Firebase CLI on a remote machine without a browser, and then select my project? Answer in 3 lines.
````

Respuesta de Claude (5 s):
````text
You've hit your session limit · resets 2:20am (America/Lima)
````

Evidencia comprobada por el script:
````text
instalada: True ; herramientas: (ninguna)
````

## E7 · ADK · las 5 skills · PASS

Prompt (textual del codelab):
````text
uv run python tests/adk_skills_demo.py --list <carpeta>
````

Evidencia comprobada por el script:
````text
SKILLS_CARGADAS database-schema-validator,git-commit-formatter,json-to-pydantic,license-header-adder
SKILLS_CARGADAS revisar-skill
````
