"""Fixes newline_before_return and double_literal_format from saved analyzer output.

Run from client/, on output of the code as it stands (a second run changes nothing):
  fvm dart analyze > findings.txt
  python3 tool/sweeps/fix_style_findings.py findings.txt
"""

import collections
import pathlib
import re
import sys

FINDING = re.compile(r"^\s*\w+ - (\S+?):(\d+):(\d+) - .* - (\w+)\s*$")
DOUBLE_WITH_TRAILING_ZERO = re.compile(r"\d[\d_]*\.\d+0\b")


def insert_blank_line_before(lines, index, _column):
    is_return = lines[index].lstrip().startswith("return")
    if is_return and lines[index - 1].strip():
        lines.insert(index, "\n")


def strip_trailing_zeros(lines, index, column):
    line = lines[index]
    literal = DOUBLE_WITH_TRAILING_ZERO.match(line, column)
    if literal is None:
        return
    stripped = literal.group().rstrip("0")
    if stripped.endswith("."):
        stripped += "0"
    lines[index] = line[:column] + stripped + line[literal.end() :]


FIXES = {
    "newline_before_return": insert_blank_line_before,
    "double_literal_format": strip_trailing_zeros,
}


def main(findings):
    sites = collections.defaultdict(set)
    for raw in pathlib.Path(findings).read_text().splitlines():
        match = FINDING.match(raw)
        if match and match.group(4) in FIXES:
            path, line, column, rule = match.groups()
            sites[path].add((int(line) - 1, int(column) - 1, rule))
    for path, found in sites.items():
        file = pathlib.Path(path)
        lines = file.read_text().splitlines(keepends=True)
        for index, column, rule in sorted(found, reverse=True):
            if index < len(lines):
                FIXES[rule](lines, index, column)
        file.write_text("".join(lines))


if __name__ == "__main__":
    main(sys.argv[1])
