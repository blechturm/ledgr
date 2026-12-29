"""Usage: python -B pin_capture_priority_extract.py <checkout> <fresh-recipe-dir>
Extract only the recording commit's runner/fixtures, never its product code.
"""
import pathlib
import re
import subprocess
import sys

root, out = map(pathlib.Path, sys.argv[1:])
gitdir = (root / '.git').read_text().strip().removeprefix('gitdir: ')
commit = 'e3751521a8d7db72df459e2d94cd5017d1cbfa17'
files = ['dev/lean_core/parity/' + f for f in (
    'loop_parity.R', 'prep_fixture.R', 'loop_workloads.R',
    'loop_workloads_slice2.R', 'loop_workloads_slice3.R',
    'loop_workloads_slice4.R', 'loop_workloads_slice5.R',
    'loop_workloads_features.R')]
files += ['dev/bench/v0_2_3_output_freeze/' + f for f in ('lib.R', 'fixtures.R', 'guts.R')]
files += ['dev/bench/v0_2_3_ws16_entry/workloads.R', 'dev/spikes/r_floor/fixture.R',
          'dev/feature_parity/corpus.R',
          'tests/testthat/helper-availability-v0-2-0-1-witnesses.R']
out.mkdir(parents=True, exist_ok=False)
for path in files:
    data = subprocess.check_output(['git', '--git-dir=' + gitdir,
                                    'show', commit + ':' + path], cwd=root)
    if re.search(rb'[A-Za-z]:[/\\]Users[/\\]', data, re.I):
        raise ValueError('Personal path in historical source: ' + path)
    target = out / path
    target.parent.mkdir(parents=True, exist_ok=True)
    target.write_bytes(data)
(out / 'recording.txt').write_text(commit + '\n' + '\n'.join(files) + '\n', encoding='utf-8')
print('Extracted recording runner and fixtures:', len(files))
