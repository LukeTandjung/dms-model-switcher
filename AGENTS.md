# Repository Responsibilities

This is a polyglot monorepo. Keep each concern within the tool that owns it; do
not introduce a second task graph for the same ecosystem.

## Deno

Deno owns the TypeScript workspace, dependencies, formatting, linting,
type-checking, and tests.

- Workspace members live under `workspaces/`.
- Shared TypeScript infrastructure packages live directly under `workspaces/`.
- Effect services live under `workspaces/services/`.
- Run workspace-wide TypeScript checks and tests through root `deno.json` tasks.
- Deno tasks also run the vendored anti-slop Oxlint rules for application
  workspaces. The existing Deno cognitive-complexity plugin owns linting of
  tooling scripts.
- Pin language dependencies in `deno.json` and commit `deno.lock`; keep Oxlint
  and `@oxlint/plugins` at the same exact version. Do not install an npm
  anti-slop package.
- Do not add Turborepo or Node package-manager workspace manifests.

## Cargo

Cargo owns the Rust workspace, dependencies, builds, checks, and tests.

- The root `Cargo.toml` owns the workspace.
- Rust crates live under `crates/`.
- Run Rust commands from the repository root.

## devenv and Nix

- devenv owns repository tools, local services, and cross-ecosystem task
  composition.
- Nix pins devenv and supports reproducible build or deployment artifacts.
- `flake.nix` must not define the development shell.
- Keep development dependencies in devenv and language dependencies in Deno or
  Cargo.

## PostgreSQL

`workspaces/postgres/` owns shared connectivity and the generic migration
runner. Each service owns its migration assets. `workspaces/migrations/` is the
single executable composition point that registers and runs service migrations.

`@maple-dev/effect-orm` owns typed PostgreSQL queries and result decoding. Keep
schema/query definitions and database mapping inside service adapters; expose
application-owned persistence ports. There is no repository layer or Zapatos
pipeline. Apply service-owned migrations through the central runner. Do not
introduce a second migration owner merely because the ORM includes migration
tools.

## Effect tooling

- Use `effect-solutions list` and `effect-solutions show <topic>` for focused
  pattern lookup. Verify APIs against the installed Effect version, not the
  CLI's examples alone.
- Use `@typeonce/effect-machine` for lifecycles that benefit from explicit
  states and events. It does not replace Quint specifications or durable
  workflow execution.
- Alchemy owns cloud infrastructure definitions, not the repository task graph.
  Do not deploy, destroy, authenticate, or create cloud resources during checks.
- Cloudflare workflow pooling is opt-in; follow
  `docs/cloudflare-workflow-pool.md`. Do not assume the private upstream
  workspace package exists on npm.

## Architecture and readability hygiene

- `deslop-please` (`nix/deslop-please.nix`, pinned to
  `LukeTandjung/deslop-please`) enforces module-level structural invariants
  (`module-cycle`, `tangle`, `field-leak`, `shallow-module`, `wide-directory`,
  `long-file`) across Deno TypeScript workspaces, Effect `Context.Service` /
  `Layer` graphs, and Cargo crates as part of `devenv tasks run project:check`.
- `.agents/skills/codehygiene/` provides the repository-scoped `codehygiene`
  skill (`weights.npz` + `behavioral.wsp`) for offline touched-diff structural
  and control-flow readability checks
  (`python3 .agents/skills/codehygiene <files> --pack behavioral --check --no-color --no-update-check`).
  Keep `codehygiene` scoped to newly written or modified files rather than
  full-repository sweeps.

## Service deployment

TypeScript backend services form a modular monolith by default and may share one
container. The frontend is always built as a standalone container. Preserve
explicit service boundaries so deployment topology does not determine business
architecture.
