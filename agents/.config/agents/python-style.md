# Python Style Guide

Strictly additive rules for Python projects. Read and follow `~/.config/agents/general-style.md` first, then apply these rules on top.

## Tooling & Baseline

- Target Python 3.12+ (prefer 3.14+ where supported).
- Manage environments, dependencies, and Python versions with `uv` (`.python-version` and `pyproject.toml` own the version).
- Lint with `ruff check`, type-check with strict `basedpyright`, and test with `pytest`.

## Functions & Imports

- No nested function definitions inside functions (use inline `lambda` only for trivial no-ops or callbacks).
- No `@staticmethod`; pure helpers are module-level functions.
- No local (function-level) imports; only stub-only names under `TYPE_CHECKING` are exempt.
- Make arguments keyword-only by default. Exceptions: a database handle passed positionally to a store function, or library-mandated callback signatures.
- Extract complex `if` conditions into a named boolean on the line before. Use `match`/`case` when narrowing types or dispatching on enums or exceptions, and end every `match` with `case _:`.
- Put the short operand first in a union with a multi-line comprehension (`skipped | {...}`).
- Never mutate `sys.path` in code; run repository code with `PYTHONPATH=src` or installed console scripts.

## Types & Data Models

- Annotate every function completely to pass strict `basedpyright`.
- Never use `# type: ignore`, `# noqa`, `object` in annotations, or quoted forward-reference strings. Use `Any` only at runtime-checked boundaries with a comment noting where it is checked. Forward kwargs with `ParamSpec`. Write stubs under `typings/` for untyped libraries.
- Use `pydantic.BaseModel` for validated boundary data and configuration (plain mutable defaults `= []`/`= {}`; named `Annotated` aliases for constraints instead of `Field(ge=...)`). Use frozen `dataclass` for internal structured data. Never return anonymous tuples for structured values.
- Use `type` aliases (`type UserId = str`) for domain keys.
- Use `StrEnum` for every fixed set of string options (no `Literal` sets or loose strings). Put contract constants (such as wire versions) on the model they version.
- Use `pydantic-settings` for service and CLI configuration (nested classes with `___` env delimiter, or `[tool.<name>]` in `pyproject.toml` with `frozen=True, extra="forbid"`). Keep operator-editable data lists in YAML beside the module.
- Avoid `getattr`/`setattr` string plumbing and `__post_init__` default fixups.

## Concurrency & Batching

- Use `asyncio.TaskGroup` for concurrent I/O (pass one process-level group down; never nest groups). Use async clients in coroutines and offload blocking calls via `asyncio.to_thread`.
- Use `ProcessPoolExecutor` for CPU-bound work.
- Process background sweeps in batches; keep interactive request paths per-item.

## SQL & Databases

- Write every SQL query as one complete triple-quoted literal starting with `--sql`. Never compose SQL from fragment constants, f-strings, or generated `IN (?, ?)` lists (pass JSON text + `json_each(@ids)` in SQLite, or `= ANY(%(ids)s)` in Postgres).
- Use the driver's named parameter bindings (`@name`, `:name`, or `%(name)s`). Put multi-statement single-concern operations in one SQL string executed once.
- Fix slow queries with index-driven query shapes first.
- Handle `None` explicitly on single-row fetches; never index an unchecked row.
- Route all database access through one `Storage` boundary (`read`/`write`, one transaction per operation). Keep network calls outside transactions. In SQLite, use one writer thread and a shared reader connection.
- Before first release, keep a single schema file and recreate the database instead of maintaining migrations.

## Logging & Strings

- Log with `structlog` as plain messages with key-value fields (`logger.info("job finished", job_id=job_id)`). Never format values into log messages. Send terminal user output through the CLI library, not logs.
- Use f-strings (and `textwrap.dedent` for multi-line literals), never `%` formatting.

## LLM Prompts in Code

- Keep prompts short, plain, domain-neutral, and happy-path only (no lists of things to avoid, no examples mirroring evaluation domains).
- Pair every signature with a typed response class and a typed async wrapper method; callers never invoke raw predictors directly.
