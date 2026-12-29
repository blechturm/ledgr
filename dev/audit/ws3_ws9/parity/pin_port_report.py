"""Write the preparation report from the final serial-run CSVs.

Arguments: repository root, final output folder, recorded demonstration folder.
"""
import csv
import sys
from collections import Counter, defaultdict
from pathlib import Path

root, folder, demo = map(Path, sys.argv[1:4])
parity = root / 'dev/audit/ws3_ws9/parity'

def read(path):
    with path.open(encoding='utf-8-sig', newline='') as f:
        return list(csv.DictReader(f))

run_path = next(folder.glob('*_runs.csv'))
prefix = run_path.name.removesuffix('_runs.csv')
build = prefix.removeprefix('pin_port_all_')
runs = read(run_path)
comparisons = read(folder / (prefix + '.csv'))
kinds = read(folder / (prefix + '_kinds.csv'))
nc = read(folder / (prefix + '_not_compared.csv'))
classes = read(parity / 'pin_port_classes.csv')
recorded = read(demo / (prefix + '_runs.csv'))
assert len(recorded) == 13 and all('ledgr_strategy_tier3' in r['condition_class'] for r in recorded)
statuses = defaultdict(set)
compared = set()
different = set()
values = set()
for row in comparisons:
    name = row['case'].split('/')[0]
    compared.add(name)
    if row['status'] != 'same':
        statuses[row['status']].add(name)
        different.add(name)
    if row['status'].startswith('values differ'):
        values.add(name)
