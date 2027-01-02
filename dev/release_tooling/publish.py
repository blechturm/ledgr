"""Run from the full candidate checkout: publish.py fetch|saved DIRECTORY JOB."""
import hashlib, json, os, re, shutil, subprocess, sys, tarfile
from pathlib import Path
from zipfile import ZipFile

archive = "ledgr_0.3.0.tar.gz"
tag = "v0.3.0"
def require(ok, reason):
    if not ok: raise SystemExit(reason)
def digest(data): return hashlib.sha256(data).hexdigest()
def read(name): return json.loads((root / name).read_bytes())
def git(*args): return subprocess.check_output(["git", "-c", "safe.directory=*", "-C", ".", *args])
def download(name, path, *flags):
    with (root / name).open("wb") as out:
        subprocess.run(["gh", "api", os.environ["API"] + path, *flags], stdout=out, check=True)

def fetch():
    download(state+"main", "/branches/main")
    download(state+"tags", "/git/matching-refs/tags/"+tag)
    if post: download("release", "/releases/tags/"+tag)
    if job == "readback": return
    run, attempt = q["certification_run"], q["attempt"]
    require(re.fullmatch("[1-9][0-9]*", run) and attempt in ("1","2"), "run or attempt input")
    endpoint = f"/actions/runs/{run}/attempts/{attempt}"
    download("run", endpoint)
    download("jobs", endpoint+"/jobs?per_page=100")
    for number, names in [(run, ["cert-g0","cert-site","cert-evidence-"+attempt]), (publication, ["github-pages"] if post else [])]:
        for name in names:
            download(name, f"/actions/runs/{number}/artifacts?name={name}")
            for item in read(name)["artifacts"]:
                download(str(item["id"])+".zip", f"/actions/artifacts/{int(item['id'])}/zip")
    if not post:
        download("repo", "")
        download("pages", "/pages")
        download("env", "/environments/github-pages")
        download("policy", "/environments/github-pages/deployment-branch-policies")
        download("effective", "/rules/branches/main", "--paginate", "--slurp")
        download("list", "/rulesets?includes_parents=true", "--paginate", "--slurp")
        for rule in sum(read("list"), []):
            download(str(rule["id"]), f"/rulesets/{int(rule['id'])}?includes_parents=true")

def artifact(name):
    items = read(name)
    require(items["total_count"] == len(items["artifacts"]) == 1, name+" count")
    item = items["artifacts"][0]
    require(item["name"] == name and item["expired"] is False, name+" unavailable")
    require(name != "github-pages" or str(item["id"]) == package, "Pages package ID")
    return root / (str(item["id"])+".zip")

def rules_hash():
    rules = []
    for item in sum(read("list"), []):
        rule = read(str(item["id"]))
        require(rule.get("current_user_can_bypass") == "never", "ruleset actor bypass")
        for key in ("id","name","target","source","source_type","enforcement","conditions","rules","updated_at"):
            require(rule.get(key) and rule[key] == item.get(key, rule[key]), "ruleset incomplete "+key)
        for obj in (rule, item):
            obj.pop("bypass_actors", None)
            obj.pop("current_user_can_bypass", None)
        rules.append([item, rule])
    effective = sum(read("effective"), [])
    require(rules and effective, "incomplete effective rules")
    return digest(json.dumps([rules, effective, read("main")["protection"]], sort_keys=True).encode())

def site(path, reason):
    files = {}
    with tarfile.open(path) as tar:
        for entry in tar:
            if entry.isdir(): continue
            name = entry.name.removeprefix("./")
            require(entry.isfile() and name not in files and not name.startswith("/") and ".." not in name.split("/"), reason)
            files[name] = digest(tar.extractfile(entry).read())
    lines = []
    for name in sorted(files):
        escaped = name.replace("\\", "\\\\").replace("\n", "\\n").replace("\r", "\\r")
        lines.append(("\\" if escaped != name else "") + files[name]+"  ./"+escaped+"\n")
    require("index.html" in files and digest("".join(lines).encode()) == q["site_sha256"], reason)

