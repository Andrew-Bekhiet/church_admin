"""Renames the unused parameters of closures to `_`, from saved analyzer output.

The callback type fixes the signature of a closure, so this cannot change a caller.
A parameter of a method, function or constructor is printed for a fix by hand. Run
from client/. A file changed after the findings were saved is left alone, so a
second run changes nothing:
  fvm dart analyze > findings.txt
  python3 tool/sweeps/wildcard_unused_parameters.py findings.txt
"""

import collections
import pathlib
import re
import sys

FINDING = re.compile(r"^\s*\w+ - (\S+?):(\d+):(\d+) - .* - avoid_unused_parameters\s*$")
PARAMETER = re.compile(r"(?:[\w.$]+(?:<[^<>]*>)?\??\s+)*(\w+)\s*(?=[,)=])")


def opening_parenthesis_before(source, offset):
    depth = 0
    for index in range(offset - 1, -1, -1):
        if source[index] == ")":
            depth += 1
        elif source[index] == "(":
            if depth == 0:
                return index
            depth -= 1
    return -1


def belongs_to_closure(source, offset):
    before = source[: opening_parenthesis_before(source, offset)].rstrip()

    return not (before[-1:].isalnum() or before[-1:] in "_$>")


def main(findings):
    saved_at = pathlib.Path(findings).stat().st_mtime
    sites = collections.defaultdict(set)
    for raw in pathlib.Path(findings).read_text().splitlines():
        if match := FINDING.match(raw):
            sites[match.group(1)].add((int(match.group(2)), int(match.group(3))))
    for path, found in sites.items():
        file = pathlib.Path(path)
        if file.stat().st_mtime > saved_at:
            continue
        with file.open(newline="") as opened:
            source = opened.read()
        line_starts = [0, *(match.end() for match in re.finditer("\n", source))]
        for line, column in sorted(found, reverse=True):
            start = line_starts[line - 1] + column - 1
            parameter = PARAMETER.match(source, start)
            if parameter and belongs_to_closure(source, start):
                source = source[: parameter.start(1)] + "_" + source[parameter.end(1) :]
            else:
                print(f"by hand: {path}:{line}:{column}")
        with file.open("w", newline="") as opened:
            opened.write(source)


if __name__ == "__main__":
    main(sys.argv[1])
