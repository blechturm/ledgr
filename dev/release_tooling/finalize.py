"""Reconcile the native attempt census and assemble the certification evidence."""

import json
import os
import re
import shutil
import subprocess
from pathlib import Path


def api_pages(endpoint):
    response = subprocess.run(
        ["gh", "api", "--paginate", "--slurp", endpoint],
        capture_output=True, check=True,
    )
    return json.loads(response.stdout)


def job_history(repository, run, attempt):
    entries = []
    seen = set()
    for number in range(1, attempt + 1):
        pages = api_pages(f"repos/{repository}/actions/runs/{run}/attempts/{number}/jobs")
        jobs = [job for page in pages for job in page["jobs"]]
        if not pages or len(jobs) != pages[0]["total_count"]:
            raise ValueError(f"Incomplete jobs API result for attempt {number}")
        if len({job["name"] for job in jobs}) != len(jobs):
            raise ValueError(f"Duplicate job name in attempt {number}")
        for job in jobs:
            if job.get("run_attempt", number) > number:
                raise ValueError(f"Jobs API returned a future attempt for {job['name']}")
            if job["id"] not in seen:
                seen.add(job["id"])
                job.setdefault("run_attempt", number)
                entries.append(job)
    return entries


def census(expected, history, needs, attempt, certify):
    latest = {job["name"]: job for job in history}
    errors = []
    required = {dep for dep, _, condition, _ in expected.values() if condition == "always"}
    if needs.keys() != required:
        errors.append(f"Final dependencies differ from expected: {sorted(needs.keys() ^ required)}")
    for dep, value in needs.items():
        if value["result"] != "success":
            errors.append(f"Dependency {dep}: {value['result']}")
    errors.extend(f"Unexpected job: {name}" for name in sorted(latest.keys() - expected.keys()))
    for name, (_, _, condition, steps) in expected.items():
        job = latest.get(name)
        if condition == "ordinary tier" and certify:
            if job and job["conclusion"] != "skipped":
                errors.append(f"Ordinary job should be skipped in certify tier: {name}")
            continue
        if not job:
            errors.append(f"Missing job: {name}")
            continue
        if condition == "self":
            if job["run_attempt"] != attempt or job["status"] != "in_progress":
                errors.append(f"Final job is not running in this attempt: {name}")
        elif job["status"] != "completed" or job["conclusion"] != "success":
            errors.append(f"{name}: {job['conclusion'] or job['status']}")
            continue
        required_steps = steps if condition == "self" else steps + ["Record job evidence"]
        for step in required_steps:
            matches = [item["conclusion"] for item in job["steps"] if item["name"] == step]
            if matches != ["success"]:
                errors.append(f"{name} / {step}: {matches or 'missing'}")
    return errors


def retain_native_error(repository, job, dest):
    """Keep the original error lines when a job failed outside a logged gate."""
    response = subprocess.run(
        ["gh", "api", f"repos/{repository}/actions/jobs/{job['id']}/logs"],
        capture_output=True,
    )
    lines = response.stdout.splitlines(keepends=True)
    markers = [i for i, line in enumerate(lines) if b"##[error]" in line]
    keep = sorted({i for marker in markers for i in range(max(0, marker - 4), marker + 1)})
    if response.returncode or not keep:
        return "Native error excerpt unavailable. See the job's URL and status."
    dest.mkdir(parents=True, exist_ok=True)
    (dest / "runner-errors.log").write_bytes(b"".join(lines[i] for i in keep))
    return "Native runner error excerpt retained."


