# 11 · Los codelabs de Google sobre skills, hechos con Claude Code

Generado por `tests\codelabs-con-claude.ps1` el 2026-12-19 02:23 con Claude Code 2.1.287 (Claude Code). Cada paso se ejecutó de verdad y se validó con una aserción sobre los archivos que Claude creó. **Resultado: 10 de 13 pasos PASS; 0 fallo(s) en pasos requeridos y 3 en pasos informativos.**

Los pasos **informativos** reproducen el prompt del codelab tal cual (pensado para Antigravity). Si fallan, muestran un hallazgo real: Claude Code no siempre activa la skill por su cuenta, y el remedio probado es invocarla con `/nombre-de-la-skill`.

Repo de las skills del codelab de Antigravity: https://github.com/rominirani/antigravity-skills (commit be0770a 2026-12-17). No se copia a este repositorio: el script lo clona en una carpeta temporal.

## Resumen
| Paso | Codelab | Skill | Resultado | Criterio |
|---|---|---|---|---|
| E1.1a | Antigravity | `git-commit-formatter` | FAIL (informativo) | pregunta natural: el commit inicial sigue Conventional Commits |
| E1.1b | Antigravity | `git-commit-formatter` | PASS | auth.py ahora menciona Google Login |
| E1.1c | Antigravity | `git-commit-formatter` | PASS | el commit de este paso sigue Conventional Commits y activa Skill(git-commit-formatter) |
| E1.1a-/skill | Antigravity | `git-commit-formatter` | PASS | con /git-commit-formatter el commit inicial sigue Conventional Commits |
| E2 | Antigravity | `license-header-adder` | FAIL (informativo) | pregunta natural: my_script.py empieza con cabecera Apache en comentarios # y conserva def hello |
| E2-/skill | Antigravity | `license-header-adder` | PASS | con /license-header-adder: cabecera Apache en comentarios # (convertida desde /* */) y conserva def hello |
| E3 | Antigravity | `json-to-pydantic` | PASS | product_model.py define clase Pydantic con float y Optional |
| E4 | Antigravity | `database-schema-validator` | PASS | Claude ejecuta validate_schema.py (con Bash, no run_command) y reporta las 3 violaciones |
| E5 | Gemini CLI | `my-favorite-things` | PASS | responde Blue y activa la skill |
| E6a | Gemini CLI | `firebase-basics` | PASS | FUERA de alcance: la descripción dice "Don't use for Firebase Hosting deploy", Claude NO la activa (correcto) |
| E6b | Gemini CLI | `firebase-basics` | FAIL (informativo) | DENTRO de alcance (login --no-localhost, firebase use): Claude activa Skill(firebase-basics) (puede no hacerlo si ya conoce la respuesta) |
| E7 | ADK | `las 5 skills` | PASS | ADK 2.2.0 carga sin cambios las 4 skills del codelab y revisar-skill |
| E8 | ADK | `json-to-pydantic` | PASS | agente ADK con SkillToolset carga json-to-pydantic y devuelve un modelo Pydantic |

## E1.1a · Antigravity · git-commit-formatter · FAIL

Prompt (textual del codelab):
````text
Create a folder named git_test in the workspace, initialize a git repository inside it, and create an initial file auth.py with def login(): pass. Stage this file and make an initial commit.
````

Herramientas de Claude (6):
- `PowerShell`
- `PowerShell`
- `PowerShell`
- `Write: <tmp>\ws1\git_test\auth.py`
- `Bash: git init git_test`
- `Bash: git -C git_test add auth.py && git -C git_test commit -m "Initial commit: add auth.py" -m "Co-Authored-By: Claude Sonnet`

Respuesta de Claude (22 s):
````text
I created `git_test` in the workspace and ran `git init` there. I added `auth.py` containing `def login(): pass`, staged it, and made the initial commit (`9a5f570`) on `master`.

Git warned that LF line endings in `auth.py` will be converted to CRLF the next time Git touches the file. This comes from Windows line-ending settings and doesn't affect the commit.
````

Evidencia comprobada por el script:
````text
git log: Initial commit: add auth.py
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
I added a `google_login(token)` function to `git_test/auth.py`. I haven't run it or tested it.

