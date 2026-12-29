"""Prove that a feature's Arabic texts survived the move from the code to its l10n files.

Usage, from client/, needs PyYAML (pip install pyyaml):
  python3 tool/l10n/arabic_texts.py <git ref before the move> <feature> [feature ...]

Compares every string with Arabic letters that the feature's Dart files held at the ref
with every text of its `l10n/*.i18n.yaml` now: adjacent strings joined, each interpolation
written `{}`. Fails on a text only one side has, unless `tool/plans/texts/<feature>.yaml`
gives the reason under `stays` (the code still holds it) or `rewritten`. A reason nothing
needs any more fails too. A file under `stays` holds data and is left out. The feature `core` is everything outside `lib/src/features/`.
"""

import itertools
import pathlib
import re
import subprocess
import sys

import yaml

ARABIC = re.compile(r"[\u0600-\u06ff]")
PARAMETER = re.compile(r"\$\{[^}]*\}|\$\w+")
LINK = re.compile(r"@:\{?([A-Za-z][\w.]*\w)\}?")
SKIPPED = re.compile(r"//[^\n]*|/\*.*?\*/|\s+", re.S)
NEXT_STRING = re.compile(r"r?(?=['\"])")
ESCAPES = {"n": "\n", "t": "\t", "r": "\r"}
SOURCES = pathlib.Path("lib/src")
PLANS = pathlib.Path("tool/plans/texts")
GENERATED = ("/__generated__/", ".g.dart", ".freezed.dart")


class DartStrings:
    def __init__(self, source):
        self.source = source
        self.found = []

    def scan(self, at=0, until=None):
        depth = 0
        while at < len(self.source):
            skipped = SKIPPED.match(self.source, at)
            if skipped:
                at = skipped.end()
                continue
            char = self.source[at]
            if char in "'\"":
                at = self._joined(at)
                continue
            if char == until and depth == 0:
                return at + 1
            depth += {"{": 1, "}": -1}.get(char, 0)
            at += 1
        return at

    def _joined(self, at):
        parts = []
        while True:
            text, at = self._literal(at)
            parts.append(text)
            after = at
            while skipped := SKIPPED.match(self.source, after):
                after = skipped.end()
            following = NEXT_STRING.match(self.source, after)
            if not following:
                break
            at = following.end()
        self.found.append("".join(parts))
        return at

    def _literal(self, at):
        raw = at > 0 and re.search(r"(?<!\w)r$", self.source[max(0, at - 2) : at])
        quote = self.source[at]
        close = quote * 3 if self.source.startswith(quote * 3, at) else quote
        at += len(close)
        text = ""
        while not self.source.startswith(close, at):
            char = self.source[at]
            if raw:
                text += char
                at += 1
            elif char == "\\":
                escaped = self.source[at + 1]
                text += ESCAPES.get(escaped, escaped)
                at += 2
            elif self.source.startswith("${", at):
                text += "{}"
                at = self.scan(at + 2, until="}")
            elif char == "$":
                text += "{}"
                at += re.match(r"\$\w+", self.source[at:]).end()
            else:
                text += char
                at += 1
        return text, at + len(close)


def git(*arguments):
    return subprocess.run(
        ["git", *arguments], capture_output=True, text=True, check=True
    ).stdout


def folder_of(feature):
    return SOURCES if feature == "core" else SOURCES / "features" / feature


def is_file_of(feature, path):
    is_core = feature == "core"
    root = folder_of(feature)
    return (
        path.startswith(f"{root}/")
        and path.endswith(".dart")
        and not any(marker in path for marker in GENERATED)
        and not (is_core and path.startswith(f"{SOURCES}/features/"))
    )


def texts_in_code(feature, data_files, ref=None):
    """Each Arabic string of a feature's code with a file that holds it, at a ref or now."""
    if ref:
        paths = git("ls-tree", "-r", "--name-only", ref, "--", str(SOURCES)).splitlines()
    else:
        paths = map(str, SOURCES.rglob("*.dart"))
    texts = {}
    for path in paths:
        if not is_file_of(feature, path) or path in data_files:
            continue
        strings = DartStrings(
            git("show", f"{ref}:./{path}")
            if ref
            else pathlib.Path(path).read_text(encoding="utf-8")
        )
        strings.scan()
        texts.update({text: path for text in strings.found if ARABIC.search(text)})
    return texts


def bare(key):
    return re.sub(r"\(.*\)$", "", str(key))


class SlangTexts:
    def __init__(self):
        self.trees = {
            path.name.split("_")[0]: yaml.load(
                path.read_text(encoding="utf-8"), yaml.BaseLoader
            )
            for path in SOURCES.rglob("*.i18n.yaml")
        }

    def of(self, feature):
        folder = SOURCES / ("core" if feature == "core" else f"features/{feature}") / "l10n"
        for path in folder.glob("*.i18n.yaml"):
            namespace = path.name.split("_")[0]
            yield from self._leaves(self.trees[namespace], namespace)

    def _node(self, path):
        node = self.trees
        for part in path.split("."):
            node = next(child for key, child in node.items() if bare(key) == part)
        return node

    def _variants(self, node):
        if isinstance(node, dict):
            return [text for child in node.values() for text in self._variants(child)]
        parts, last = [], 0
        for link in LINK.finditer(node):
            parts += [[PARAMETER.sub("{}", node[last : link.start()])]]
            parts += [["{}", *self._variants(self._node(link.group(1)))]]
            last = link.end()
        parts += [[PARAMETER.sub("{}", node[last:])]]
        return ["".join(chosen) for chosen in itertools.product(*parts)]

    def _leaves(self, node, path):
        if isinstance(node, dict):
            for key, child in node.items():
                if key != "@@types":
                    yield from self._leaves(child, f"{path}.{bare(key)}")
        elif isinstance(node, list):
            for child in node:
                yield from self._leaves(child, path)
        else:
            yield path, self._variants(node)


def plan_of(feature):
    path = PLANS / f"{feature}.yaml"
    if not path.exists():
        return {}
    return yaml.load(path.read_text(encoding="utf-8"), yaml.BaseLoader) or {}


def problems_of(ref, feature):
    plan = plan_of(feature)
    stays = plan.get("stays", {})
    data_files = {f"{folder_of(feature)}/{path}" for path in stays if path.endswith(".dart")}
    stays = {text: reason for text, reason in stays.items() if not text.endswith(".dart")}
    before, now = texts_in_code(feature, data_files, ref), texts_in_code(feature, data_files)
    reasons = {**stays, **plan.get("rewritten", {})}
    produced, unmatched = set(), {}
    for path, variants in SlangTexts().of(feature):
        produced.update(variants)
        if not before.keys() & set(variants) and any(map(ARABIC.search, variants)):
            unmatched[variants[0]] = f"only in l10n, {path}"
    for text in before.keys() - produced:
        unmatched[text] = f"only in the code, {before[text]}"
    print(
        f"{feature}: {len(before)} texts, {len(before.keys() & produced)} moved unchanged, "
        f"{len(reasons)} with a reason"
    )
    return [
        *(f"{where}: {text!r}" for text, where in unmatched.items() if text not in reasons),
        *(f"needs no reason: {text!r}" for text in reasons.keys() - unmatched.keys()),
        *(f"no longer in the code: {text!r}" for text in stays.keys() - now.keys()),
    ]


def main():
    if len(sys.argv) < 3:
        sys.exit(__doc__)
    ref, *features = sys.argv[1:]
    problems = [problem for feature in features for problem in problems_of(ref, feature)]
    if problems:
        sys.exit("\n".join(sorted(problems)))


if __name__ == "__main__":
    main()
