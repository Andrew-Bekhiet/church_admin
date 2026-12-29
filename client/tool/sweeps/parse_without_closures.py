"""Turns `db.parser.singleParser(X)` into `(data) => db.parser.parseSingle(data, X)`,
and the other three functions of GQLParser that returned a closure likewise.

Run from client/, then format: python3 tool/sweeps/parse_without_closures.py
A second run changes nothing.
"""

import pathlib
import re

PARSE_FUNCTIONS = {
    "listParser": "parseList",
    "singleListParser": "parsePage",
    "singleOrNullParser": "parseSingleOrNull",
    "singleParser": "parseSingle",
}
CALL = re.compile(r"(?:\w+\.)*db\s*\.parser\s*\.(%s)\(" % "|".join(PARSE_FUNCTIONS))


def closing_parenthesis(source, start):
    depth = 1
    for index in range(start, len(source)):
        depth += {"(": 1, ")": -1}.get(source[index], 0)
        if depth == 0:
            return index
    raise ValueError("unbalanced parentheses")


def rewrite(source):
    call = CALL.search(source)
    if call is None:
        return source
    end = closing_parenthesis(source, call.end())
    receiver = source[call.start() : call.start(1)]
    arguments = rewrite(source[call.end() : end])
    closure = (
        f"(data) => {receiver}{PARSE_FUNCTIONS[call.group(1)]}(data, {arguments})"
    )
    before = source[: call.start()]
    if before.rstrip().endswith("??"):
        closure = f"({closure})"
    return before + closure + rewrite(source[end + 1 :])


def main():
    for file in pathlib.Path("lib").rglob("*.dart"):
        source = file.read_text()
        rewritten = rewrite(source)
        if rewritten != source:
            file.write_text(rewritten)


if __name__ == "__main__":
    main()