def assemble():
    env = os.environ
    expected = {}
    for line in Path("dev/release_tooling/expected-jobs.txt").read_text(encoding="utf-8").splitlines():
        if not line or line.startswith("#"):
            continue
        name, dep, key, condition, steps = line.split("|")
        if name in expected or condition not in {"always", "ordinary tier", "self"}:
            raise ValueError(f"Invalid census row: {line}")
        expected[name] = (dep, key, condition, steps.split(";") if steps else [])

    repository, run = env["GITHUB_REPOSITORY"], env["GITHUB_RUN_ID"]
    attempt = int(env["GITHUB_RUN_ATTEMPT"])
    root = Path(env["RUNNER_TEMP"])
    output = root / "cert-evidence"
    output.mkdir(exist_ok=True)
    scratch = env["GITHUB_REF"].startswith("refs/heads/cert/scratch-")
    report = {
        "repository": repository, "run": int(run), "attempt": attempt,
        "ref": env["GITHUB_REF"], "scratch": scratch,
        **{key: env[key.upper()] or None for key in (
            "candidate", "evidence", "version", "tarball_sha", "tarball_artifact",
            "site_sha", "site_artifact", "workflow_sha", "workflow_ref",
        )},
    }
    errors = []
    if attempt > 2:
        errors.append("Certification permits one native retry")
    history = []
    try:
        history = job_history(repository, run, attempt)
        errors.extend(census(expected, history, json.loads(env["NEEDS"]), attempt, env["CERTIFY_TIER"] == "certify"))
    except (OSError, ValueError, KeyError, subprocess.CalledProcessError) as err:
        errors.append(f"Cannot verify job census: {err}")

    verified = [job for job in history if job["conclusion"] == "success"]
    terminal = None
    for job in history:
        _, key, condition, _ = expected.get(job["name"], ("-", "-", "", []))
        if condition == "ordinary tier" and env["CERTIFY_TIER"] == "certify":
            job["condition"] = "Excluded in certify tier"
        if key == "-":
            continue
        name = f"cert-output-{job['run_attempt']}-{key}"
        source = root / "job-evidence" / name
        dest = output / "jobs" / name
        if source.is_dir():
            shutil.copytree(source, dest, dirs_exist_ok=True, ignore=shutil.ignore_patterns("coverage.html"))
        session = dest / "sessionInfo.txt"
        if job in verified and (not session.is_file() or not session.stat().st_size):
            errors.append(f"Missing sessionInfo() for {name}")
        if job["conclusion"] in {"failure", "cancelled", "timed_out", "startup_failure"}:
            failure = dest / "failure"
            if not failure.exists() or not any(failure.iterdir()):
                job["diagnostic"] = retain_native_error(repository, job, failure)
        if key == "terminal" and job["conclusion"] == "success":
            try:
                terminal = json.loads((dest / "terminal.json").read_text(encoding="utf-8"))
            except (OSError, ValueError) as err:
                errors.append(f"Cannot read terminal evidence bindings: {err}")

    for key in ("candidate", "workflow_sha", "evidence", "tarball_sha", "site_sha"):
        width = 64 if key in {"tarball_sha", "site_sha"} else 40
        if not re.fullmatch(rf"[0-9a-f]{{{width}}}", report[key] or ""):
            errors.append(f"Missing or invalid identity: {key}")
    for key in ("tarball_artifact", "site_artifact", "version"):
        if not report[key]:
            errors.append(f"Missing identity: {key}")
    if report["candidate"] != report["workflow_sha"] or report["candidate"] != env["GITHUB_SHA"]:
        errors.append("Candidate, event SHA and workflow SHA differ")
    final_session = output / "sessionInfo.txt"
    if not final_session.is_file() or not final_session.stat().st_size:
        errors.append("Missing final job sessionInfo()")
    if not terminal or (
        terminal.get("candidate") != report["candidate"]
        or terminal.get("evidence") != report["evidence"]
        or terminal.get("transport", {}).get("parent") != report["candidate"]
        or not terminal.get("transport", {}).get("files")
        or not {"pin_blob", "transition_blob"} <= terminal.get("transition", {}).keys()
        or len(terminal.get("clones", [])) != 2
        or any(not clone.get("compiler") or not clone.get("outputs") for clone in terminal["clones"])
        or terminal.get("checks") != {str(i): "success" for i in range(1, 8)}
    ):
        errors.append("Missing terminal evidence bindings or results")
    report.update(jobs=history, errors=errors, terminal=terminal)
    (output / "summary.json").write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8")

    title = "DEVELOPMENT RUN, NOT RELEASE EVIDENCE" if scratch else "# Certification"
    lines = [title, ""]
    for key, value in report.items():
        if key not in {"jobs", "errors", "terminal"}:
            lines.append(f"- {key.replace('_', ' ')}: `{value if value is not None else 'unavailable'}`")
    lines.extend(["", "| Attempt | Job | Conclusion |", "| --- | --- | --- |"])
    for job in history:
        label = job["conclusion"] or "in progress at census"
        detail = job.get("condition") or job.get("diagnostic")
        if detail:
            label = f"{label} ({detail})"
        lines.append(f"| {job['run_attempt']} | [{job['name']}]({job['html_url']}) | {label} |")
    if errors:
        lines.extend(["", "## Refusals", "", *[f"- {error}" for error in errors]])
    summary = "\n".join(lines) + "\n"
    (output / "summary.md").write_text(summary, encoding="utf-8")
    with Path(env["GITHUB_STEP_SUMMARY"]).open("a", encoding="utf-8") as stream:
        stream.write(summary)
    return bool(errors)


if __name__ == "__main__":
    raise SystemExit(assemble())
