#!/usr/bin/env python3
"""Clean zsh extended history: fix corrupted continuation lines.

Handles:
1. Legitimate multi-line commands (heredocs, curl, python -c) — preserved
2. Entries with leading empty continuations before the real command — cleaned
3. Entries that are only backslashes/empty — removed
4. Commands with trailing \\ but no actual continuation — stripped
"""

import re
import sys

HEADER_RE = re.compile(r"^: \d+:\d+;")
HISTORY_FILE = "/Users/hayder/.local/state/zsh/history"


def parse_entries(path):
    """Parse history file into entries. Each entry is (header_line, continuation_lines)."""
    with open(path, "r") as f:
        lines = f.read().split("\n")

    entries = []
    i = 0

    while i < len(lines):
        line = lines[i]

        if HEADER_RE.match(line):
            entry_lines = [line]
            # Collect continuation lines (previous line ends with \)
            while entry_lines[-1].endswith("\\") and i + 1 < len(lines):
                i += 1
                entry_lines.append(lines[i])
            entries.append(entry_lines)
        else:
            # Orphaned line (not part of any entry) — skip
            pass

        i += 1

    return entries


def clean_entry(entry_lines):
    """Clean a single history entry. Returns cleaned lines or None to remove."""
    header = entry_lines[0]
    # Extract command start from header (everything after ": ts:dur;")
    match = re.match(r"^(: \d+:\d+;)(.*)", header)
    if not match:
        return entry_lines  # shouldn't happen, preserve

    prefix = match.group(1)
    cmd_start = match.group(2)
    continuations = entry_lines[1:]

    # --- Strip trailing empty continuations ---
    # Remove trailing lines that are just "\" or empty
    while continuations and re.match(r"^\\?$", continuations[-1]):
        continuations.pop()

    # If cmd_start ends with \ but there are no more continuations,
    # check if the trailing \ is meaningful
    if not continuations and cmd_start.endswith("\\"):
        # Remove trailing backslash — it was a bogus continuation
        cmd_start = cmd_start[:-1]

    # --- Strip leading empty continuations ---
    # Pattern: header is just "\" and first real content is further down
    # e.g., ": ts:0;\" followed by "\" then "actual_command"
    if cmd_start == "\\" or cmd_start == "":
        # Find first line with actual content
        real_start = None
        for idx, cont in enumerate(continuations):
            stripped = cont.rstrip("\\").strip()
            if stripped and stripped != "\\":
                real_start = idx
                break

        if real_start is not None:
            # The real command starts at continuations[real_start]
            # Reconstruct: put the real command after the header prefix
            first_real = continuations[real_start]
            remaining = continuations[real_start + 1 :]
            cmd_start = first_real
            continuations = remaining
        else:
            # No real content at all — remove entry
            return None

    # --- Final check: is there any actual command? ---
    full_text = cmd_start
    for c in continuations:
        full_text += c
    # Remove all backslashes and whitespace to check for content
    check = full_text.replace("\\", "").strip()
    if not check:
        return None

    # --- Rebuild entry ---
    result = [prefix + cmd_start]
    result.extend(continuations)

    # Ensure the last line does NOT end with \ unless there's a next line
    # (This handles case where we stripped trailing continuations)
    if result[-1].endswith("\\") and len(result) == 1:
        result[-1] = result[-1][:-1]

    # Final sanity: if after all cleaning the command is empty, drop it
    final_cmd = result[0][len(prefix) :].replace("\\", "").strip()
    for r in result[1:]:
        final_cmd += r.replace("\\", "").strip()
    if not final_cmd:
        return None

    return result


def clean_history(path):
    entries = parse_entries(path)
    cleaned_entries = []
    removed = 0
    modified = 0

    for entry in entries:
        result = clean_entry(entry)
        if result is None:
            removed += 1
        else:
            if result != entry:
                modified += 1
            cleaned_entries.append(result)

    # Write back
    output_lines = []
    for entry in cleaned_entries:
        output_lines.extend(entry)

    with open(path, "w") as f:
        f.write("\n".join(output_lines))
        if output_lines:
            f.write("\n")

    total = len(entries)
    kept = len(cleaned_entries)
    print(f"Processed {total} entries:")
    print(f"  Kept:     {kept} ({kept - modified} unchanged, {modified} cleaned)")
    print(f"  Removed:  {removed}")


if __name__ == "__main__":
    if len(sys.argv) > 2:
        print(f"Usage: {sys.argv[0]} <history-file>")
        sys.exit(1)
    elif len(sys.argv) != 2:
        clean_history(HISTORY_FILE)
    else:
        clean_history(sys.argv[1])
