#!/usr/bin/env node
// Moves requests sent with dataOrThrow(makeGraphqlRequest(…)) to hasuraDataOrThrow, and names what it leaves for a person.
// usage: node server/firebase/functions/scripts/move_requests_to_hasura_data_or_throw.mjs   (any cwd, after `npm ci`)
import { globSync, readFileSync, writeFileSync } from "node:fs";
import path from "node:path";
import ts from "typescript";

const SRC_DIR = path.resolve(import.meta.dirname, "../src");
const TRANSPORT = path.join(SRC_DIR, "platform/hasura/hasura_data_or_throw");
const OLD_TRANSPORT = path.join(SRC_DIR, "hasura_interface");
const OLD_NAMES = ["dataOrThrow", "makeGraphqlRequest"];

for (const relativePath of globSync("**/*.ts", { cwd: SRC_DIR }).sort()) {
  const file = path.join(SRC_DIR, relativePath);
  if (file === `${OLD_TRANSPORT}.ts`) continue;

  const before = readFileSync(file, "utf8");
  const after = importsMoved(requestsMoved(before), file);

  if (after !== before) {
    writeFileSync(file, after);
    console.log(`moved     ${relativePath}`);
  }
  if (nodesOf(after).some(isOldRequest)) console.log(`by hand   ${relativePath}`);
}

function requestsMoved(source) {
  const nodes = nodesOf(source);

  return edited(source, [
    ...nodes.flatMap((node) => unwrappedRequestEdits(source, node)),
    ...nodes.flatMap((node) => namedResponseEdits(source, node)),
  ]);
}

/** `dataOrThrow(await makeGraphqlRequest({…}))` */
function unwrappedRequestEdits(source, node) {
  const [awaited] = isCallTo("dataOrThrow", node) ? node.arguments : [];
  if (!awaited || !ts.isAwaitExpression(awaited) || !isOldRequest(awaited.expression)) return [];

  const request = textOf(source, awaited.expression.arguments[0]).replace(/^ {2}/gm, "");

  return [{ node, text: `await hasuraDataOrThrow(${request})` }];
}

/** `const response = await makeGraphqlRequest({…});` whose every use is `dataOrThrow(response)` */
function namedResponseEdits(source, node) {
  if (!ts.isVariableDeclaration(node) || !ts.isIdentifier(node.name)) return [];
  if (!node.initializer || !ts.isAwaitExpression(node.initializer) || !isOldRequest(node.initializer.expression)) {
    return [];
  }

  const scope = descendantsOf(node.parent.parent.parent);
  const uses = scope.filter((n) => ts.isIdentifier(n) && n.text === node.name.text && n !== node.name);
  const isDataOfResponse = (n) => isCallTo("dataOrThrow", n) && uses.includes(n.arguments[0]);
  const dataDeclarations = scope.filter((n) => ts.isVariableDeclaration(n) && n.name.getText() === "data");
  const isMoveable = uses.every((use) => isDataOfResponse(use.parent)) &&
    dataDeclarations.every((n) => isDataOfResponse(n.initializer));
  if (!isMoveable) return [];

  const emptiedStatements = dataDeclarations.map((n) => n.parent.parent);

  return [
    { node: node.name, text: "data" },
    { node: node.initializer.expression.expression, text: "hasuraDataOrThrow" },
    ...emptiedStatements.map((statement) => ({ node: statement, text: "", takesItsLine: true })),
    ...uses
      .filter((use) => !dataDeclarations.some((n) => n.initializer === use.parent))
      .map((use) => ({ node: use.parent, text: "data" })),
  ];
}

function importsMoved(source, file) {
  const nodes = nodesOf(source);
  const identifiers = nodes.filter((n) => ts.isIdentifier(n) && !ts.isImportSpecifier(n.parent)).map((n) => n.text);
  const oldImport = nodes.find((n) =>
    ts.isImportDeclaration(n) && path.resolve(path.dirname(file), n.moduleSpecifier.text) === OLD_TRANSPORT);
  if (!oldImport || !identifiers.includes("hasuraDataOrThrow")) return source;

  const isImported = nodes.some((n) => ts.isImportSpecifier(n) && n.name.text === "hasuraDataOrThrow");
  const keptNames = oldImport.importClause.namedBindings.elements
    .map((element) => element.getText())
    .filter((name) => !OLD_NAMES.includes(name) || identifiers.includes(name));
  const importOf = (names, module) => {
    const relative = path.relative(path.dirname(file), module);

    return `import { ${names.join(", ")} } from "${relative.startsWith(".") ? relative : `./${relative}`}";`;
  };
  const imports = [
    ...(isImported ? [] : [importOf(["hasuraDataOrThrow"], TRANSPORT)]),
    ...(keptNames.length > 0 ? [importOf(keptNames, OLD_TRANSPORT)] : []),
  ];

  return edited(source, [{ node: oldImport, text: imports.join("\n"), takesItsLine: imports.length === 0 }]);
}

function edited(source, edits) {
  return edits
    .sort((a, b) => b.node.getStart() - a.node.getStart())
    .reduce((text, { node, text: replacement, takesItsLine }) => {
      const start = takesItsLine ? node.getFullStart() : node.getStart();

      return text.slice(0, start) + replacement + text.slice(node.getEnd());
    }, source);
}

function nodesOf(source) {
  return descendantsOf(ts.createSourceFile("source.ts", source, ts.ScriptTarget.Latest, true));
}

function descendantsOf(node) {
  const children = [];
  ts.forEachChild(node, (child) => {
    children.push(child, ...descendantsOf(child));
  });

  return children;
}

function isCallTo(name, node) {
  return node !== undefined && ts.isCallExpression(node) && node.expression.getText() === name;
}

function isOldRequest(node) {
  return isCallTo("makeGraphqlRequest", node);
}

function textOf(source, node) {
  return source.slice(node.getStart(), node.getEnd());
}
