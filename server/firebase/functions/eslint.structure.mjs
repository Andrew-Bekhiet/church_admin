import { readdirSync } from "node:fs";
import path from "node:path";

const SRC_DIR = path.join(import.meta.dirname, "src");
const PLATFORM = "platform";

/** Other features may import the `application/` and `domain/` of these. */
const OFFERED_FEATURES = ["push"];

const PACKAGES_WITHOUT_SIDE_EFFECTS = ["luxon", "node:crypto", "node:util", "xlsx", "zod"];

const features = readdirSync(SRC_DIR, { withFileTypes: true })
  .filter((entry) => entry.isDirectory() && entry.name !== PLATFORM)
  .map((entry) => entry.name);

const entries = features.flatMap((feature) =>
  readdirSync(path.join(SRC_DIR, feature))
    .filter((file) => file.endsWith(".ts") && !file.endsWith("_command.ts"))
    .map((file) => `src/${feature}/${file}`));

const offered = (layer) => OFFERED_FEATURES.map((feature) => `./${feature}/${layer}`);
const functionNameOf = (file) => path.basename(file, ".ts").replace(/_./g, ([, letter]) => letter.toUpperCase());
const inEachFeature = (glob) => features.map((feature) => `src/${feature}/${glob}`);

const HASURA_ADDRESS_AND_AXIOS = [
  { regex: "^axios$" },
  { group: ["**/secrets"], importNames: ["hasuraServer"] },
].map((pattern) => ({
  ...pattern,
  message: "Reach Hasura through hasuraDataOrThrow: it throws on every failure, and its errors are safe to log.",
}));
const HASURA_REQUESTS = {
  group: ["**/hasura_data_or_throw"],
  importNames: ["hasuraDataOrThrow"],
  message: "Only data/ sends requests to Hasura.",
};
const FIREBASE_SERVICES = {
  regex: "^(firebase-admin|@google-cloud)(/|$)",
  message: "Only data/ talks to Firebase and Cloud Storage.",
};
const TRIGGERS = {
  regex: "^firebase-functions(?!/params$)",
  message: "Only an entry knows how it is called. Below it, throw a Refusal, and the entry answers it.",
};
const IMPURE_PACKAGES = {
  regex: `^(?!\\.|(${PACKAGES_WITHOUT_SIDE_EFFECTS.join("|")})$)`,
  message: "This code is pure: rules and types only. Whatever reaches outside belongs in data/.",
};

const NO_FETCH = { name: "fetch", message: "Only data/ reaches the network." };
const CLOCK_AND_ENVIRONMENT = [
  "CallExpression[callee.object.name='Date'][callee.property.name='now']",
  "NewExpression[callee.name='Date'][arguments.length=0]",
  "CallExpression[callee.object.name='DateTime'][callee.property.name=/^(now|local|utc)$/][arguments.length=0]",
  "MemberExpression[object.name='process'][property.name='env']",
].map((selector) => ({
  selector,
  message: "This code is pure: take the time or the setting as a parameter.",
}));

const NO_PLACE = {
  selector: "Program",
  message:
    "This file has no place. An entry goes to src/<feature>/, other code to its application/, data/ or domain/, " +
    "and what several features need to src/platform/{callables,hasura,pure}/.",
};
const NO_FUNCTION = {
  selector:
    "Program:not(:has(CallExpression[callee.name=/^(on|before)[A-Z]/], CallExpression[callee.property.name=/^on[A-Z]/]))",
  message:
    "The root of a feature holds only its entries. An entry defines a deployed function; " +
    "a command's file name ends in _command.ts.",
};
const notNamed = (functionName) => ({
  selector:
    `ExportNamedDeclaration VariableDeclarator[init.callee.property.name=/^on(Call|Request)$/][id.name!="${functionName}"]`,
  message: "A callable or webhook and its file share one name.",
});

