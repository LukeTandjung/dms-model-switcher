/**
 * Cognitive Complexity, following Sonar's white paper.
 *
 * ts-pattern's match(...).with(...).otherwise()/exhaustive chain is treated as
 * one switch: the match adds one structural increment and branch callbacks are
 * transparent scopes nested inside it. Individual `.with()` calls do not add
 * complexity.
 */

export const MAX_COGNITIVE_COMPLEXITY = 15;

type FunctionNode =
  | Deno.lint.ArrowFunctionExpression
  | Deno.lint.FunctionDeclaration
  | Deno.lint.FunctionExpression;

interface FunctionState {
  node: FunctionNode;
  name?: string;
  complexity: number;
  nesting: number;
  recursive: boolean;
}

function propertyName(node: Deno.lint.Node | null): string | undefined {
  if (node?.type !== "MemberExpression" || node.computed) return undefined;
  return node.property.type === "Identifier" ? node.property.name : undefined;
}

function isTsPatternHandler(node: FunctionNode): boolean {
  if (node.type === "FunctionDeclaration") return false;
  const parent = node.parent;
  if (parent?.type !== "CallExpression" || !parent.arguments.includes(node)) {
    return false;
  }
  if (
    !["with", "when", "otherwise"].includes(
      propertyName(parent.callee) ?? "",
    )
  ) return false;

  let expression: Deno.lint.Node = parent;
  while (
    expression.type === "CallExpression" &&
    expression.callee.type === "MemberExpression"
  ) {
    expression = expression.callee.object;
  }
  return expression.type === "CallExpression" && isTsPatternMatch(expression);
}

function isTsPatternMatch(node: Deno.lint.CallExpression): boolean {
  if (node.callee.type === "Identifier") return node.callee.name === "match";
  return propertyName(node.callee) === "match";
}

function functionName(node: FunctionNode): string | undefined {
  if ("id" in node && node.id?.type === "Identifier") return node.id.name;
  const parent = node.parent;
  if (
    parent?.type === "VariableDeclarator" && parent.id.type === "Identifier"
  ) {
    return parent.id.name;
  }
  if (
    parent?.type === "MethodDefinition" && parent.key.type === "Identifier"
  ) {
    return parent.key.name;
  }
  return undefined;
}

function isDirectRecursiveCall(
  node: Deno.lint.CallExpression,
  name: string,
): boolean {
  if (node.callee.type === "Identifier") return node.callee.name === name;
  return node.callee.type === "MemberExpression" &&
    !node.callee.computed &&
    node.callee.object.type === "ThisExpression" &&
    node.callee.property.type === "Identifier" &&
    node.callee.property.name === name;
}

function pluginRule(): Deno.lint.Rule {
  return {
    create(context) {
      const functions: FunctionState[] = [];
      const transparentHandlers = new Set<FunctionNode>();
      const elseIfs = new Set<Deno.lint.IfStatement>();
      const current = () => functions.at(-1);
      const increment = (includeNesting = true) => {
        const state = current();
        if (state) state.complexity += 1 + (includeNesting ? state.nesting : 0);
      };
      const enterNestedStructure = () => {
        increment();
        const state = current();
        if (state) state.nesting++;
      };
      const leaveNestedStructure = () => {
        const state = current();
        if (state) state.nesting--;
      };
      const enterFunction = (node: FunctionNode) => {
        if (isTsPatternHandler(node) && current()) {
          transparentHandlers.add(node);
          current()!.nesting++;
          return;
        }
        functions.push({
          node,
          name: functionName(node),
          complexity: 0,
          nesting: 0,
          recursive: false,
        });
      };
      const leaveFunction = (node: FunctionNode) => {
        if (transparentHandlers.delete(node)) {
          current()!.nesting--;
          return;
        }
        const state = functions.pop();
        if (!state) return;
        const complexity = state.complexity + (state.recursive ? 1 : 0);
        if (complexity > MAX_COGNITIVE_COMPLEXITY) {
          context.report({
            node: state.node,
            message:
              `Cognitive Complexity is ${complexity}; maximum allowed is ${MAX_COGNITIVE_COMPLEXITY}. See scripts/cognitive-complexity.md for scoring and remediation.`,
          });
        }
      };

      return {
        ArrowFunctionExpression: enterFunction,
        "ArrowFunctionExpression:exit": leaveFunction,
        FunctionDeclaration: enterFunction,
        "FunctionDeclaration:exit": leaveFunction,
        FunctionExpression: enterFunction,
        "FunctionExpression:exit": leaveFunction,

        IfStatement(node) {
          // An `else if` is a continuation, not another nested structure.
          const isElseIf = node.parent?.type === "IfStatement" &&
            node.parent.alternate === node;
          if (isElseIf) {
            // Leave the preceding `if` before measuring its continuation.
            const state = current();
            if (!state) return;
            state.nesting--;
            increment(false);
            state.nesting++;
            elseIfs.add(node);
          } else enterNestedStructure();
          if (node.alternate && node.alternate.type !== "IfStatement") {
            increment(false);
          }
        },
        "IfStatement:exit"(node) {
          leaveNestedStructure();
          // Restore the preceding `if`'s nesting until its exit visitor runs.
          const state = current();
          if (elseIfs.delete(node) && state) state.nesting++;
        },
        ForStatement: enterNestedStructure,
        "ForStatement:exit": leaveNestedStructure,
        ForInStatement: enterNestedStructure,
        "ForInStatement:exit": leaveNestedStructure,
        ForOfStatement: enterNestedStructure,
        "ForOfStatement:exit": leaveNestedStructure,
        WhileStatement: enterNestedStructure,
        "WhileStatement:exit": leaveNestedStructure,
        DoWhileStatement: enterNestedStructure,
        "DoWhileStatement:exit": leaveNestedStructure,
        SwitchStatement: enterNestedStructure,
        "SwitchStatement:exit": leaveNestedStructure,
        CatchClause: enterNestedStructure,
        "CatchClause:exit": leaveNestedStructure,
        ConditionalExpression: enterNestedStructure,
        "ConditionalExpression:exit": leaveNestedStructure,

        LogicalExpression(node) {
          if (node.operator === "??") return;
          const parent = node.parent;
          if (
            parent?.type !== "LogicalExpression" ||
            parent.operator !== node.operator
          ) increment(false);
        },
        BreakStatement(node) {
          if (node.label) increment(false);
        },
        ContinueStatement(node) {
          if (node.label) increment(false);
        },
        CallExpression(node) {
          if (isTsPatternMatch(node)) increment();
          const state = current();
          if (state?.name && isDirectRecursiveCall(node, state.name)) {
            state.recursive = true;
          }
        },
      };
    },
  };
}

const plugin: Deno.lint.Plugin = {
  name: "canonical-index",
  rules: {
    "cognitive-complexity": pluginRule(),
  },
};

export default plugin;
