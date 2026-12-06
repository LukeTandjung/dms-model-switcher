// Compile-only check: importing these types does not deploy infrastructure or run actors.
export type EffectTooling = {
  effect: typeof import("effect");
  postgres: typeof import("@maple-dev/effect-orm/postgres");
  machine: typeof import("@typeonce/effect-machine");
  alchemy: typeof import("alchemy");
};
