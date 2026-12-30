import difflib
from pathlib import Path


here = Path(__file__).resolve().parent
original = here.parent / "output"
repeat = here / "output"
before = {path.name: path.read_bytes() for path in original.glob("*.txt")}
after = {path.name: path.read_bytes() for path in repeat.glob("*.txt")}
report = []
matched = 0
for name in sorted(before.keys() | after.keys()):
    old, new = before.get(name), after.get(name)
    if old is None or new is None:
        report.append(f"{name}: {'original' if old is None else 'repeat'} missing")
    elif old == new:
        matched += 1
        report.append(f"{name}: identical ({len(old)} bytes)")
    else:
        report.append(f"{name}: differs ({len(old)} -> {len(new)} bytes)")
        delta = difflib.diff_bytes(difflib.unified_diff, old.splitlines(keepends=True),
                                   new.splitlines(keepends=True), b"original", b"repeat", n=0)
        for line in delta:
            ending = "CRLF" if line.endswith(b"\r\n") else "LF" if line.endswith(b"\n") else "EOF"
            shown = line.rstrip(b"\r\n").decode("utf-8", errors="backslashreplace")
            report.append(f"{shown} [{ending}]" if line[:1] in (b"-", b"+") and line[:3] not in (b"---", b"+++") else shown)
report.insert(0, f"{matched}/{len(before)} original files byte-identical; {len(after)} regenerated")
output = "\n".join(report) + "\n"
(here / "comparison.txt").write_text(output, encoding="utf-8")
print(output, end="")
