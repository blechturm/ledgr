"""Usage: python -B pin_owed_verify_paths.py <own-prep15-output>
Stream-scan text and binary outputs; RDS contents are checked by pin_owed_verify.R.
"""
import pathlib
import re
import sys

root = pathlib.Path(sys.argv[1])
assert str(root).replace('\\', '/').startswith('E:/ledgr-tmp/pin-port-all/')
pattern = re.compile(rb'[A-Za-z]:[/\\]+[Uu]sers[/\\]+')
bad, count, size = [], 0, 0
for path in root.rglob('*'):
    if not path.is_file() or path.suffix.lower() == '.rds':
        continue
    count += 1
    carry = b''
    with path.open('rb') as handle:
        while chunk := handle.read(1048576):
            size += len(chunk)
            if pattern.search(carry + chunk):
                bad.append(str(path.relative_to(root)))
                break
            carry = chunk[-256:]
print('Non-RDS files scanned:', count, 'bytes:', size, 'personal-locator files:', bad)
assert not bad