const layers = [
  {
    files: ["src/index.ts"],
    imports: HASURA_ADDRESS_AND_AXIOS,
  },
  {
    files: inEachFeature("*.ts"),
    imports: [...HASURA_ADDRESS_AND_AXIOS, HASURA_REQUESTS, FIREBASE_SERVICES],
    globals: [NO_FETCH],
  },
  {
    files: inEachFeature("application/**/*.ts"),
    imports: [...HASURA_ADDRESS_AND_AXIOS, HASURA_REQUESTS, FIREBASE_SERVICES, TRIGGERS],
    globals: [NO_FETCH],
  },
  {
    files: [...inEachFeature("data/**/*.ts"), "src/platform/secrets.ts"],
    imports: [...HASURA_ADDRESS_AND_AXIOS, TRIGGERS],
  },
  {
    files: [...inEachFeature("domain/**/*.ts"), "src/platform/pure/*.ts"],
    imports: [IMPURE_PACKAGES],
    globals: [NO_FETCH],
    syntax: CLOCK_AND_ENVIRONMENT,
  },
  {
    files: ["src/platform/callables/*.ts"],
    imports: HASURA_ADDRESS_AND_AXIOS,
    globals: [NO_FETCH],
  },
  {
    files: ["src/platform/hasura/*.ts"],
    imports: [FIREBASE_SERVICES, TRIGGERS],
  },
];

const reachableByLayer = {
  "domain": (feature) => [`./${feature}/domain`, "./platform/pure", ...offered("domain")],
  "data": (feature) => [
    `./${feature}/data`,
    `./${feature}/domain`,
    "./platform/hasura",
    "./platform/pure",
    "./platform/secrets.ts",
    ...offered("domain"),
  ],
  "application": (feature) => [
    `./${feature}/application`,
    `./${feature}/data`,
    `./${feature}/domain`,
    "./platform/hasura",
    "./platform/pure",
    "./platform/secrets.ts",
    ...offered("application"),
    ...offered("domain"),
  ],
  "*.ts": (feature) => [
    `./${feature}/application`,
    `./${feature}/data`,
    `./${feature}/domain`,
    "./platform",
    ...offered("application"),
    ...offered("domain"),
  ],
};

const zones = [
  ...features.flatMap((feature) =>
    Object.entries(reachableByLayer).map(([layer, reachable]) => ({
      target: `./src/${feature}/${layer}`,
      from: "./src",
      except: [...new Set(reachable(feature))],
      message:
        "Imports point from an entry to application/, data/ and domain/, never back, " +
        `and another feature is out of reach unless it is offered: ${OFFERED_FEATURES.join(", ")}.`,
    }))),
  {
    target: "./src/platform",
    from: "./src",
    except: ["./platform"],
    message: "The platform carries the features and knows none of them.",
  },
  {
    target: ["./src/platform/hasura", "./src/platform/pure"],
    from: "./src/platform/callables",
    message: "Only entries check the caller and answer refusals.",
  },
  {
    target: "./src/platform/pure",
    from: ["./src/platform/hasura", "./src/platform/secrets.ts"],
    message: "Pure code knows no Hasura and no settings.",
  },
  {
    target: "./src/index.ts",
    from: "./src/*/*/**/*",
    message: "index.ts exports the functions of the entries.",
  },
];

export const structure = [
  ...layers.map(({ files, imports, globals = [], syntax = [] }) => ({
    files,
    rules: {
      "no-restricted-imports": ["error", { patterns: imports }],
      "no-restricted-globals": ["error", ...globals],
      "no-restricted-syntax": ["error", ...syntax],
    },
  })),
  {
    files: ["src/**/*.ts"],
    rules: {
      "import/no-cycle": "error",
      "import/no-restricted-paths": ["error", { basePath: import.meta.dirname, zones }],
    },
  },
  {
    files: ["src/**/*.{js,ts}"],
    ignores: layers.flatMap(({ files }) => files),
    rules: { "no-restricted-syntax": ["error", NO_PLACE] },
  },
  ...entries.map((file) => ({
    files: [file],
    rules: { "no-restricted-syntax": ["error", NO_FUNCTION, notNamed(functionNameOf(file))] },
  })),
  {
    files: ["src/platform/hasura/hasura_data_or_throw.ts"],
    rules: { "no-restricted-imports": "off" },
  },
];
