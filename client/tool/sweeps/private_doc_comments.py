"""Clears the doc_comment_on_private_member findings of saved analyzer output.

A comment that only repeats the name below it is dropped; private_doc_comments.json
lists those. Any other becomes a plain comment. Run from client/. A file changed
after the findings were saved is left alone, so a second run changes nothing:
  fvm dart analyze > findings.txt
  python3 tool/sweeps/private_doc_comments.py findings.txt
"""

import collections
import json
import pathlib
import re
import sys

FINDING = re.compile(r"^\s*\w+ - (\S+?):(\d+):\d+ - .* - doc_comment_on_private_member\s*$")
REPEATS_THE_NAME = set(json.loads(pathlib.Path(__file__).with_suffix(".json").read_text()))


def is_doc_comment(line):
    return line.lstrip().startswith("///")


def text_of(comment):
    return " ".join(line.strip().removeprefix("///").strip() for line in comment)


def clear(lines, start):
    if start >= len(lines) or not is_doc_comment(lines[start]):
        return
    end = start
    while is_doc_comment(lines[end]):
        end += 1
    comment = lines[start:end]
    keeps = text_of(comment) not in REPEATS_THE_NAME
    lines[start:end] = [line.replace("///", "//", 1) for line in comment] if keeps else []


def main(findings):
    saved_at = pathlib.Path(findings).stat().st_mtime
    starts = collections.defaultdict(set)
    for raw in pathlib.Path(findings).read_text().splitlines():
        if match := FINDING.match(raw):
            starts[match.group(1)].add(int(match.group(2)) - 1)
    for path, found in starts.items():
        file = pathlib.Path(path)
        if file.stat().st_mtime > saved_at:
            continue
        lines = file.read_text().splitlines(keepends=True)
        for start in sorted(found, reverse=True):
            clear(lines, start)
        file.write_text("".join(lines))


if __name__ == "__main__":
    main(sys.argv[1])
