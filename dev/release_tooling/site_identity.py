"""Write the ordered content manifest of a deployable site tree."""

import hashlib
import json
import sys
from pathlib import Path


def site_manifest(root):
    rows = []
    for path in root.rglob("*"):
        if path.is_symlink() or not (path.is_dir() or path.is_file()):
            raise ValueError(f"Cannot deploy nonregular site entry: {path}")
        if path.is_file():
            relative = path.relative_to(root).as_posix()
            with path.open("rb") as stream:
                digest = hashlib.file_digest(stream, "sha256").hexdigest()
            rows.append((relative, digest))
    if not rows or not (root / "index.html").is_file():
        raise ValueError("Site is missing index.html")
    return sorted(rows, key=lambda row: row[0].encode("utf-8"))


if __name__ == "__main__":
    root = Path(sys.argv[1])
    if root.is_symlink():
        raise ValueError("Site root must be a real directory")
    manifest = json.dumps(site_manifest(root), ensure_ascii=True, indent=2)
    Path(sys.argv[2]).write_bytes((manifest + "\n").encode("ascii"))
