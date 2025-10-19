# ============================================================

# ARCHITECTURE (HYBRID: global clients + per-module ports/adapters)

# ============================================================

# NOTE: The infrastructure services listed below are EXAMPLES.

# Replace/add them with the actual providers/services YOU choose for your project.

$ tree -a -I "**pycache**|.venv|node_modules|.git"
Backend_Humanly/
├── alembic/ # Database migrations
│ ├── versions/ # Migration files
│ ├── env.py # Alembic configuration
│ └── script.py.mako # Migration template
├── alembic.ini # Alembic main config
└── app/
├── core/ # configuration, errors, logging, wiring (DI), database
│ ├── settings/ # env vars, regions, feature flags per env
│ │ └── config.py # Pydantic settings with .env support
│ ├── database/ # SQLAlchemy setup
│ │ ├── base.py # engine, Base, SessionLocal
│ │ └── **init**.py
│ ├── di/ # binding: PORT -> chosen ADAPTER
│ ├── logging/ # format, request_id, levels
│ └── errors/ # readable domain errors
├── infra/
│ └── integrations/ # provider CLIENTS (generic wrappers)
│ ├── aws/ # EXAMPLES — swap for your chosen services
│ │ ├── s3_client.py # EXAMPLE: object storage client
│ │ ├── ses_client.py # EXAMPLE: email sending client
│ │ └── cognito_client.py # EXAMPLE: user directory/auth client
│ └── stripe/ # EXAMPLE: payments provider
│ └── payments_client.py
└── modules/ # product areas (independent)
├── example_feature/
│ ├── router.py # endpoints → delegate to service
│ ├── service.py # orchestrates business rules
│ ├── repository.py # DB persistence using SessionLocal
│ ├── models.py # SQLAlchemy models inheriting from Base
│ ├── schemas.py # API I/O contracts
│ ├── ports/ # WHAT the module needs (interfaces)
│ │ ├── file_storage.py # save/read/delete files
│ │ └── mailer.py # send templated emails
│ └── adapters/ # HOW it’s fulfilled via providers
│ ├── s3_file_storage.py # uses infra.integrations.aws.s3_client (EXAMPLE)
│ └── ses_mailer.py # uses infra.integrations.aws.ses_client (EXAMPLE)
└── another_feature/
└── ... (same pattern; define its own ports/adapters)

# ============================================================

# RULES (CRISP AND ACTIONABLE)

# ============================================================

# 1) Dependency rules (who can import whom)

# - service.py imports ONLY: ports/, repository.py, models.py, schemas.py (+ core/\* utilities).

# - adapters/ import ONLY: their matching port + infra/integrations/ clients.

# - router.py contains NO business logic; only delegates to service.

# - No cross-module imports. Modules may import core/ and infra/ — not other modules.

# - Provider SDKs (e.g., boto3/stripe) NEVER appear in services or routers; only inside infra clients or adapters.

# 2) Contracts

# - Each port declares clear actions the module needs (e.g., FileStoragePort.save(file, path) -> url).

# - Each adapter implements a specific port (prefer 1:1).

# - Provider errors are MAPPED to domain errors defined in core/errors (human-readable).

# 3) Configuration & wiring (DI)

# - Secrets/keys live in a secure store (e.g., SSM/Secrets Manager, .env for local) — never hardcoded.

# - core/di binds ports to adapters per environment, e.g.:

# ports.file_storage -> adapters.s3_file_storage

# ports.mailer -> adapters.ses_mailer

# - Switching providers MUST NOT change service.py; update bindings or adapters only.

# 4) Database & Migrations

# - All models inherit from core.database.base.Base (single source of truth)

# - Each module defines its models in models.py, importing from core.database.base

# - Database connection configured in core.settings.config with Pydantic + .env

# - Alembic manages migrations: alembic revision --autogenerate -m "description"

# - All models must be imported in alembic/env.py for auto-generation to work

# - Repository layer uses SessionLocal from core.database.base for DB operations

# - NEVER put business logic in models; models are just data structures

# 5) Observability

# - Every external call logs: request_id, action, latency, size, outcome (success/error).

# - Per-port metrics: {calls_total, success_total, error_total, timeout_total, p95_latency}.

# - Logs are readable, with enough context for support; never leak sensitive data.

# 6) Resilience & idempotency

# - Clients implement timeouts and exponential retries.

# - Circuit breaker in clients for repeated failures.

# - Side-effect operations (emails, payments) require an idempotency_key.

# - Never blind-retry payments; check current state first.

# 7) Security

# - IAM least-privilege per use case (scoped to bucket/prefix, queues, topics, etc.).

# - Validate size/type of files in service BEFORE calling the file storage port.

# - Sanitize inputs via schemas; never trust external data.

# - Environment variables in .env for local development, secure stores for production.

# 8) Naming & organization

# - \*Client => generic provider wrapper (infra/integrations).

# - \*Port => module contract (what is needed).

# - \*Adapter => concrete implementation of a port using a provider.

# - \*Service => business orchestration.

# - \*Repository => DB access (no business rules).

# - Models => SQLAlchemy classes inheriting from Base.

# 9) Testing

# - Services: unit tests with fakes/stubs of ports (no network).

# - Adapters: tests using local simulators (e.g., LocalStack) or provider test modes.

# - Contract tests: each adapter must satisfy its port (signature + behavior).

# - Router smoke tests (no business logic inside).

# - Database tests: use test database with migrations applied.

# 10) Shared vs module-specific

# - If something repeats across ≥2 modules and is NOT business-specific, move it to shared/ or core/.

# - If it’s business-specific to a module, keep it inside that module.

# 11) Errors & messages

# - Never expose raw provider errors to API clients.

# - Map to clear domain messages + a traceable code/id.

# 12) Migration workflow

# - Create models in module/models.py inheriting from Base

# - Import models in alembic/env.py

# - Generate migration: alembic revision --autogenerate -m "description"

# - Review generated migration before applying

# - Apply migration: alembic upgrade head

# - Commit both model changes AND migration files to repository

# ============================================================

# DI BINDINGS (GENERIC EXAMPLE — NO CODE)

# ============================================================

# core/di/bindings.txt (concept)

# ports.file_storage -> adapters.s3_file_storage

# ports.mailer -> adapters.ses_mailer

# ports.payments -> adapters.stripe_payments

# ports.user_directory -> adapters.cognito_users

# ============================================================

# TYPICAL FLOW (GENERIC)

# ============================================================

# POST /candidates/{id}/cv

# -> router receives request

# -> service validates input

# -> service calls ports.file_storage.save()

# -> repository writes DB link using SessionLocal

# -> service calls ports.mailer.send(template="cv_received", to=user)

# -> respond OK (each step logs/metrics via core/\*)

# ============================================================

# DATABASE CONFIGURATION

# ============================================================

# Development: PostgreSQL via Docker with settings from .env

# Production: Use secure credential stores, never hardcode secrets

# All modules share single database via core.database.base configuration

# Migrations are versioned and tracked in alembic/versions/

# ============================================================

# CLAUDE CODE WORKFLOW

# ============================================================

# - After completing any task, ALWAYS run this command to commit changes:

# git add . && git commit -m "Claude Code - $(date '+%Y-%m-%d %H:%M')"

# - This ensures all changes are tracked and committed automatically
