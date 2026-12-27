"""Splits the test files that are longer than 420 lines, as split_long_tests.json says.

Run from client/, then tidy up; a second run changes nothing:
  python3 tool/sweeps/split_long_tests.py
  fvm dart fix --apply --code=unused_import --code=unnecessary_import \\
    --code=directives_ordering test
  fvm dart format test

A `fixture` step moves top-level helpers of a test into a support library, as
static members of one class. A `split` step moves the tests with the given
titles, and a copy of the set-up around them, into a file of their own.
"""

import json
import os
import pathlib
import re

ROOT = pathlib.Path("test/src")
PLAN = pathlib.Path(__file__).with_suffix(".json")
TEST = re.compile(r"( *)(?:\w+\.)?(?:group|test\w*|blocTest(?:<.*>)?)\((?:$|(?=r?['\"]))")
STRING = re.compile(r"r?'(?:\\.|[^'\\])*'|r?\"(?:\\.|[^\"\\])*\"")
RELATIVE_IMPORT = re.compile(r"^(import ')(\.\.?/[^']+|[^:']+)(')", re.MULTILINE)


def end_of_block(lines, start):
    depth = 0
    for index in range(start, len(lines)):
        code = STRING.sub("", lines[index]).split("//")[0]
        depth += sum(code.count(bracket) for bracket in "([{")
        depth -= sum(code.count(bracket) for bracket in ")]}")
        if depth == 0 and code.rstrip().endswith((";", "}")):
            return index
    raise ValueError(f"no end for line {start + 1}: {lines[start]}")


def rebased(source, old_file, new_file):
    def rebase(match):
        target = os.path.normpath(old_file.parent / match.group(2))
        return match.group(1) + os.path.relpath(target, new_file.parent) + match.group(3)

    return RELATIVE_IMPORT.sub(rebase, source)


def imports_of(lines):
    last = max(i for i, line in enumerate(lines) if line.startswith("import ") or
               (line.rstrip().endswith(";") and line.lstrip().startswith(("show ", "hide "))))
    return lines[: last + 1]


def titles_at(lines):
    for index, line in enumerate(lines):
        match = TEST.match(line)
        if match is None:
            continue
        title = STRING.search(line) or STRING.search(lines[index + 1])
        text = re.sub(r"^r?['\"]|['\"]$", "", title.group()) if title else ""
        yield index, len(match.group(1)), text


def split(step):
    source = ROOT / step["source"]
    lines = source.read_text().split("\n")
    wanted = tuple(step["titles"])
    tests = list(titles_at(lines))
    moved = [(index, indent) for index, indent, title in tests if title.startswith(wanted)]
    if not moved:
        return
    depth = min(indent for _, indent in moved)
    moved_starts = {index for index, indent in moved if indent == depth}
    kept, taken = list(lines), list(lines)
    for index, indent, _ in reversed(tests):
        if indent != depth:
            continue
        end = end_of_block(lines, index)
        if end + 1 < len(lines) and lines[end + 1] == "":
            end += 1
        del (kept if index in moved_starts else taken)[index : end + 1]
    target = ROOT / step["target"]
    target.write_text(rebased(without_mock_annotation("\n".join(taken)), source, target))
    source.write_text("\n".join(kept))


def without_mock_annotation(source):
    return re.sub(r"^@GenerateNiceMocks\(.*?^(?=void main)", "", source, flags=re.DOTALL | re.MULTILINE)


def reference_to(name):
    return r"(?:(?<=\.\.\.)|(?<![\w.]))%s\b" % re.escape(name)


def extract_fixture(step):
    source = ROOT / step["source"]
    target = ROOT / step["target"]
    if target.exists():
        return
    lines = source.read_text().split("\n")
    members, classes = [], []
    for name in reversed(step["members"] + step.get("classes", [])):
        declares = re.compile(r"(?!import)\S.*\b%s\b" % re.escape(name))
        start = next(i for i, line in enumerate(lines) if declares.match(line))
        end = end_of_block(lines, start)
        block = lines[start : end + 1]
        if end + 1 < len(lines) and lines[end + 1] == "":
            end += 1
        del lines[start : end + 1]
        (members if name in step["members"] else classes).insert(0, block)
    holder = step.get("class")
    class_source = "\n".join(line for block in classes for line in [*block, ""])
    for name in step["members"]:
        class_source = re.sub(reference_to(name), f"{holder}.{name.lstrip('_')}", class_source)
    body = []
    if members:
        body += [f"abstract final class {holder} {{"]
        for block in members:
            body += ["  static " + block[0], *("  " + line if line else line for line in block[1:]), ""]
        body[-1:] = ["}", ""]
    fixture = "\n".join([*imports_of(source.read_text().split("\n")), "", *body])
    test = "\n".join(lines)
    for name in step["members"]:
        public = name.lstrip("_")
        fixture = re.sub(reference_to(name), public, fixture)
        test = re.sub(r"\$%s\b" % re.escape(name), "${%s}" % name, test)
        test = re.sub(reference_to(name) + "(?!:)", f"{holder}.{public}", test)
    fixture += "\n" + class_source if class_source else ""
    for name in step.get("classes", []):
        fixture = re.sub(r"\b%s\b" % re.escape(name), name.lstrip("_"), fixture)
        test = re.sub(r"\b%s\b" % re.escape(name), name.lstrip("_"), test)
    target.parent.mkdir(parents=True, exist_ok=True)
    target.write_text(rebased(fixture, source, target))
    head = imports_of(test.split("\n"))
    link = f"import '{os.path.relpath(target, source.parent)}';"
    source.write_text("\n".join([*head, link, *test.split("\n")[len(head) :]]))


if __name__ == "__main__":
    for planned in json.loads(PLAN.read_text()):
        {"fixture": extract_fixture, "split": split}[planned["step"]](planned)
