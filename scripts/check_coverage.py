#!/usr/bin/env python3
"""Parse Flutter/Dart LCOV coverage output and assert 100.0% line coverage."""

from __future__ import annotations

import sys
from pathlib import Path


def parse_lcov(lcov_path: Path) -> tuple[int, int, list[tuple[str, int, int, list[int]]]]:
    total_found = 0
    total_hit = 0
    uncovered_files: list[tuple[str, int, int, list[int]]] = []

    current_file: str | None = None
    file_found = 0
    file_hit = 0
    missed_lines: list[int] = []

    for raw_line in lcov_path.read_text(encoding="utf-8").splitlines():
        line = raw_line.strip()
        if line.startswith("SF:"):
            current_file = line[3:]
            file_found = 0
            file_hit = 0
            missed_lines = []
        elif line.startswith("DA:") and current_file is not None:
            parts = line[3:].split(",")
            line_no = int(parts[0])
            hits = int(parts[1])
            file_found += 1
            total_found += 1
            if hits > 0:
                file_hit += 1
                total_hit += 1
            else:
                missed_lines.append(line_no)
        elif line == "end_of_record" and current_file is not None:
            if missed_lines:
                uncovered_files.append((current_file, file_hit, file_found, missed_lines))
            current_file = None

    return total_hit, total_found, uncovered_files


def main() -> int:
    if len(sys.argv) < 2:
        print("Usage: check_coverage.py <path/to/lcov.info> [min_percent]", file=sys.stderr)
        return 2

    lcov_path = Path(sys.argv[1])
    min_percent = float(sys.argv[2]) if len(sys.argv) >= 3 else 100.0

    if not lcov_path.exists():
        print(f"ERROR: Coverage file not found: {lcov_path}", file=sys.stderr)
        return 2

    total_hit, total_found, uncovered_files = parse_lcov(lcov_path)
    if total_found == 0:
        print("ERROR: No instrumented lines found in LCOV file.", file=sys.stderr)
        return 2

    percent = (total_hit / total_found) * 100.0
    print(f"Coverage: {total_hit}/{total_found} lines ({percent:.2f}%)")

    if uncovered_files:
        print("\nUncovered lines:")
        for filepath, hit, found, lines in uncovered_files:
            sample = ", ".join(str(n) for n in lines[:20])
            suffix = " ..." if len(lines) > 20 else ""
            print(f"  - {filepath}: {hit}/{found} (missed: {sample}{suffix})")

    if percent + 1e-9 < min_percent:
        print(f"\nFAIL: Coverage {percent:.2f}% is below required {min_percent:.2f}%.")
        return 1

    print(f"PASS: Coverage meets required {min_percent:.2f}% threshold.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