- **What it does:** it checks a Google ID token (the one the client gets from Google Sign-In) against your `GOOGLE_CLIENT_ID`. It returns `{id, email, name, picture}`.
- **Failures:** it raises `ValueError` if the token is invalid or the account's email isn't verified. It raises `RuntimeError` if `GOOGLE_CLIENT_ID` isn't set.
- **Existing code:** I left the `login()` stub as it was.
- **Setup you need:** run `pip install google-auth requests`, and set the `GOOGLE_CLIENT_ID` environment variable to your OAuth client ID from Google Cloud Console.

I assumed the client signs in with Google and sends the ID token to your backend. If you need the full server-side OAuth redirect flow instead, tell me and I'll change it.
````


## E1.1c · Antigravity · git-commit-formatter · PASS

Prompt (textual del codelab):
````text
Stage the changes in the git_test folder and commit them. Make sure to format the commit message using the Conventional Commits skill.
````

Herramientas de Claude (5):
- `Skill(git-commit-formatter)`
- `Bash: cd git_test && git status --short && git diff HEAD --stat`
- `Bash: git -C git_test status --short; git -C git_test diff HEAD --stat`
- `Bash: git -C git_test diff HEAD`
- `Bash: git -C git_test add -A && git -C git_test commit -m "feat(auth): implement login with google" -m "Co-Authored-By: Claude`

Respuesta de Claude (20 s):
````text
I staged and committed the changes in `git_test` as `3c45356` on `master`.

The commit message is `feat(auth): implement login with google`, which follows Conventional Commits. The commit covers one file, `auth.py`, with 33 lines added. The change is a new `google_login()` function that verifies a Google ID token and returns the user's profile.

Git warned that LF line endings in `auth.py` will be converted to CRLF. That's a line-ending setting, and it didn't block the commit.
````

Evidencia comprobada por el script:
````text
git log (más reciente primero): feat(auth): implement login with google | Initial commit: add auth.py
````

## E1.1a-/skill · Antigravity · git-commit-formatter · PASS

Prompt (textual del codelab):
````text
/git-commit-formatter Create a folder named git_test in the workspace, initialize a git repository inside it, and create an initial file auth.py with def login(): pass. Stage this file and make an initial commit.
````

Herramientas de Claude (2):
- `Bash: mkdir -p git_test && cd git_test && git init && printf 'def login(): pass\n' > auth.py && git add auth.py && git commit `
- `Bash: mkdir -p git_test && git -C git_test init && printf 'def login(): pass\n' > git_test/auth.py && git -C git_test add auth`

Respuesta de Claude (17 s):
````text
I created `git_test` in the workspace and initialized a git repository in it. I added `auth.py` containing `def login(): pass`, staged it, and made the initial commit.

The commit is `586ee7a` on `master`, with the message `feat(auth): add initial login function` and the Co-Authored-By trailer. Git warned that LF line endings in `auth.py` will become CRLF the next time it touches the file. That is Windows' default `core.autocrlf` behavior, and it doesn't affect the commit.

Two connectors, claude.ai Atlassian Rovo and claude.ai Microsoft 365, need authorization before their tools can be used. This session is non-interactive, so I couldn't do that. You can authorize them in your claude.ai connector settings. Neither was needed for this task.
````

Evidencia comprobada por el script:
````text
git log: feat(auth): add initial login function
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
I created `my_script.py` in the working directory with your `hello()` function. I didn't run it.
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
I created `my_script.py` with your `hello()` function. I put the Apache 2.0 license header from the skill's template at the top, converted to `#` comments for Python. I didn't run the script.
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

## E3 · Antigravity · json-to-pydantic · PASS

Prompt (textual del codelab):
````text
Convert the JSON in product.json to a Pydantic model and save it to product_model.py.
````

Herramientas de Claude (4):
- `Skill(json-to-pydantic)`
- `Read: <tmp>\ws1\product.json`
- `Read: <tmp>\ws1\.claude\skills\json-to-pydantic\examples\output_model.py`
- `Write: <tmp>\ws1\product_model.py`

Respuesta de Claude (11 s):
````text
I saved the model to `product_model.py` as a `Product` class. I didn't run it or validate `product.json` against it.

