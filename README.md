# OpsPilot AI

## Hackathon product

OpsPilot AI removes repetitive prompt-writing from everyday internal work.

Instead of asking users to build or rewrite prompts, the authenticated product centers durable
Operations Cases. Public Demo Mode still showcases the original task-oriented workflows:

- **Bug / Issue Triage**
- **Meeting → Action Items**
- **Work → Status Update**

Users provide ordinary work information and receive a controlled structured result.

## Technology

```text
Frontend:
Next.js App Router
React
TypeScript
Tailwind CSS
shadcn/ui
Motion
React Hook Form
Zod
TanStack Query
WorkOS AuthKit

Backend:
Python
Django
Django Ninja
Pydantic
PostgreSQL production
Gemini, OpenAI, Qwen, Amazon Bedrock, and governed OpenAI-compatible adapters
Outbound local connector for Ollama, LM Studio, and vLLM-compatible servers
Encrypted per-user provider credentials
```

The frontend and Django API are implemented. WorkOS Organization-backed workspaces let owners invite
real collaborators, assign role-scoped case access, and replace sample profiles without rewriting
history. Authenticated users capture case intent and evidence,
run versioned issue assessments through Gemini, OpenAI, Qwen, Bedrock, a governed compatible
endpoint, or a paired local connector, then decide when to apply, publish, and assign the result.
Deterministic public Demo Mode remains backend-independent. Gemini is the only platform-funded
provider and the only currently verified image-analysis route. Additional cloud credentials are
encrypted per user, while local models remain private behind an outbound connector.

## Clone and run locally

### With Docker and Make

Install Git, GNU Make, and Docker with the Docker Compose plugin (Compose 2.24 or newer).
Start Docker Desktop on Windows, then run these commands in PowerShell.

```powershell
git clone https://github.com/XVDev21/OpsPilot-dev.git
cd OpsPilot-dev
make start
```

