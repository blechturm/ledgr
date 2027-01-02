"""Development fixtures only. Repeat with genuine records before close."""
import contextlib, hashlib, json, os, subprocess, sys, tarfile, tempfile
from pathlib import Path
from zipfile import ZipFile

script = Path(__file__).with_name("publish.py").resolve()
def git(*args): return subprocess.check_output(["git","-c","safe.directory=*","-C",".",*args]).decode().strip()
def sha(data): return hashlib.sha256(data).hexdigest()
def save(name, value): (root/name).write_text(json.dumps(value))
def zipfile(number, files):
    with ZipFile(root/f"{number}.zip","w") as z:
        for name, data in files.items(): z.writestr(name,data)
def pack(files, target):
    with tarfile.open(target,"w") as tar:
        for name,data in files.items():
            Path(name).write_bytes(data)
            tar.add(name,"./"+name)
def case(label, reason="", job="check", flags=()):
    result = subprocess.run([sys.executable,"-I",*flags,script,"saved",root,job],capture_output=True,text=True)
    if result.returncode != bool(reason) or result.stderr.strip() != reason:
        raise SystemExit(label+" failed "+result.stderr)
    print(label, reason or "PASS")

with tempfile.TemporaryDirectory() as tmp, contextlib.chdir(tmp):
    os.environ.update(HOME=tmp, XDG_CONFIG_HOME=tmp, GIT_CONFIG_NOSYSTEM="1", GIT_CONFIG_GLOBAL=os.devnull)
    root = Path("development")
    root.mkdir()
    git("init","-q")
    os.environ.update(GIT_AUTHOR_NAME="fixture",GIT_AUTHOR_EMAIL="fixture@example.invalid",GIT_COMMITTER_NAME="fixture",GIT_COMMITTER_EMAIL="fixture@example.invalid")
    Path(".github/workflows").mkdir(parents=True)
    for name in ("publish","pkgdown"): Path(f".github/workflows/{name}.yaml").write_text("development")
    base = Path("dev/bench/v0_2_2_long_window_regression/evidence/terminal_release")
    base.mkdir(parents=True)
    for name in ("expected.json","identity_transition.json"): (base/name).write_text(name)
    git("add",".github","dev")
    git("commit","-qm","candidate")
    c = git("rev-parse","HEAD")
    build = dict(compiler="fixture",outputs={"native":sha(b"x")})
    files = {f"clone-{i}/build.json":json.dumps(build) for i in (1,2)}
    files["manifest.csv"] = "path,sha256\n"+"".join(f"{n},{sha(v.encode())}\n" for n,v in files.items())
    for name,data in files.items():
        path = Path("dev/release_evidence/terminal")/name
        path.parent.mkdir(parents=True,exist_ok=True)
        path.write_bytes(data.encode())
    git("add","dev")
    git("commit","-qm","evidence")
    e = git("rev-parse","HEAD")
    branch = "cert/v0.3.0-1"
    save("context",["development/repo",branch,"2","4"])
    success = dict(status="completed",conclusion="success")
    repo = dict(full_name="development/repo")
    run = dict(**success,id=1,run_attempt=1,repository=repo,head_repository=repo,head_sha=c,head_branch=branch,event="push",path=".github/workflows/certify.yaml")
    save("jobs",dict(total_count=1,jobs=[dict(**success,name="Certify / G10 final")]))
    for name,value in dict(repo=dict(default_branch="main"), pages=dict(build_type="workflow"),
            env=dict(deployment_branch_policy=dict(custom_branch_policies=True,protected_branches=False)),
            policy=dict(total_count=1,branch_policies=[dict(type="branch",name=branch)])).items():
        save(name,value)
    rule = dict(id=9,target="branch",name="main",source="development/repo",source_type="Repository",conditions={"ref_name":{"include":["~DEFAULT_BRANCH"]}},rules=[{"type":"deletion"}],enforcement="active",updated_at="2026-12-31T12:00:00Z",current_user_can_bypass="never")
    save("list",[[{"id":9}]])
    save("effective",[rule["rules"]])
    save("main",dict(commit=dict(sha=c),protection={"enabled":True}))
    save("tags",[])
    for i,name in enumerate(("cert-g0","cert-site","cert-evidence-1","github-pages"),1): save(name,dict(total_count=1,artifacts=[dict(name=name,id=i,expired=False)]))
    site = {".nojekyll":b"","index.html":b"ok","a":b"a"}
    identity = sha("".join(f"{sha(v)}  ./{n}\n" for n,v in sorted(site.items())).encode())
    rules = sha(json.dumps([[[{"id":9},{k:v for k,v in rule.items() if k!="current_user_can_bypass"}]],rule["rules"],{"enabled":True}],sort_keys=True).encode())
    archive = "ledgr_0.3.0.tar.gz"
    g0 = {"evidence.sha":e+"\n","tarball.sha256":sha(b"x")+"  "+archive+"\n"}
    def blob(name): return git("rev-parse",c+":"+(base/name).as_posix())
    proof = dict(candidate=c,evidence=e,pin_blob=blob("expected.json"),transition_blob=blob("identity_transition.json"),
                 checks=["success"]*7,clones=[build]*2,transport=dict(parent=c,files={n:sha(v.encode()) for n,v in files.items()}))
    key = "jobs/cert-job-1-cert-terminal-job/terminal.json"
    bundle = {key:json.dumps(proof),"jobs/cert-job-1-site/site.sha256":identity,**{"jobs/cert-job-1-cert-build-job/g0/"+n:v for n,v in g0.items()}}
    zipfile(3,bundle)
    q = dict(candidate=c,evidence=e,bootstrap=c,qualification="Development fixture",certification_run="1",attempt="1",site_sha256=identity,tarball_sha256=sha(b"x"),bundle_sha256=sha((root/"3.zip").read_bytes()),ruleset_sha256=rules)
    for name,value in [("inputs",q),("run",run),("9",rule)]: save(name,value)
    zipfile(1,{**g0,archive:b"x"})
    pack(site,"site.tar")
    zipfile(2,{"site.tar":Path("site.tar").read_bytes()})
    case("development")
    for field,value,reason in [("head_branch","cert/scratch-1","ineligible certification ref"),("conclusion","failure","unsuccessful certification attempt"),("repository",dict(full_name="other"),"foreign certification")]:
        save("run",{**run,field:value})
        case(field,reason)
    save("run",run)
    zipfile(1,{**g0,archive:b"y"})
    case("byte","archive SHA-256")
    zipfile(1,{**g0,archive:b"x"})
    for label,change in [("edit",{"a":b"b"}),("add",{"b":b"a"}),("remove",{"a":None}),("rename",{"a":None,"b":b"a"})]:
        pack({k:v for k,v in (site|change).items() if v is not None},"changed.tar")
        zipfile(2,{"site.tar":Path("changed.tar").read_bytes()})
        case(label,"certified site")
    zipfile(2,{"site.tar":Path("site.tar").read_bytes()})
    git("replace","--graft",e)
    case("parent","evidence parent")
    git("replace","-d",e)
    original = (root/"3.zip").read_bytes()
    zipfile(3,{**bundle,key:json.dumps({k:v for k,v in proof.items() if k!="pin_blob"})})
    case("binding","terminal pin_blob")
    for field in ("pin_blob","transition_blob"):
        zipfile(3,{**bundle,key:json.dumps({**proof,field:c})})
        case(field,"terminal "+field)
    (root/"3.zip").write_bytes(original)
    for field,value,reason in [("updated_at","later","visible rules changed"),("updated_at",None,"ruleset incomplete updated_at"),("current_user_can_bypass","always","ruleset actor bypass")]:
        save("9",{**rule,field:value})
        case(field,reason)
    save("9",rule)
    save("main",dict(commit=dict(sha=e),protection={"enabled":True}))
    case("history","main cannot fast-forward")
    release = dict(tag_name="v0.3.0",draft=False,prerelease=False,body=q["qualification"],assets=[dict(name=p.name,digest="sha256:"+sha(p.read_bytes())) for p in (root/"assets").iterdir()])
    zipfile(4,{"artifact.tar":Path("site.tar").read_bytes()})
    published = {"published-main":dict(commit=dict(sha=c)),"published-tags":[dict(ref="refs/tags/v0.3.0",object=dict(sha=c))],"release":release}
    for name,value in published.items(): save(name,value)
    case("website",job="website")
    for name,value,reason in [("published-main",dict(commit=dict(sha=e)),"published main"),("published-tags",[],"published tag"),("release",dict(release,assets=[]),"Release assets")]:
        save(name,value)
        case(name,reason,"website")
        save(name,published[name])
    pack({k:v for k,v in site.items() if not k.startswith(".")},"changed.tar")
    case("pre-write dotfile","Pages package","release",("-c", """
import runpy, shutil, sys
copy = shutil.copyfile
shutil.copyfile = lambda src, dst: copy("changed.tar" if dst.name == "artifact.tar" else src, dst)
sys.argv.pop(0)
runpy.run_path(sys.argv[0])
"""))
    zipfile(4,{"artifact.tar":Path("changed.tar").read_bytes()})
    case("dotfile","Pages package","website")
print("LEDGR_PUBLISH_FIXTURES_OK")
