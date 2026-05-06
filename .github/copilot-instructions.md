# Saleor AI Coding Instructions

- Saleor is a Django + GraphQL backend; key areas are `saleor/<app>/`, `saleor/graphql/`, `saleor/core/`, and `saleor/*/lock_objects.py`.
- Runtime pieces are PostgreSQL, Redis, Celery, and an ASGI Django app; webhook/event dispatch must go through `saleor.core.utils.events.call_event`, not manager methods.
- For multi-step writes, use `traced_atomic_transaction()` and row locks via app-specific helpers such as `saleor/product/lock_objects.py` and `saleor/page/lock_objects.py`.
- Prefer atomic patterns: `F()` updates, `update_or_create()` with unique lookup fields, and `select_for_update()` for read-modify-write flows.

## GraphQL conventions
- New types, fields, mutations, and inputs must include `ADDED_IN_{VERSION}`; check the latest git tag for the branch version.
- Declare authorization with `Meta.permissions`; avoid duplicate permission checks inside `perform_mutation`.
- Each mutation gets its own error class; return the created/updated object from the mutation payload.
- Use dataloader-style resolvers for relations, keep descriptions exhaustive, and regenerate schema with `uv run poe build-schema` after GraphQL changes.
- For complex input objects, prefer Pydantic models and map validation errors with `pydantic_to_validation_error`.
- Limit list inputs to 100 items unless a feature explicitly requires otherwise; if a field has `limit`, update `saleor/graphql/query_cost_map.py`.

## Search/indexing changes
- When search vectors change, add a data migration that marks rows dirty.
- Follow the repo pattern: task in `saleor/<app>/migrations/tasks/saleor<version>.py`, batch updates with lock helpers, then a `post_migrate` migration.

## Development workflow
- Setup: `uv sync`, copy `.env.example` to `.env`, and start local services with `docker compose up db dashboard cache mailpit`.
- Run the API with `uv run poe start`; run workers/scheduler with `uv run poe worker` and `uv run poe scheduler`.
- Migrate with `uv run poe migrate`, populate demo data with `uv run poe populatedb`, and build GraphQL schema with `uv run poe build-schema`.
- Tests use `pytest` through `uv run poe test`; default runs use `--reuse-db`, and single tests are faster with `-n0`.
- Pytest is configured with xdist and pytest-socket, so avoid external network calls unless explicitly allowed.

## Test and code style
- Keep tests flat and small; prefer given/when/then, fixtures over mocks, and separate query/mutation files when testing API behavior.
- When asserting GraphQL errors, check both `len(response["errors"])` and the message/code; compare JSON with `json.loads()`.
- Use `on_delete` explicitly on ForeignKeys and preserve existing app conventions instead of introducing new architectural patterns.