def check():
    run, jobs = read("run"), read("jobs")
    require(re.fullmatch(r"cert/v0\.3\.0-[1-9][0-9]*", run["head_branch"]), "ineligible certification ref")
    require(run["repository"]["full_name"] == run["head_repository"]["full_name"] == repo, "foreign certification")
    require(run["head_sha"] == sha and run["head_branch"] == branch and run["path"] == ".github/workflows/certify.yaml" and run["event"] in ("push","workflow_dispatch"), "certification source")
    require(str(run["id"]) == q["certification_run"] and str(run["run_attempt"]) == q["attempt"] and run["status"] == "completed" and run["conclusion"] == "success", "unsuccessful certification attempt")
    final = [j for j in jobs["jobs"] if j["name"] == "Certify / G10 final"]
    require(len(jobs["jobs"]) == jobs["total_count"] and len(final) == 1 and final[0]["status"] == "completed" and final[0]["conclusion"] == "success", "G10 result")
    require(q["qualification"].strip(), "empty qualification")
    assets.mkdir(exist_ok=True)
    (assets/"qualification.md").write_bytes(q["qualification"].encode())
    with ZipFile(artifact("cert-g0")) as g0, ZipFile(artifact("cert-evidence-"+q["attempt"])) as z:
        data = g0.read(archive)
        require(digest(data) == q["tarball_sha256"], "archive SHA-256")
        (assets/archive).write_bytes(data)
        for field, value in [("tarball.sha256", digest(data)+"  "+archive), ("evidence.sha", evidence)]:
            require(g0.read(field) == (value+"\n").encode(), "G0 "+field)
        bundle = Path(z.filename)
        def latest(suffix):
            names = sorted(n for n in z.namelist() if n.startswith("jobs/cert-job-") and n.endswith(suffix))
            require(names, "missing G10 "+suffix)
            return z.read(names[-1])
        proof = json.loads(latest("-cert-terminal-job/terminal.json"))
        require(proof.get("candidate") == sha and proof.get("evidence") == evidence and proof["transport"]["parent"] == sha and proof.get("checks") == ["success"]*7, "terminal bindings")
        base = "dev/bench/v0_2_2_long_window_regression/evidence/terminal_release/"
        for key, name in [("pin_blob","expected.json"), ("transition_blob","identity_transition.json")]:
            require(proof.get(key) == git("rev-parse", sha+":"+base+name).decode().strip(), "terminal "+key)
        require(latest("-site/site.sha256").decode().strip() == q["site_sha256"], "G7 site identity")
        for field in ("tarball.sha256","evidence.sha"): require(latest("-cert-build-job/g0/"+field) == g0.read(field), "G10 "+field)
    require(git("rev-parse", evidence+"^@").decode().split() == [sha], "evidence parent")
    prefix = "dev/release_evidence/terminal/"
    (assets/"terminal.zip").write_bytes(git("archive","--format=zip",evidence,prefix))
    with ZipFile(assets/"terminal.zip") as z:
        require({n[len(prefix):]:digest(z.read(n)) for n in z.namelist() if not n.endswith("/")} == proof["transport"]["files"] and "manifest.csv" in proof["transport"]["files"], "terminal files")
        builds = [json.loads(z.read(prefix+f"clone-{i}/build.json")) for i in (1,2)]
        require(all(b["compiler"] and b["outputs"] for b in builds) and proof.get("clones") == [{k:b[k] for k in ("compiler","outputs")} for b in builds], "terminal builds")
    require(digest(bundle.read_bytes()) == q["bundle_sha256"], "G10 bundle SHA-256")
    shutil.copyfile(bundle, assets/"evidence.zip")
    with ZipFile(artifact("cert-site")) as z: (root/"site.tar").write_bytes(z.read("site.tar"))
    site(root/"site.tar", "certified site")
    if job == "website":
        with ZipFile(artifact("github-pages")) as z:
            require(z.namelist() == ["artifact.tar"], "Pages ZIP contents")
            (root/"artifact.tar").write_bytes(z.read("artifact.tar"))
    else: shutil.copyfile(root/"site.tar", root/"artifact.tar")
    site(root/"artifact.tar", "Pages package")

def destination():
    main = read(state+"main")["commit"]["sha"]
    tags = [t["object"]["sha"] for t in read(state+"tags") if t["ref"] == "refs/tags/"+tag]
    if post:
        require(main == sha, "published main")
        require(tags == [sha], "published tag")
        release = read("release")
        require(release["tag_name"] == tag and release["draft"] is release["prerelease"] is False and release["body"].strip() == q["qualification"].strip(), "Release status or notes")
        require(sorted((a["name"],a["digest"]) for a in release["assets"]) == sorted((p.name,"sha256:"+digest(p.read_bytes())) for p in assets.iterdir()), "Release assets")
        return
    require(not tags, "existing tag")
    require(read("repo")["default_branch"] == "main" and read("pages")["build_type"] == "workflow", "default branch or Pages source")
    require(read("env")["deployment_branch_policy"] == dict(custom_branch_policies=True, protected_branches=False), "Pages policy")
    policy = read("policy")
    require(policy["total_count"] == 1 and [(p["type"],p["name"]) for p in policy["branch_policies"]] == [("branch",branch)], "Pages dispatch ref")
    require(rules_hash() == q["ruleset_sha256"], "visible rules changed")
    for old, new, reason in [(main,sha,"main cannot fast-forward"),(q["bootstrap"],main,"bootstrap ancestry")]:
        require(git("merge-base",old,new).decode().strip() == old, reason)
    for workflow in ("publish","pkgdown"):
        path = ":.github/workflows/"+workflow+".yaml"
        require(git("rev-parse",q["bootstrap"]+path) == git("rev-parse",main+path) == git("rev-parse",sha+path), workflow+" bootstrap")
    (root/"main.sha").write_text(main+"\n")

mode, folder, job = sys.argv[1:]
root = Path(folder)
assets = root/"assets"
post = job in ("website","readback")
state = "published-" if post else ""
if mode == "fetch" and job != "readback":
    root.mkdir()
    (root/"inputs").write_text(os.environ["INPUTS"])
    (root/"context").write_text(json.dumps([os.environ["GITHUB_"+k] for k in ("REPOSITORY","REF_NAME","RUN_ID")] + [os.getenv("PACKAGE")]))
q = read("inputs")
sha, evidence = q["candidate"], q["evidence"]
require(all(re.fullmatch("[0-9a-f]{40}", x) for x in (sha,evidence,q["bootstrap"])), "commit SHA input")
repo, branch, publication, package = read("context")
if mode == "fetch": fetch()
if job != "readback": check()
destination()
