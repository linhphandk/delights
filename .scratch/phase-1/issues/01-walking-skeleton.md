# 01: Walking skeleton

**What to build:** The full stack stands up with one command: `docker compose up` starts the Rust backend, Postgres, and Keycloak (with a checked-in realm config); the SPA shell loads, calls a health endpoint on the Rust API through an orval-generated typed client, and displays the response. GitHub Actions boots the same stack in CI and runs a Playwright smoke test proving the SPA→API round-trip.

**You build:** Run the stack locally; take your first tour of Keycloak's admin console (realm, clients, users) — this is your learning ground for later tickets.

**Agent builds:** Everything — this ticket is pure scaffolding.

**Blocked by:** None (can start immediately).

**Status:** ready-for-agent

- [ ] `docker compose up` brings up backend, Postgres, and Keycloak from a clean checkout
- [ ] SPA shell renders and shows a live response from the Rust API via the orval client
- [ ] OpenAPI contract is served by the backend and generates the SPA client in one command
- [ ] GitHub Actions runs the compose stack and a Playwright smoke test green, offline
- [ ] Danish is the default UI locale with strings externalized from day one
