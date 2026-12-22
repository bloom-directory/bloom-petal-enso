# Enso Petal

Implement and review this package against the Bloom petal conventions
documented in the `bloom-petal-development` skill.
Never run a live-money swap without explicit user authorization.

## Development skill

Petals are authored against the `bloom-petal-development` skill. It is
vendored at `.agents/skills/bloom-petal-development/SKILL.md`, byte for byte
from the contract crate of the pinned Petal CLI (`v0.2.0`, commit
`f06f82cb1bd64e9e7764b2c76dc6fb6499ca30ae`), so it is available offline and
matches that CLI. Its directory carries the skill's name, as the Agent Skills
format requires. Load it into your agent before extending this Petal. It is
part of the Petal package, so editing or refreshing it changes the package
hash; Bloom does not serve it under `/petals/enso/`.

## Route/controller/module shape

- Treat `route/files/**/*.rs` as controllers. Each route file owns its route
  parameters, list/read/write selection, endpoint hint, small response
  projection, and route-specific error conversion.
- Do not add a catch-all router, service layer, or route-facing façade under
  `route/src/`. In particular, do not dispatch endpoint behavior through string
  values such as `session_view(ctx, "route")` or helpers named after one route.
- Keep route-local facts in the route file: one-off store paths, child lists,
  public JSON projections, and single-endpoint Markdown rendering.
- Route controllers may call typed domain operations for substantial reusable
  behavior. Route discovery, simulation, outbox confirmation, settlement
  inspection, locking, persistence, protocol DTOs, and public-data sanitization
  belong in focused modules under `route/src/`.
- Keep the Bloom host implementation in `route/src/runtime.rs`. Domain modules
  depend on its `Host` trait so workflow behavior remains unit-testable.
- Route files should use the canonical `petal` SDK helpers directly. Do not copy
  framework, WIT, SDK, or builder code into this repository.
- If a module begins to look like an index of route handlers, move the
  endpoint-specific composition back into `route/files/`.
- After changing route or domain code, run
  `scripts/check-route-architecture.sh`, route tests and Clippy,
  `scripts/build.sh`, and `scripts/petal.sh check`.

## Domain context

This petal wraps the Enso Shortcuts API (`api.enso.finance`) for DeFi route
discovery. The original implementation lived in the bloom monorepo as
`bloom-defi` (domain crate) + `bloom-vfs/src/handlers/defi.rs`
(VFS handler).

Key differences from the monorepo:
- HTTP is synchronous via `petal::sdk::http_fetch`, not async `reqwest`.
- Token symbol resolution uses a static table in `input.rs` instead of
  `bloom_proto::tokens`. Expand it as needed.
- Amount decimal scaling is simplified — see `workflow::parse_amount`.
- Simulation uses `eth_call` via `chain_read`, not a separate Quoter endpoint.

## Account-scoped routes

Operations use `/petals/enso/intents/<wallet>/<index>/`; service credentials use the global `/petals/enso/settings/` routes. Bloom resolves the explicit adjacent wallet and canonical numbered index from its live authenticated account projection, then supplies trusted `bloom.wallet` and `bloom.account`. Every index, including 0, has a uniform private store for account state. The manifest shares only the exact service credential keys through the package-global store. Public metadata and documentation remain unscoped. Old packages and custom packages require a separate update; no legacy account-0 storage or old-host fallback is supported. The core wallet tree remains `/wallets/<wallet>/<index>/`.