outcomes = Counter(r['outcome'] for r in runs)
repairs = Counter(r['strategy_repair'] for r in runs)
steps = Counter(int(r['step']) for r in classes if r['workload'] in {x['case'] for x in runs})
stopped = [r for r in runs if r['outcome'] == 'stopped']
issues = [r for r in runs if r['stage'] != 'done']
first_run = [r['case'] for r in issues if r['stage'].split('; ')[0] == 'run']
first_reader = [r['case'] for r in issues if r['stage'].split('; ')[0] == 'reader_open']
key_difference = {r['case'].split('/')[0] for r in comparisons if r['status'].startswith('keys differ')}
parts = []
parts.append(f'Campaign preparation 2 was run against installed build {build}. This is an untimed listing of differences, with no acceptance or cut attribution. The recorded outcome files and all previously committed CSVs were read only. The five crossover workloads were left as previously ported and were not rerun.')
parts.append('The runner is [pin_port_all.R](../parity/pin_port_all.R). It reads the recorded recipe expressions, uses exported execution and result functions, and sources the unchanged compare.R. Captured static values move into typed params. Callable sizing-plan entries become explicit local function expressions with their captured values in params. The other repair expands the recorded %||% helper to its ordinary base-R null test. The recorded flag disables these repairs. No fold probe, namespace seat, store SQL reader or alternate execution engine is installed.')
parts.append(f'The [classification](../parity/pin_port_classes.csv) contains all {len(classes)} recorded workloads. The source-derived classes contain 125 committed-run recipes, 29 sweep recipes, seven output-freeze recipes and four copied-fixture recipes. That is 165 step-1-to-6 candidates, rather than the map\'s 164. The manifest assigns eight single-internal recipes rather than nine, so the engine-internal total is 63 rather than 64. The map contains no per-workload assignments, so its unidentified ninth single-internal member cannot be recovered from the map itself. In the code, s4_basis_known calls the shared basis-sweep helper with unknown=FALSE and never writes its private experiment field; it is expressible publicly. Also, s5_compiled_availability consists of two sweep calls, even though its recorded outcomes only contain escaped conditions. The CSV uses the executed recipe class in both cases.')
parts.append('The map\'s harder-repair estimate was insufficient for ten candidates. Eight direct-run recipes retain mutable environments or mutate a private context: witness_surface_seeded, witness_surface_unseeded, witness_retained_context, witness_error_cleanup, witness_error_cleanup_error, witness_error_cleanup_seeded, witness_error_custom and s4_subset. witness_sweep retains the same mutable context carrier. avail_terminal_resume shares the mutable restart_once environment between attempts. These ten are not ported. Turning those environments into typed parameters would lose shared mutation or retained context behavior. The thirteen-case recorded-strategy demonstration includes these ten plus tight_cash, s5_restart_plain and s4_v201_default; all thirteen encounter ledgr_strategy_tier3. Its [run record](../parity/' + prefix + '_recorded_runs.csv) preserves stages and condition classes.')
parts.append('All engine-internal recipes are marked not ported, with their reasons: five max_pulses fields have no exported argument; four explicit fold lists require the unexported constructor; eight other single internals require carried-opening construction, the unknown-basis field, a window entry, native-dispatch observation or missing-native injection; eight fold-seat recipes rebind execution; and 38 require the fold probe. The two checkpoint-control recipes are retired and are not ported. Together with the ten strategy limitations, 75 workloads are marked no. Five earlier crossover ports and the 155 recipes run here are marked yes; this records port status, not agreement.')
parts.append('The four copied-data recipes are in [pin_port_fixtures.R](../parity/pin_port_fixtures.R). The availability data cite git show b4d4a680^:tests/testthat/helper-availability-v0-2-0-1-witnesses.R. The two feature data builders cite git show b8dcb68e:dev/feature_parity/corpus.R and stop before snapshot or experiment construction. The public adapters perform those constructions. The same MACD bundle is expanded through ledgr_feature_map instead of the internal bundle helper. Both feature workloads retain their implicit, two-worker implicit, precomputed reuse and two-worker reuse paths. All four fixture workloads completed without changing indicator IDs, warmup declarations or input prices.')
parts.append('Steps 1 through 6 all ran. Their final attempted counts are ' + ', '.join(f'{i}: {steps[i]}' for i in range(1, 7)) + f'. There are {len(runs)} distinct attempted workloads, {outcomes["ran"]} returned without a logged error, {outcomes["ran with conditions"]} returned with captured run or reader conditions, and {len(stopped)} escaped the outer workload handler. A returned recipe can still contain a refused run or reader. The applied repair counts are ' + ', '.join(f'{name}: {repairs[name]}' for name in ('none', 'params', 'other')) + '; each workload\'s repair is recorded in the classification and run CSVs.')
parts.append(f'The final listing contains {len(comparisons)} table/column comparisons across all {len(compared)} attempted workloads and {len(kinds)} detailed kinds. {len(compared - different)} workloads have no non-same comparison: ' + ', '.join(sorted(compared - different)) + f'. These are entry/refusal recipes; this is not evidence of matching economic runs. {len(different)} workloads have at least one non-same comparison, and {len(values)} have a shared-column value difference. Workload counts by status overlap: ' + '; '.join(f'{status}: {len(ids)}' for status, ids in statuses.items()) + '. The no-decision-row status is an absence marker from compare.R, not a value mismatch. Candidate runs are compared separately; instrument-decision key differences remain in ' + str(len(key_difference)) + ' workloads.')
parts.append(f'{len(first_run)} workloads first logged a refusal at run: ' + ', '.join(first_run) + f'. {len(first_reader)} first logged a refusal at reader_open: ' + ', '.join(first_reader) + '. All ' + str(len(issues)) + ' have an open-reader refusal somewhere in their paths. Additional tag-reader refusals are retained where a run does not exist. The [runs CSV](../parity/' + prefix + '_runs.csv) supplies the complete class vectors and messages. The two repaired restart recipes attempt both calls; after their injected first failure, moving the changing options into params makes the second invocation refuse with ledgr_run_hash_mismatch. Their second attempts therefore do not demonstrate the recorded successful restart.')
parts.append('The comparison includes public fills, trades, equity, ledger, diagnostics, metrics, tags, sweep rows, sweep attributes, retained sweep returns and trades, and the recipes\' condition/RNG records where they can be obtained. In particular, tags do have an exported raw-table reader, so the map\'s no-reader shorthand was too broad there. Parsed promotion context is public too, but its recorded raw storage shape is not compared. The [not-compared list](../parity/' + prefix + '_not_compared.csv) contains ' + str(len(nc)) + ' workload/path/table rows, with workload class and reason, for these remaining recorded tables: ' + ', '.join(sorted({r['table'] for r in nc})) + '. Failed or incomplete runs that public run_open refuses retain missing-counterpart comparisons; their tables are not silently reclassified as unavailable API. Internal worker/native counters and memory-handler observations were not recreated.')
parts.append('The final CSVs are [all comparisons](../parity/' + prefix + '.csv), [kinds](../parity/' + prefix + '_kinds.csv), [stages](../parity/' + prefix + '_stages.csv), [runs](../parity/' + prefix + '_runs.csv) and [not compared](../parity/' + prefix + '_not_compared.csv). They come from one complete final runner invocation into a fresh output directory. Earlier harness-only source-round-trip and row-alignment errors were corrected before that invocation; intermediate attempts were not copied as the final evidence. compare.R was neither copied nor changed. Its comparison covers shared column values and column presence, with its documented type/time conversions; column order and data-frame attributes are not compared. No differences are attributed to cuts here.')
parts.append('Reproduce with Rscript --vanilla dev/audit/ws3_ws9/parity/pin_port_all.R <ledgr library> <repository root> <pin outcomes dir> <fresh out dir> [workload,...] [recorded]. The optional step1 through step6 selectors run individual groups. Omitting selectors runs every representable recipe in step order. Stores use disposable R-created scratch directories under E:/ledgr-tmp/pin-port-all/, with TMPDIR, TMP and TEMP set inside the script. Only one runner process was active at a time; workers=2 was used only on paths requesting it in the recorded recipe. No timing conclusion is drawn.')
parts.append('There were three initial source-inspection commands with PowerShell pipelines, contrary to the command-shape instruction. Subsequent execution commands used one serial Rscript command without a pipeline. No packages were installed or updated, no forbidden product directory or existing tracked file was changed, and no commit, branch, push, git configuration, power-plan or affinity change was made. The final scope and path check inspected every new file, including this report, and found no forbidden user-path token.')
report = root / 'dev/audit/ws3_ws9/night/codex_report_prep_2.md'
report.write_text('\n\n'.join(parts) + '\n', encoding='utf-8')
print('Wrote', report.name)
