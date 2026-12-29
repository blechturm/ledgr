import json
from pathlib import Path
import re
import subprocess
import sys


authority, baseline, scratch, rscript = sys.argv[1:]
work = Path(scratch)
work.mkdir(exist_ok=True)

for relative in ("history_print/prototype.R", "challenge/presentation.R"):
    source = subprocess.check_output(
        ["git", "-C", authority, "show", f"43d4463b:dev/audit/ws11b/{relative}"],
        text=True,
        encoding="utf-8",
    )
    if relative == "challenge/presentation.R":
        library = json.dumps(Path(baseline).resolve().as_posix())
        source, count = re.subn(
            r"^\.libPaths\(c\('[^']+', \.libPaths\(\)\)\)$",
            lambda _: f".libPaths(c({library}, .libPaths()))",
            source,
            flags=re.MULTILINE,
        )
        assert count == 1
    (work / Path(relative).name).write_text(source, encoding="utf-8")

subprocess.run(
    [rscript, "--vanilla", str(work / "prototype.R"), baseline, scratch,
     str(work / "prototype.csv"), str(work / "prototype-prints.txt")],
    check=True,
)
subprocess.run(
    [rscript, "--vanilla", str(work / "presentation.R"), scratch, scratch],
    check=True,
)