`make start` builds the app images, starts PostgreSQL, applies Django migrations, and waits
for the services to respond. Run it again after pulling changes to rebuild the images. Open [Demo Mode](http://localhost:3000/demo) and check
[Django readiness](http://localhost:8000/api/v1/health/ready). Demo Mode needs no local
`.env` files, Node or Python installations, or external credentials.

| Command | What it does |
| --- | --- |
| `make status` | Show container state and health |
| `make logs` | Follow logs for all services. Add `SERVICE=backend` to view one service |
| `make stop` | Remove the development containers and retain PostgreSQL data and uploaded evidence |
| `make restart` | Stop and rebuild the development stack, then wait for readiness |

If the native services already use ports 3000 and 8000, stop them or set different ports in
PowerShell before starting Compose.

```powershell
$env:OPSPILOT_FRONTEND_PORT = "3300"
$env:OPSPILOT_BACKEND_PORT = "8300"
make start
```

For live sign-in and provider runs, configure the optional service `.env` files described
below. Compose supplies its own database URL and internal service addresses. The Docker
database lives in a separate local volume and has no published port. To set a custom database
password, put a URL-safe value in `OPSPILOT_DB_PASSWORD` in the root `.env` **before the first
start**. PostgreSQL applies that password only when initializing an empty volume.

### Native setup

Use Windows PowerShell with Git, Node.js 24 (including npm), and Python 3.14 (with the
`py` launcher). GNU Make is optional. Keep the checkout on a local drive such as `C:\Dev`.

```powershell
git clone https://github.com/XVDev21/OpsPilot-dev.git
cd OpsPilot-dev
node --version
py -3.14 --version
Copy-Item -Path frontend/.env.example -Destination frontend/.env
Copy-Item -Path backend/.env.example -Destination backend/.env
```

Copy the templates only on a fresh checkout. Both `.env` files are Git-ignored. Replace
`DJANGO_SECRET_KEY` and `PROVIDER_CREDENTIAL_ENCRYPTION_KEYS` in `backend/.env` and
`WORKOS_COOKIE_PASSWORD` in `frontend/.env` with independently generated values. Generate
each value with `py -3.14 -c "import secrets; print(secrets.token_urlsafe(48))"`.

- **SQLite** works for a quick local start with the backend template defaults.
- **PostgreSQL** requires a running local instance and an empty database owned by your local
  app role. Set `DATABASE_URL` in `backend/.env` to
  `postgresql://<user>:<password>@127.0.0.1:<port>/<database>`. URL-encode special characters
  in the username and password. For local tests, use a disposable database server and a role
  that can create Django's temporary test database.
- **Demo Mode** works with the template defaults for WorkOS and does not require any AI API key.
  For live sign-in and provider runs, follow the [frontend configuration](frontend/README.md)
  and [backend configuration](backend/README.md).

#### Native commands with GNU Make

From the repository root, run `make setup` to install dependencies and apply database
migrations. Run `make dev-backend` and `make dev-frontend` in separate terminals.
Run `make verify` for lint, typecheck, tests, and a production frontend build.

#### Native commands with PowerShell alone

In the first terminal, from the repository root, install and start Django.

```powershell
cd backend
py -3.14 -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements-dev.txt
.\.venv\Scripts\python.exe manage.py migrate --noinput
.\.venv\Scripts\python.exe manage.py runserver 127.0.0.1:8000
```

In the second terminal, from the repository root, install and start Next.js.

```powershell
cd frontend
npm ci
npm run dev -- --hostname localhost
```

Open [Demo Mode](http://localhost:3000/demo). The [Django readiness endpoint](http://localhost:8000/api/v1/health/ready)
should return HTTP 200 with `"database": "ok"`.

## Deployment

The frontend and API deploy independently. See the [Render deployment runbook](docs/10_RENDER_DEPLOYMENT_RUNBOOK.md)
for hosting, production PostgreSQL, and readiness checks. To deploy the existing Render API,
install and authenticate the Render CLI, then run `make deploy-render RENDER_SERVICE_ID=srv-...`
from the repository root. The command waits for Render to finish deploying the service's
configured Git branch. The Blueprint lives in [`render.yaml`](render.yaml).

See [implementation status](IMPLEMENTATION_STATUS.md) for verified delivery and known gaps.

## Monorepo target

```text
OpsPilot-AI/
├── frontend/
├── backend/
├── docs/
├── AGENTS.md
├── Makefile
├── compose.yaml
└── render.yaml
```

The frontend and backend are independent deployable services even though they share one Git repository.

## Plan order

Read:

1. `START_HERE.md`
2. `AGENTS.md`
3. `docs/00_BOOTSTRAP_FROM_SCRATCH.md`
4. `docs/01_PRODUCT_ARCHITECTURE.md`
5. `docs/02_FRONTEND_PART_1_BUILD_NOW.md`
6. `docs/03_FRONTEND_PART_2_AUTH_AND_LIVE_API.md`
7. `docs/04_BACKEND_PART_1_DJANGO_FOUNDATION.md`
8. `docs/05_BACKEND_PART_2_WORKFLOW_ENGINE.md`
9. `docs/06_END_TO_END_AND_DEPLOYMENT.md`
10. `docs/07_WINDOWS_TESTING_AND_SECURITY.md`
11. `docs/08_OFFICIAL_REFERENCE_CHECKLIST.md`
12. `docs/09_DELIVERY_INITIATIVES_AND_RELEASE_GATES.md`
13. `docs/10_RENDER_DEPLOYMENT_RUNBOOK.md`
14. `docs/11_LIVE_MODE_BYOK_PROVIDER_INTEGRATIONS.md`
15. `docs/12_OBSERVABLE_WORKFLOWS_AND_MODEL_CONNECTIONS.md`

## Scope discipline

Frontend Part 1 intentionally delivers more than half of the visible product and should be completed before backend implementation.

Do not display unfinished future features in navigation.
