"""Offline archive and source checks. No independent blockchain validation."""
import hashlib
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
ARCHIVE = ROOT / "evidence"
EARLY = ARCHIVE / "2026-12-12"


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def read(path):
    return json.loads(path.read_text(encoding="utf-8"))


def require(condition, label):
    if not condition:
        raise ValueError(f"Evidence mismatch: {label}")


def main():
    for line in (ARCHIVE / "SHA256SUMS").read_text().splitlines():
        expected, name = line.split("  ", 1)
        require(digest(ARCHIVE / name) == expected, name)

    early = read(EARLY / "manifest.json")["source_sha256"]
    report = read(EARLY / "bitcoin-verification.json")
    require(report["committed_digest"] == digest(EARLY / "manifest.json"), "12 Dec manifest")
    require(report["receipt_sha256"] == digest(EARLY / "manifest.upgraded.ots"), "OTS receipt")
    require(report["state"] == "bitcoin_confirmed" and
            {a["height"] for a in report["bitcoin_attestations"]} ==
            {979741, 979742, 979748, 979760}, "archived Bitcoin report")

    manifest = read(ARCHIVE / "manifest.json")
    proof = read(ARCHIVE / "level3.json")
    require(proof["level_3_valid"] is True and proof["anchored"] is True and
            proof["proof_summary"]["hash"] == digest(ARCHIVE / "manifest.json") and
            proof["proof_summary"]["block_id"] == 29618678, "TimeChain receipt")

    groups = read(ROOT / "lean/declarations.json")["groups"]
    current = {g["file"]: g["declarations"] for g in groups}
    first = total = 0
    for original, names in manifest["declarations"].items():
        local = original.removeprefix("supplements/ecdlp/")
        actual = digest(ROOT / local)
        require(actual == manifest["sha256"][original], local)
        require(sorted(names) == sorted(current[local]), f"declarations in {local}")
        total += len(names)
        if local in early:
            require(early[local] == actual, f"12 Dec {local}")
            first += len(names)
    require(first == 17 and total == manifest["theorem_count"] == 44, "coverage")
    print(f"Archive and Lean sources match: {first} of {total} already covered on 12 Dec.")


if __name__ == "__main__":
    main()
