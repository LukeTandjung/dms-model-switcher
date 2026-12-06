# Vendored anti-slop

- Source: https://github.com/dmmulroy/anti-slop
- Commit: `13909c9e07590f5a85d93c62712259fe14a883f7`
- Copied path: `skills/install-anti-slop/assets/anti-slop/`
- Destination: `tools/oxlint/anti-slop/`
- Entry points: `index.ts`, `effect/index.ts`
- License: upstream MIT license in `LICENSE`; nested Stylistic license and
  provenance are retained in `vendor/eslint-stylistic/`.

The plugin source is unchanged. Root `.oxlintrc.json` enables all generic rules,
the native accumulating-spread rule, and all opt-in Effect rules.
`deno task lint:anti-slop` checks `workspaces/`; existing tooling scripts remain
under Deno lint and the cognitive-complexity plugin. The vendored plugin is
excluded from project formatting, linting, and test discovery.

Update by staging a new upstream revision separately, reviewing the changes,
and preserving local configuration/customizations. Do not overwrite this tree
with an unreviewed installer or install an unofficial npm anti-slop package.