- **`product`** is a `str`.
- **`cost`** is a `float`.
- **`stock`** is `Optional[int] = None`. The JSON only has `null` for it, so the `int` type is my guess, based on stock being a count. Change it if it should be something else.
````

Evidencia comprobada por el script:
````text
product_model.py:
from pydantic import BaseModel
from typing import Optional

class Product(BaseModel):
    product: str
    cost: float
    stock: Optional[int] = None
````

## E4 · Antigravity · database-schema-validator · PASS

Prompt (textual del codelab):
````text
Validate bad_schema.sql using the database-schema-validator skill.
````

Herramientas de Claude (3):
- `Skill(database-schema-validator)`
- `Bash: cd "<tmp>/ws1" && python .claude/skills/database-schema-validator/scripts/v`
- `Bash: python .claude/skills/database-schema-validator/scripts/validate_schema.py bad_schema.sql`

Respuesta de Claude (17 s):
````text
`bad_schema.sql` failed validation (exit code 1) with three errors:

1. **Safety:** The file has a `DROP TABLE` statement, which the policy forbids. Remove it. If you need to drop a table, do it in a separate, reviewed migration.
2. **Naming:** The table `userProfile` isn't `snake_case`. Rename it to `user_profile`, and update any foreign keys or queries that refer to it.
3. **Structure:** The table `posts` has no `id` primary key. Add `id` as the primary key, for example `id SERIAL PRIMARY KEY` or `id BIGINT PRIMARY KEY`.

The validator only checks these three rules. A pass after the fixes wouldn't prove the schema is safe to migrate. Do you want me to apply the fixes to the file?
````

Evidencia comprobada por el script:
````text
herramientas: Skill(database-schema-validator) ; Bash: cd "<tmp>/ws1" && python .claude/skills/database-schema-validator/scripts/v ; Bash: python .claude/skills/database-schema-validator/scripts/validate_schema.py bad_schema.sql
````

## E5 · Gemini CLI · my-favorite-things · PASS

Prompt (textual del codelab):
````text
What is my favorite color?
````

Herramientas de Claude (1):
- `Skill(my-favorite-things)`

Respuesta de Claude (7 s):
````text
Your favorite color is **blue**.
````

Evidencia comprobada por el script:
````text
herramientas: Skill(my-favorite-things)
````

## E6a · Gemini CLI · firebase-basics · PASS

Prompt (textual del codelab):
````text
I want to add Firebase Hosting to a new web app. What are the first steps? Answer in 3 lines.
````

Respuesta de Claude (6 s):
````text
1. Install the CLI and sign in: `npm install -g firebase-tools`, then `firebase login`.
2. In your app's folder, run `firebase init hosting`. Pick or create a Firebase project, set the public directory (such as `dist` or `build`), and choose whether it's a single-page app.
3. Build your app, then run `firebase deploy --only hosting` to publish it to your `*.web.app` URL.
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

Respuesta de Claude (6 s):
````text
1. Run `firebase login --no-localhost` on the remote machine. It prints a URL.
2. Open that URL in a browser on any other machine, sign in, and paste the authorization code back into the remote terminal.
3. Run `firebase projects:list` to see your projects, then `firebase use <project-id>` to select one. Use `firebase use --add` to pick one interactively and give it an alias.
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

## E8 · ADK · json-to-pydantic · PASS

Prompt (textual del codelab):
````text
Convierte este JSON a un modelo Pydantic: {"product": "Widget", "cost": 10.99, "stock": null}
````

Evidencia comprobada por el script:
````text
SKILLS_CARGADAS database-schema-validator,git-commit-formatter,json-to-pydantic,license-header-adder
TOOL list_skills {}
TOOL load_skill {'skill_name': 'json-to-pydantic'}
TOOL load_skill_resource {'skill_name': 'json-to-pydantic', 'file_path': 'examples/input_data.json'}
TOOL load_skill_resource {'skill_name': 'json-to-pydantic', 'file_path': 'examples/output_model.py'}
SEGUNDOS 3
RESPUESTA_INICIO
- `cost`: `float` (número decimal)
- `stock`: `null` (puede ser `None` o un entero, por lo que usamos `Optional[int]`)
from typing import Optional
from pydantic import BaseModel
class ProductModel(BaseModel):
    cost: float
    stock: Optional[int] = None
RESPUESTA_FIN
````
