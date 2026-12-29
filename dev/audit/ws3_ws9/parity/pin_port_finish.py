"""Copy new evidence, summarize observations and check scope/path hygiene.

Arguments: repository root, combined results directory, recorded results directory.
Existing identical evidence is retained; tracked files refuse overwrite.
"""
import csv
import json
import shutil
import subprocess
import sys
from collections import Counter, defaultdict
from pathlib import Path

root = Path(sys.argv[1]).resolve()
source = Path(sys.argv[2])
recorded = Path(sys.argv[3])
dest = root / 'dev/audit/ws3_ws9/parity'
gitdir = (root / '.git').read_text().strip().removeprefix('gitdir: ')

def copy_new(path, target):
    if target.exists() and target.read_bytes() == path.read_bytes():
        return
    if target.exists():
        tracked = subprocess.run(['git', '--git-dir=' + gitdir, 'ls-files', '--error-unmatch', '--', target.relative_to(root).as_posix()],
                                 cwd=root, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        assert tracked.returncode == 1, 'Refusing to overwrite tracked evidence: ' + target.name
    shutil.copyfile(path, target)

def read(path):
    with path.open(encoding='utf-8-sig', newline='') as f:
        return list(csv.DictReader(f))

run_path = next(source.glob('*_runs.csv'))
prefix = run_path.name.removesuffix('_runs.csv')
runs = read(run_path)
rows = read(source / (prefix + '.csv'))
classes = read(dest / 'pin_port_classes.csv')
assert len(classes) == 235 and len({r['workload'] for r in classes}) == 235
expected = {r['workload'] for r in classes if r['ported'] == 'yes' and r['step'] != '0'}
assert {r['case'] for r in runs} == expected
assert len(runs) == len(expected)
for path in source.glob('*.csv'):
    target = dest / path.name
    copy_new(path, target)
target = dest / (prefix + '_recorded_runs.csv')
recorded_path = recorded / (prefix + '_runs.csv')
copy_new(recorded_path, target)

statuses = defaultdict(set)
different = set()
compared = set()
value_diff = set()
for row in rows:
    id = row['case'].split('/')[0]
    compared.add(id)
    if row['status'] != 'same':
        different.add(id)
        statuses[row['status']].add(id)
    if row['status'].startswith('values differ'):
        value_diff.add(id)
print('Recipe outcomes:', dict(Counter(r['outcome'] for r in runs)))
print('Workloads attempted:', len(runs))
print('Workloads compared:', len(compared))
print('Workloads without a non-same comparison:', len(compared - different))
print('Their names:', ', '.join(sorted(compared - different)))
print('Workloads with a non-same comparison:', len(different))
print('Workloads with shared-column value differences:', len(value_diff))
print('Workloads by difference status:', json.dumps({k: len(v) for k, v in statuses.items()}, indent=2))
print('First logged error stages:', dict(Counter(r['stage'].split('; ')[0] for r in runs if r['stage'] != 'done')))
print('Stages including later reader refusals:', dict(Counter(s for r in runs if r['stage'] != 'done' for s in r['stage'].split('; '))))
print('Strategy repairs:', dict(Counter(r['strategy_repair'] for r in runs)))
print('Class totals:', dict(Counter(r['class'] for r in classes)))
print('Rows compared:', len(rows))
print('Detailed difference kinds:', len(read(source / (prefix + '_kinds.csv'))))
print('Not-compared rows:', len(read(source / (prefix + '_not_compared.csv'))))
print('Not-compared table names:', sorted({r['table'] for r in read(source / (prefix + '_not_compared.csv'))}))
print('Decision-key differences:', sorted({r['case'].split('/')[0] for r in rows if r['status'].startswith('keys differ')}))
print('Stopped or refused workloads:', json.dumps([{k: r[k] for k in ('case', 'stage', 'condition_class')} for r in runs if r['stage'] != 'done'], indent=2))
print('Recorded strategy demonstration:', dict(Counter(r['outcome'] for r in read(recorded_path))))

changed = subprocess.check_output(['git', '--git-dir=' + gitdir, 'status', '--porcelain', '--untracked-files=all'], cwd=root, text=True)
new_files = []
for line in changed.splitlines():
    assert line.startswith('?? '), 'An existing tracked file changed: ' + line
    rel = line[3:]
    assert rel.startswith('dev/audit/ws3_ws9/parity/') or rel == 'dev/audit/ws3_ws9/night/codex_report_prep_2.md', rel
    new_files.append(root / rel)
parts = list(root.parts)
user_at = next(i for i, p in enumerate(parts) if p.lower() == 'users')
forbidden = [parts[user_at + 1], 'Users' + '/']
for path in new_files:
    text = path.read_text(encoding='utf-8-sig')
    for token in forbidden:
        assert token.lower() not in text.lower(), 'Forbidden path token in ' + path.name
print('Scope and path checks:', len(new_files), 'new files inspected; no forbidden token found')
