"""Fail when a translation is used by no Dart file and no other translation.

Usage: python3 tool/l10n/unused_keys.py [file.i18n.yaml ...]   (run from client/, all files by default)

A key counts as used when some Dart file under lib/ or test/, other than slang's own, mentions
`.<leaf>`, or
`<leaf>` alone in a file that extends a generated texts class, or another text links to it with
`@:`. Keys under a map, context or plural node are skipped: code
reads those by value. Exits 1 when it lists a key.
"""

import pathlib
import re
import sys

TEXTS_EXTENSION = re.compile(r"^extension \w+ on Translations", re.MULTILINE)
LINK = re.compile(r"@:\{?([\w.]*\w)")
LINE = re.compile(r"^(\s*)([^\s:#][^:]*?):(?: (.*))?$")


def leaves(path):
    stack = []
    block_indent = None
    for line in open(path, encoding="utf-8"):
        line = line.rstrip("\n")
        line_indent = len(line) - len(line.lstrip())
        if block_indent is not None and (not line.strip() or line_indent > block_indent):
            continue
        block_indent = None
        match = LINE.match(line)
        if not match:
            continue
        indent, key, value = len(match.group(1)), match.group(2), match.group(3)
        while stack and stack[-1][0] >= indent:
            stack.pop()
        if value and value.strip()[:1] in "|>":
            block_indent = indent
        bare = re.sub(r"\(.*\)$", "", key).strip("'\"")
        if value:
            yield [k for _, k in stack] + [bare], value
        else:
            stack.append((indent, key))


def full_path(path, keys):
    namespace = path.name.split("_")[0]
    return ".".join([namespace, *(re.sub(r"\(.*\)$", "", key) for key in keys)])


def link_targets(path):
    for keys, value in leaves(path):
        parent = full_path(path, keys[:-1])
        for target in LINK.findall(value):
            yield parent + target if target.startswith(".") else target


def read_by_name_only(key):
    return key.startswith('"@@types"') or bool(re.search(r"\((map|context=|plural)", key))


def main():
    all_paths = sorted(pathlib.Path("lib").rglob("*.i18n.yaml"))
    paths = [pathlib.Path(arg) for arg in sys.argv[1:]] or all_paths
    if not paths:
        sys.exit("No translation files found: run this from client/.")
    linked = {target for path in all_paths for target in link_targets(path)}
    sources = [
        p.read_text(encoding="utf-8")
        for root in ("lib", "test")
        for p in pathlib.Path(root).rglob("*.dart")
        if not re.fullmatch(r"strings(_\w+)?\.g\.dart", p.name)
    ]
    read_leaves = set(re.findall(r"\.(\w+)", "\n".join(sources)))
    for source in sources:
        if TEXTS_EXTENSION.search(source):
            read_leaves.update(re.findall(r"\w+", source))
    unused = [
        f"{path}: {'.'.join(keys)}"
        for path in paths
        for keys, _ in leaves(path)
        if not any(read_by_name_only(key) for key in keys)
        and keys[-1] not in read_leaves
        and full_path(path, keys) not in linked
    ]
    if unused:
        print("\n".join(unused))
        sys.exit("No Dart file or other text uses these texts: use them or delete them.")


if __name__ == "__main__":
    main()
