import os
from pathlib import Path
import subprocess
import sys
import time

mode = os.environ["CONTROLS_WITNESS"]
assert sys.argv[1:] == ["C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe"]
assert sys.flags.dont_write_bytecode and not sys.flags.no_site
print(os.getpid(), flush=True)
if mode == "exit1":
    sys.exit(1)

work = Path(os.environ["TMP"])
script = work / "controls-child.R"
ready = work / "ping-started"
script.write_text(
    """mode <- Sys.getenv("CONTROLS_WITNESS")
work <- Sys.getenv("TMP")
log <- file.path(work, "ping.log")
count <- switch(mode, clean = "2", orphan = "7", "12")
cat("R PID", Sys.getpid(), "\\n")
status <- system2(file.path(Sys.getenv("SystemRoot"), "System32", "ping.exe"),
                  c("-n", count, "127.0.0.1"),
                  stdout = log, stderr = log, wait = mode == "clean")
stopifnot(status == 0L)
file.create(file.path(work, "ping-started"))
if (mode %in% c("left", "hang")) Sys.sleep(15)
""",
    encoding="ascii",
)

child = subprocess.Popen([sys.argv[1], "--vanilla", str(script)])
print(child.pid, flush=True)
if mode in ("clean", "orphan"):
    sys.exit(child.wait(timeout=10))
end = time.monotonic() + 8
while not ready.exists():
    if child.poll() is not None or time.monotonic() >= end:
        sys.exit("R did not start ping")
    time.sleep(0.02)
if mode == "hang":
    time.sleep(18)
