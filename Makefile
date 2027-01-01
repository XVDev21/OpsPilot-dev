.DEFAULT_GOAL := help

ifeq ($(OS),Windows_NT)
PYTHON ?= py -3.14
BACKEND_PYTHON := .venv\Scripts\python.exe
VENV_EXECUTABLE := backend/.venv/Scripts/python.exe
FRONTEND_DEV = $(NPM) --prefix frontend run dev --
FRONTEND_BUILD = $(NPM) --prefix frontend run build
else
PYTHON ?= python3.14
BACKEND_PYTHON := .venv/bin/python
VENV_EXECUTABLE := backend/.venv/bin/python
# The Webpack metadata loader fails on apostrophes in the checkout path.
FRONTEND_DEV = cd frontend && $(NPM) exec --no -- next dev --turbopack
FRONTEND_BUILD = cd frontend && $(NPM) exec --no -- next build --turbopack
endif

NPM ?= npm
RENDER ?= render
COMPOSE ?= docker compose

.PHONY: help start stop restart status logs setup install install-frontend install-backend migrate dev-frontend dev-backend lint typecheck test build verify deploy-render

help:
	@echo "start          Build and start Docker services, then wait for readiness"
	@echo "stop           Stop Docker services and retain local data"
	@echo "restart        Restart the stack and wait for readiness"
	@echo "status         Show Docker service status"
	@echo "logs           Follow Docker logs (optional SERVICE=frontend, backend, or db)"
	@echo "setup          Install dependencies and apply database migrations"
	@echo "dev-frontend   Start Next.js on localhost:3000"
	@echo "dev-backend    Start Django on localhost:8000"
	@echo "migrate        Apply Django migrations to the configured database"
	@echo "verify         Run lint, typecheck, tests, and the frontend build"
	@echo "deploy-render  Deploy the Render API with RENDER_SERVICE_ID set"

start:
	$(COMPOSE) up --build --wait --wait-timeout 180

stop:
	$(COMPOSE) down

restart:
	$(MAKE) stop
	$(MAKE) start

status:
	$(COMPOSE) ps --all

logs:
	$(COMPOSE) logs --follow $(SERVICE)

setup: install
	$(MAKE) migrate

install: install-frontend install-backend

install-frontend:
	$(NPM) --prefix frontend ci

install-backend: $(VENV_EXECUTABLE)
	cd backend && "$(BACKEND_PYTHON)" -m pip install -r requirements-dev.txt

$(VENV_EXECUTABLE):
	$(PYTHON) -m venv backend/.venv

migrate:
	cd backend && "$(BACKEND_PYTHON)" manage.py migrate --noinput

dev-frontend:
	$(FRONTEND_DEV) --hostname localhost

dev-backend:
	cd backend && "$(BACKEND_PYTHON)" manage.py runserver 127.0.0.1:8000

lint:
	$(NPM) --prefix frontend run lint
	cd backend && "$(BACKEND_PYTHON)" -m ruff format --check .
	cd backend && "$(BACKEND_PYTHON)" -m ruff check .

typecheck:
	$(NPM) --prefix frontend run typecheck

test:
	$(NPM) --prefix frontend test
	cd backend && "$(BACKEND_PYTHON)" -m pytest

build:
	$(FRONTEND_BUILD)

verify:
	$(MAKE) lint
	$(MAKE) typecheck
	$(MAKE) test
	$(MAKE) build

deploy-render:
	$(if $(strip $(RENDER_SERVICE_ID)),,$(error Set RENDER_SERVICE_ID to the Render API service ID))
	$(RENDER) deploys create "$(RENDER_SERVICE_ID)" --wait
