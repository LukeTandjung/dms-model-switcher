# Project Skeleton

A private GitHub template for Luke T's polyglot personal projects.

## Tool ownership

- **Deno** owns TypeScript dependencies, formatting, linting, checks, and tests.
- **Cargo** owns Rust dependencies, checks, and tests.
- **devenv** provides repository tools, PostgreSQL, and cross-ecosystem tasks.
- **Nix** pins the repository-scoped devenv executable.

## Layout

```text
crates/                 Rust workspace crates
workspaces/postgres/    Shared PostgreSQL infrastructure
workspaces/migrations/  Central migration composition
workspaces/services/    TypeScript Effect services
ast-grep-rules/         Repository-specific structural rules
```

## Getting started

Enter the development environment:

```bash
direnv allow
```

Install the pinned TypeScript dependencies (Deno owns `deno.lock`):

```bash
deno install --frozen
```

Run all checks and tests:

```bash
devenv tasks run project:check
devenv tasks run project:test
```

The pre-commit checks reject TypeScript and JavaScript functions whose
[Cognitive Complexity exceeds 15](scripts/cognitive-complexity.md). The guide
describes the scoring rules and practical ways to reduce a score.

## Effect tooling

| Tool                              | Role                                                                           |
| --------------------------------- | ------------------------------------------------------------------------------ |
| `effect-solutions` 0.5.3          | Offline pattern lookup; installed by devenv from a hash-pinned archive         |
| `@maple-dev/effect-orm` 0.7.0     | PostgreSQL queries and typed result decoding in adapters; replaces Zapatos     |
| `@typeonce/effect-machine` 0.40.0 | Explicit stateful lifecycles; not a replacement for Quint or durable workflows |
| Alchemy 2.0.0-beta.81             | Infrastructure definitions and CLI; not activated by installing the template   |
| Vendored anti-slop                | Generic and Effect-specific Oxlint rules for `workspaces/`                     |
| cf-workflow-pool                  | Optional [integration recipe](docs/cloudflare-workflow-pool.md); not installed |

The application dependencies use Effect 4.0.5 and its matching Node platform
peer. Alchemy is a prerelease: upgrade it and its Effect integrations together
and validate the graph. There are no cloud credentials, resource definitions, or
automatic deployments in this template.

```bash
effect-solutions list
effect-solutions show services-and-layers error-handling
deno task alchemy --help
deno task lint:anti-slop
deno task typecheck
```

**Deno remains the TypeScript toolchain.** Alchemy's CLI requires Node APIs not
provided by Deno, so its Deno task invokes the Deno-installed package with Node.
devenv supplies Node for CLI compatibility (also used by Oxlint's JS plugin
host), not as a replacement application runtime or package manager. No
npm/Bun/pnpm workspace or second lockfile is needed.

Deno may report a skipped `workerd` install script. Do not approve all
dependency scripts automatically. Before using a local Cloudflare runtime,
review and approve only that package's script if needed. Dependency installation
and CLI help are not proof that local Workers or a deployed workflow function
correctly.

Anti-slop's source, license, and revision record live in
`tools/oxlint/anti-slop/`. The existing Deno cognitive-complexity plugin remains
active for tooling scripts; application workspaces also receive anti-slop
checks. Oxlint and `@oxlint/plugins` are pinned to the same version. Do not
overwrite vendored customizations on update.

`deno task typecheck` checks the dependency imports and workspace source. The
empty-workspace lint success is not evidence that a rule catches violations;
exercise the plugins when changing their configuration.

`nix/effect-solutions.nix` is self-contained so generated projects do not need a
live dependency on Luke's personal Nix flake. Keep its version and hash together
when upgrading the CLI.

Add implementations only when the project needs them; the initial repository
contains infrastructure boundaries without example application code.
