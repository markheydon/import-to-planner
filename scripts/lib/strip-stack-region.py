#!/usr/bin/env python3
"""Remove <!-- BEGIN STACK:name --> ... <!-- END STACK:name --> regions from a text file."""

from __future__ import annotations

import argparse
import re
import sys


def strip_regions(text: str, stack: str) -> tuple[str, int]:
    pattern = re.compile(
        rf"\n?<!-- BEGIN STACK:{re.escape(stack)} -->\s*.*?\s*<!-- END STACK:{re.escape(stack)} -->\n?",
        re.DOTALL,
    )
    new_text, count = pattern.subn("\n", text)
    # Collapse runs of 3+ blank lines to 2
    new_text = re.sub(r"\n{3,}", "\n\n", new_text)
    return new_text, count


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("stack", help="Stack id, e.g. ASPIRE or SPECKIT")
    parser.add_argument("path", help="File to edit in place")
    parser.add_argument(
        "--dry-run",
        action="store_true",
        help="Print whether changes would be made; do not write",
    )
    args = parser.parse_args()

    path = args.path
    original = open(path, encoding="utf-8").read()
    updated, count = strip_regions(original, args.stack)

    if count == 0:
        return 0

    if args.dry_run:
        print(f"Would strip {count} region(s) STACK:{args.stack} from {path}")
        return 0

    with open(path, "w", encoding="utf-8", newline="\n") as handle:
        handle.write(updated)
    print(f"Stripped {count} region(s) STACK:{args.stack} from {path}")
    return 0


if __name__ == "__main__":
    sys.exit(main())