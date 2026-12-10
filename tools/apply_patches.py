#!/usr/bin/env python3
"""Re-apply the port's hand decisions after a fresh `horizon-port-pack carry`.

One patch, a fidelity fix the raw carry cannot express:

`minecraft:chain` -> `minecraft:iron_chain` in the carried structure NBT.
26.3 renamed the block; the template block-state parser reads an unknown id
as air, so templates naming it would silently lose their chains. The
palette string is length-prefixed in NBT, so the exact encoded bytes are
rewritten and the stream re-gzipped. 14 templates name it in the jar.

No `data/c/tags` patch is needed for mss (contrast `mvs`): every `#c:` biome
reference in the jar's tags is optional (`required: false`), so an absent
convention tag resolves the way the jar intends. `tools/verify_content.py`
asserts that.

Usage: apply_patches.py [--check]
"""

from __future__ import annotations

import gzip
import sys
from pathlib import Path

PORT = Path(__file__).resolve().parent.parent
ROOT = PORT / "data" / "mss" / "structure"

OLD = b"\x00\x0fminecraft:chain"
NEW = b"\x00\x14minecraft:iron_chain"


def rewrite_chain() -> tuple[int, int]:
    files = 0
    total = 0
    for path in sorted(ROOT.rglob("*.nbt")):
        raw = path.read_bytes()
        gz = raw[:2] == b"\x1f\x8b"
        data = gzip.decompress(raw) if gz else raw
        hits = data.count(OLD)
        if not hits:
            continue
        data = data.replace(OLD, NEW)
        out = gzip.compress(data, mtime=0) if gz else data
        path.write_bytes(out)
        files += 1
        total += hits
    return files, total


def check() -> list[str]:
    problems = []
    left = 0
    for path in ROOT.rglob("*.nbt"):
        raw = path.read_bytes()
        data = gzip.decompress(raw) if raw[:2] == b"\x1f\x8b" else raw
        left += data.count(OLD)
    if left:
        problems.append(f"{left} palette entries still name minecraft:chain")
    return problems


def main() -> int:
    if "--check" in sys.argv:
        problems = check()
        for problem in problems:
            print(f"FAIL: {problem}", file=sys.stderr)
        return 1 if problems else 0
    if not ROOT.is_dir():
        print(f"missing {ROOT}: run the carry first", file=sys.stderr)
        return 1
    files, blocks = rewrite_chain()
    print(f"structure templates rewritten minecraft:chain -> minecraft:iron_chain: {files} files, {blocks} palette entries")
    problems = check()
    for problem in problems:
        print(f"FAIL: {problem}", file=sys.stderr)
    if problems:
        return 1
    print("patches applied and verified")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
