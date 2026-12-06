import plugin, {
  MAX_COGNITIVE_COMPLEXITY,
} from "./cognitive-complexity-plugin.ts";

function lint(source: string): Deno.lint.Diagnostic[] {
  return Deno.lint.runPlugin(
    plugin,
    "fixture.ts",
    source,
  );
}

Deno.test("allows complexity at the threshold", () => {
  const decisions = Array.from(
    { length: MAX_COGNITIVE_COMPLEXITY },
    (_, index) => `if (values[${index}]) act();`,
  ).join("\n");
  const diagnostics = lint(`function acceptable(values: boolean[]) {
    ${decisions}
  }`);

  if (diagnostics.length !== 0) {
    throw new Error(
      `expected no diagnostic, got ${JSON.stringify(diagnostics)}`,
    );
  }
});

Deno.test("reports complexity above the threshold", () => {
  const decisions = Array.from(
    { length: MAX_COGNITIVE_COMPLEXITY + 1 },
    (_, index) => `if (values[${index}]) act();`,
  ).join("\n");
  const diagnostics = lint(`function tooComplex(values: boolean[]) {
    ${decisions}
  }`);

  if (diagnostics.length !== 1) {
    throw new Error(
      `expected one diagnostic, got ${JSON.stringify(diagnostics)}`,
    );
  }
  if (!diagnostics[0].message.includes("is 16")) {
    throw new Error(`unexpected message: ${diagnostics[0].message}`);
  }
});

Deno.test("treats a ts-pattern chain as one nested switch", () => {
  const diagnostics = lint(`function classify(value: unknown) {
    return match(value)
      .with("a", () => {
        if (ready) {
          while (pending) act();
        }
      })
      .with("b", () => act())
      .otherwise(() => act());
  }`);

  if (diagnostics.length !== 0) {
    throw new Error(
      `expected no diagnostic, got ${JSON.stringify(diagnostics)}`,
    );
  }
});

Deno.test("does not charge each ts-pattern branch as another decision", () => {
  const branches = Array.from(
    { length: MAX_COGNITIVE_COMPLEXITY + 5 },
    (_, index) => `.with(${index}, () => ${index})`,
  ).join("\n");
  const diagnostics = lint(`const classify = (value: number) =>
    match(value)
      ${branches}
      .exhaustive();`);

  if (diagnostics.length !== 0) {
    throw new Error(
      `expected no diagnostic, got ${JSON.stringify(diagnostics)}`,
    );
  }
});

Deno.test("charges direct recursion once, including this.method()", () => {
  const repeatedCalls = Array.from(
    { length: MAX_COGNITIVE_COMPLEXITY + 5 },
    () => "this.recur();",
  ).join("\n");
  const diagnostics = lint(`class Example {
    recur() {
      ${repeatedCalls}
    }
  }`);

  if (diagnostics.length !== 0) {
    throw new Error(
      `expected recursion to cost one, got ${JSON.stringify(diagnostics)}`,
    );
  }
});

Deno.test("does not count null-coalescing as a logical sequence", () => {
  const expressions = Array.from(
    { length: MAX_COGNITIVE_COMPLEXITY + 1 },
    (_, index) => `values[${index}] ?? fallback`,
  ).join(";\n");
  const diagnostics = lint(`function coalesce(values: unknown[]) {
    ${expressions};
  }`);

  if (diagnostics.length !== 0) {
    throw new Error(
      `expected ?? to be free, got ${JSON.stringify(diagnostics)}`,
    );
  }
});

Deno.test("else-if continuations do not accumulate nesting", () => {
  const branches = Array.from(
    { length: MAX_COGNITIVE_COMPLEXITY },
    (_, index) =>
      `${index === 0 ? "if" : "else if"} (value === ${index}) act();`,
  ).join("\n");
  const diagnostics = lint(`function classify(value: number) {
    ${branches}
  }`);

  if (diagnostics.length !== 0) {
    throw new Error(
      `expected a flat else-if chain, got ${JSON.stringify(diagnostics)}`,
    );
  }
});
