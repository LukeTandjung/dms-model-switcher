# Cognitive Complexity

Cognitive Complexity (SonarSource, Campbell 2023) scores a function by how hard
its control flow is to read, rather than by how many execution paths it has. The
pre-commit hook rejects a TypeScript or JavaScript function with a score
above 15.

The implementation is
[`cognitive-complexity-plugin.ts`](cognitive-complexity-plugin.ts).

## Scoring rules

- A function declaration costs 0. Its score starts at 0, not 1.
- Each break in linear flow costs 1:
  - `if` and ternary expressions;
  - each `for`, `for in`, `for of`, `while`, and `do while` loop;
  - one increment for a whole `switch`, not one per `case`;
  - each `catch`;
  - each sequence of like boolean operators, so `a && b && c` costs 1 while
    `a && b || c` costs 2;
  - a labelled `break` or `continue`; and
  - direct recursion, charged once per function.
- A structural increment costs a further 1 for every level of control flow in
  which it is nested.
- `else` and `else if` cost a flat 1. Their bodies raise the nesting level.
- The following are free: `??`, optional chaining, `try`/`finally`, early
  returns, and ordinary method or function calls.
- Nested callables, including callbacks and closures, are scored independently
  and add nothing to their enclosing function. This deliberately departs from
  the Cognitive Complexity paper and avoids penalizing readable factories and
  callback-oriented APIs merely for containing functions.

### Pattern matching

Effect `Match` chains remain ordinary calls and therefore cost 0.

This repository deliberately closes the usual `ts-pattern` gap. A chain rooted
at `match(...)` is treated like a `switch`: the chain costs one structural
increment, regardless of how many `.with()` branches it contains. Its `.with()`,
`.when()`, and `.otherwise()` callbacks are treated as branch bodies, so control
flow inside them receives the appropriate nesting penalty.

## How this differs from Cyclomatic Complexity

Cyclomatic Complexity (McCabe CC) normally starts every function at 1. An `if`,
ternary, loop, `catch`, and each non-default `case` add 1. Every `&&`, `||`,
`??`, and optional-chaining link also adds 1, with no nesting penalty.

The important differences are:

1. CC charges each `case`; Cognitive Complexity charges one whole `switch`.
2. CC charges each boolean, null-coalescing, and optional-chaining operator.
   Cognitive Complexity charges one per run of like `&&` or `||` operators and
   does not charge `??` or optional chaining.
3. Cognitive Complexity adds a nesting penalty; CC does not.

## Reducing a score

Reduce the amount of control flow a reader must hold in their head:

1. **Flatten nesting with guard clauses.** Early returns are free and allow the
   main path to remain at the function's top level.
2. **Separate sequential steps from decisions.** Extract a cohesive operation
   into a well-named function when its implementation is a distinct concept. The
   extracted function is scored independently.
3. **Replace nested conditionals with a flat dispatch.** A `switch` or
   `ts-pattern` match costs once regardless of branch count, while nested `if`
   statements accumulate nesting penalties.
4. **Move a complex predicate behind a meaningful name.** A named predicate can
   make the caller linear and explain the business rule better than a long,
   mixed `&&`/`||` expression.
5. **Keep branch bodies small.** Loops and conditionals inside an existing
   branch cost more because of nesting.

Do not split code into arbitrary one-use helpers merely to pass the threshold.
The goal is a clearer unit with named concepts, not a lower number by itself.
