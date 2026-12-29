#!/usr/bin/env node
// Rewrites tests that import node:test for Vitest. `npm run test:types` finds the few fakes a person still has to type.
// usage: node server/firebase/functions/scripts/move_tests_to_vitest.mjs   (any cwd)
import { globSync, readFileSync, writeFileSync } from "node:fs";
import path from "node:path";

const TEST_DIR = path.resolve(import.meta.dirname, "../test");
const NODE_TEST_IMPORT = /import \{[^}]*\} from "node:test";\n/;
const VITEST_NAMES = ["afterAll", "afterEach", "beforeAll", "beforeEach", "describe", "it", "vi"];

const REPLACEMENTS = [
  [/(?<![.\w])before\(/g, "beforeAll("],
  [/(?<![.\w])after\(/g, "afterAll("],
  [/\(t\) =>/g, "({ onTestFinished }) =>"],
  [/(?<![.\w])t\.after\(/g, "onTestFinished("],
  [/mock\.method\((.+?), ("\w+")\)/g, "vi.spyOn($1, $2)"],
  [/mock\.method\((.+?), ("\w+"), /g, "vi.spyOn($1, $2).mockImplementation("],
  [/mock\.restoreAll\(\)/g, "vi.restoreAllMocks()"],
  [/\.mock\.restore\(\)/g, ".mockRestore()"],
  [/\.mock\.resetCalls\(\)/g, ".mockClear()"],
  [/\.mock\.callCount\(\)/g, ".mock.calls.length"],
  [/\.mock\.calls\.map\(\(call\) => call\.arguments\)/g, ".mock.calls"],
  [/\bcall\.arguments\b/g, "call"],
  [/mock\.timers\.enable\(\{(\s*)apis:/g, "vi.useFakeTimers({$1toFake:"],
  [/mock\.timers\.reset\(\)/g, "vi.useRealTimers()"],
];

for (const relativePath of globSync("**/*.ts", { cwd: TEST_DIR }).sort()) {
  const file = path.join(TEST_DIR, relativePath);
  const source = readFileSync(file, "utf8");
  if (!NODE_TEST_IMPORT.test(source)) continue;

  writeFileSync(file, movedToVitest(source));
  console.log(`moved ${relativePath}`);
}

function movedToVitest(source) {
  const body = REPLACEMENTS.reduce(
    (text, [pattern, replacement]) => text.replace(pattern, replacement),
    source.replace(NODE_TEST_IMPORT, ""),
  );
  const names = VITEST_NAMES.filter((name) => new RegExp(`(?<![.\\w"])${name}[.(]`).test(body));

  return withImportInOrder(body, `import { ${names.join(", ")} } from "vitest";\n`, source.search(NODE_TEST_IMPORT));
}

function withImportInOrder(body, vitestImport, position) {
  return body.slice(0, position) + vitestImport + body.slice(position);
}
