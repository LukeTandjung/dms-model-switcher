# Optional Cloudflare workflow pooling

Use [cf-workflow-pool](https://github.com/dmmulroy/cf-workflow-pool) only when a
project needs pre-started Cloudflare Workflow instances. It is not installed by
this template. Ordinary local jobs do not require Cloudflare, and an in-memory
state machine is not durable workflow execution.

## Add it when needed

1. Confirm the project needs Cloudflare Workflows and identify its deployment
   account, stage, ownership, and cost limits. Installation does not authorize
   deployment or warming a pool.
2. Select and record an exact upstream commit. At the reviewed commit
   `73e0f2f5d3b72d85a17384638716c4b0490e16aa`, `packages/wf-pool/package.json`
   declares `@cf-workflow-pool/wf-pool` private at version `0.0.0`. Do not
   invent an npm installation command or install the monorepo root as a package.
3. Check whether upstream now publishes a supported package. If not, vendor the
   library's source into `workspaces/workflow-pool/`, retaining its license and
   recording the source commit, copied paths, and local changes. Inspect the
   chosen revision's dependency and licensing requirements before copying.
4. Register the new Deno workspace member and its public exports (`.` and
   `./http`). Translate upstream `catalog:` dependencies into explicit
   Deno-managed versions; do not introduce a pnpm workspace or copy the upstream
   application's task graph. Preserve internal source imports and document any
   Deno compatibility patches.
5. Align the library, Effect, and Alchemy versions as one tested graph. The
   reviewed upstream baseline uses Effect `4.0.1` and Alchemy `2.0.0-beta.81`.
   This template uses Effect `4.0.5` with matching platform peers; check the
   library against that graph before adding it. A semver range alone is not
   evidence that the integration works.
6. Keep pool definitions/shareable schemas separate from host-only workflow
   bodies. Bind bodies, the registry, and its coordinator in the Cloudflare
   host's composition root. Keep Cloudflare types and deployment wiring out of
   pure domain code.
7. Typecheck and run local tests before proposing a deployment. Test dispatch
   with a stable idempotency key, status decoding, retries, and uncertain
   outcomes. A real Cloudflare integration test requires explicit authorization
   and a named stage.

## Operational constraints

- Warm pools create billable resources. Do not call `warmUp` during scaffolding,
  shell startup, dependency checks, or ordinary tests.
- Each warmed instance is used once. Pre-started does not guarantee a resident
  isolate.
- Check the selected revision's idempotency retention and
  coordinator-unavailable behavior. Do not claim unconditional exactly-once
  execution.
- Preserve transaction/outbox ownership for database mutations and required
  effects. Workflow pooling does not make separate database and network
  operations atomic.
- Never run deploy/destroy commands as part of `deno task check` or `test`.

Credit:
[Dillon Mulroy's cf-workflow-pool](https://github.com/dmmulroy/cf-workflow-pool).
