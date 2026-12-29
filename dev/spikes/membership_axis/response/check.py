import argparse
import csv
import difflib
import os
from pathlib import Path
import subprocess
import sys


def package_status():
    scope = ["R", "src", "tests", "NAMESPACE", "DESCRIPTION", "man", "inst/design"]
    status = subprocess.check_output(["git", "status", "--porcelain", "--untracked-files=all", "--", *scope])
    diff = subprocess.check_output(["git", "diff", "--binary", "HEAD", "--", *scope])
    return status, diff


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--library", required=True, type=Path)
    parser.add_argument("--scratch", required=True, type=Path)
    parser.add_argument("--rscript", required=True)
    parser.add_argument("--gut", action="store_true")
    args = parser.parse_args()

    before = package_status()
    home = Path(__file__).parent
    scratch = args.scratch.resolve(strict=True)
    actual = scratch / "membership-response-actual.csv"
    env = dict(os.environ, LEDGR_INTERNAL_DEBUG="1", LC_ALL="C",
               TMPDIR=str(scratch), TEMP=str(scratch), TMP=str(scratch))
    subprocess.run([
        args.rscript, str(home / "probe.R"), str(args.library.resolve(strict=True)), str(actual),
        *(["gut"] if args.gut else []),
    ], check=True, env=env)
    if before != package_status():
        raise SystemExit("Package scope changed during the probe.")

    expected_lines = (home / "observations.csv").read_text(encoding="utf-8").splitlines(True)
    actual_lines = actual.read_text(encoding="utf-8").splitlines(True)
    sys.stdout.writelines(difflib.unified_diff(
        expected_lines, actual_lines, fromfile="observations.csv", tofile=actual.name,
    ))
    if args.gut:
        rows = {row["case"]: row["value"] for row in csv.DictReader(actual_lines)}
        if (rows["publication_nocase"] != "verified" or rows["rows_after_nocase"] != "4"
                or rows["decoder_only_reorder_point"] != "BBB+AAA"):
            raise SystemExit("Removing the digest check did not expose publication and decoder faults.")
    elif expected_lines != actual_lines:
        raise SystemExit("Probe differs from observations.")
    else:
        print("Probe matches observations.")


if __name__ == "__main__":
    main()
