# Backend code is arranged by feature (kit/, auth/), each feature hexagonal inside

The delights-back crate is organized by feature folder — `src/kit/`, `src/auth/` — rather than by layer (`domain/`, `adapters/`, `api.rs`). Each feature folder keeps the hexagonal rule internally: `core.rs` is pure domain (no axum, Diesel, or IO types) and owns the ports; the technology adapters (`postgres.rs`, `keycloak.rs`) and the routes (`api.rs`) sit beside it inside the folder.

Why: locality. A kit change touches `src/kit/` alone, and the founder navigates the code by feature. The layer arrangement scattered every change across three directories, and the dependency rule it made visible in the tree lives instead inside each folder, enforced by review.

## Considered Options

- Layer-first (`domain/`, `adapters/`, `api.rs`) — reversed: scatters features as they grow
- One monorepo-wide `shared/` domain — deferred: only when a second context genuinely needs shared vocabulary

## Consequences

- **The import rule**: a feature may import another only through that feature's `mod.rs` public interface, never its internals. `kit/` imports `auth::AccountId` by id only.
- **Scaling path**: features stay flat until ~6; truly shared, stable types then earn a curated `shared/`; folders that always change together group into contexts (e.g. `marketplace/` for listings + applications, Phase 2). Each step is mechanical when it happens.
- Cross-feature decisions (e.g. publish gating on a verified-email claim) live in the feature that owns the decision and consume the other feature's exported types.
