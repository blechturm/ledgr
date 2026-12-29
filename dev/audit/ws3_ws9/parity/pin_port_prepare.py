"""Rebuild copied pure-data fixtures and the classification from recorded sources.

Run after pin_port_inventory.R. Arguments: outcome-shape CSV, repository root.
No product or recorded file is changed; git is used read-only.
"""
import csv
import re
import subprocess
import sys
from pathlib import Path

root = Path(sys.argv[2]).resolve()
dest = root / 'dev/audit/ws3_ws9/parity'
gitdir = Path((root / '.git').read_text().strip().removeprefix('gitdir: '))

def historical(address):
    return subprocess.check_output(['git', '--git-dir=' + str(gitdir), 'show', address], text=True, encoding='utf-8')

def definition(text, name):
    match = re.search(r'^' + re.escape(name) + r' <- ', text, re.M)
    assert match, name
    # All selected definitions end with their closing brace at column one.
    end = text.index('\n}', match.start()) + 2
    return text[match.start():end] + '\n'

addr = 'b4d4a680^:tests/testthat/helper-availability-v0-2-0-1-witnesses.R'
old = historical(addr)
parts = ['# Pure data construction copied for the four fixture workloads.\n# Source: git show ' + addr + '\n']
for name in ['availability_v201_at', 'availability_v201_na_time', 'availability_v201_fold_fixture']:
    parts.append(definition(old, name))
addr2 = 'b8dcb68e:dev/feature_parity/corpus.R'
corpus = historical(addr2)
parts.append('# Source: git show ' + addr2 + '\n# The builders stop before snapshot/experiment construction; those public calls\n# are in pin_port_all_adapters.R. The input construction is copied verbatim.\n')
for name in ['fx_bar_native', 'fx_declared']:
    text = definition(corpus, name)
    text = text[:text.index('  snapshot <-')]
    text = text.replace(name + ' <-', 'pin_inputs_' + name + ' <-')
    text += '  list(bars = bars, facts = ' + ('NULL' if name == 'fx_bar_native' else 'facts') + ', days = days)\n}\n'
    parts.append(text)
(dest / 'pin_port_fixtures.R').write_text('\n'.join(parts), encoding='utf-8')
# Keep the recorded option-reading strategy separately from the repaired one.
(dest / 'pin_port_v201_strategy.R').write_text('# Source: git show ' + addr + '\n' + definition(old, 'availability_v201_fold_strategy'), encoding='utf-8')
(dest / 'pin_port_feature_recipes.R').write_text('# Source: git show ' + addr2 + '\n# Expand the same public bundle through the public feature-map constructor.\n' +
    definition(corpus, 'fx_e2e_features').replace('ns$ledgr_indicator_bundle_indicators', 'pin_bundle_indicators'), encoding='utf-8')

shapes = list(csv.DictReader(open(sys.argv[1], encoding='utf-8-sig')))
ids = sorted({x['workload'] for x in shapes})
points = (root / 'dev/lean_core/parity/oracle_points.R').read_text()
capacity = points[points.index('o1_capacity <-'):points.index('# (b): the 29')]
prefix = points[points.index('o1_prefix <-'):points.index('o1_observed <-')]
probe = set(re.findall(r'\b(\w+)\s*=\s*\d+L', capacity)) | set(re.findall(r'"(\w+)"', prefix))
assert len(probe) == 38
maxp = set('witness_max_pulses s2_sizing_prefix s3_prefix_declared s3_sched_prefix s5_restart_running'.split())
folds = set('walk_forward witness_walk_forward s5_walk_forward_costs s5_walk_forward_workers'.split())
seats = {x for x in ids if x.startswith('s4_wrap_')} - probe
seats |= set('witness_zero_pulses s5_reopen_incomplete s5_recover_completion'.split())
assert len(seats) == 8
single = set('s4_carried s4_carried_lots s4_basis_unknown s3_tail_gap s5_compiled_missing_native s5_compiled_lots s5_compiled_costs s5_compiled_overflow'.split())
# Feature data are copied; the same bundle expands through the public map.
fixture = set('s4_v201_default s4_v201_refuse fe_bar_native fe_declared'.split())
retired = set('witness_checkpoint_control witness_checkpoint_null'.split())
crossover = {x for x in ids if x.startswith('crossover_')}
multi = set('dense_cost dense_risk_features dense_dividend_state avail_terminal_resume avail_acquisition avail_incomplete failures'.split())
hard = set('witness_surface_seeded witness_surface_unseeded witness_retained_context witness_error_cleanup witness_error_cleanup_error witness_error_custom witness_error_cleanup_seeded s4_subset s5_restart_plain s5_restart_opening'.split())
mutable = hard - set('s5_restart_plain s5_restart_opening'.split())
rows = []
observed = {} if len(sys.argv) < 4 else {x['case']: x['strategy_repair'] for x in csv.DictReader(open(sys.argv[3], encoding='utf-8-sig'))}
for id in ids:
    cls = 'Committed run, exported functions only'; step = 1; repair = 'none'; reason = ''
    if id in crossover:
        cls = 'Crossover, already ported'; step = 0
    elif id in retired:
        cls = 'Retired at the switch'; step = 0; reason = 'The checkpoint_every control was retired'
    elif id in probe:
        cls = 'The fold probe'; step = 11; reason = 'Requires internal fold observation points or capacity injection; probe not rebuilt'
    elif id in maxp:
        cls = 'One experiment field with no exported argument (max_pulses)'; step = 7; reason = 'The recorded max_pulses field has no exported argument'
    elif id in folds:
        cls = 'Explicit fold list (walk-forward)'; step = 8; reason = 'Requires the unexported explicit fold-list constructor with the recorded windows'
    elif id in seats:
        cls = 'The fold seat rebound without the probe'; step = 10; reason = 'Rebinds the internal fold seat to alter or observe execution'
    elif id in single:
        cls = 'Other single internals'; step = 9
        if id in {'s4_carried', 's4_carried_lots'}:
            reason = 'Requires unexported ledgr_walk_forward_experiment_with_opening for the recorded carried FIFO lots and position facts'
        elif id == 's4_basis_unknown':
            reason = 'Sets private experiment field position_fact_unknown_basis; no exported argument'
        elif id == 's3_tail_gap':
            reason = 'Requires internal experiment-window, history-substrate and run-window entries with the recorded execution tail'
        elif id == 's5_compiled_missing_native':
            reason = 'Rebinds the private native dispatch function to NULL'
        else:
            reason = 'Rebinds ledgr_run_compiled_spot_fifo_batch to observe native dispatch; no public observation point'
    elif id in fixture:
        cls = 'A fixture copied from history or from dev/'; step = 6
        if not id.startswith('fe_'):
            repair = 'params'
    elif id in multi:
        cls = 'Several paths (sweep, then one run per candidate)'; step = 4
        if id == 'avail_terminal_resume':
            repair = 'other'; reason = 'Restart path captures mutable restart_once environment; typed params cannot preserve shared mutation'
    elif (any(x['workload'] == id and 'sweep' in x['table'] for x in shapes) or id == 's5_compiled_availability') and id not in hard:
        cls = 'Sweep, exported functions only'; step = 5
        if id == 'witness_sweep':
            repair = 'other'; reason = 'Captured mutable kept environment retains pulse contexts; typed params cannot preserve it'
        elif id in {'s2_sizing_sweep', 's3_sched_sweep', 's5_workers_sizing', 's5_workers_facts', 's5_workers_dividend'}:
            repair = 'params'
    elif id in hard:
        step = 3; repair = 'params' if id not in mutable else 'other'
        if id in mutable:
            reason = 'Captured mutable environment and/or private context mutation cannot be expressed as typed params without changing the recorded strategy'
    else:
        # Captured plans and modes are visible in their recorded factory calls.
        no_repair = set('reconciliation_stop fill_heavy_500x1260 momentum_40x504 prep_fixture witness_nonfinite witness_state_container witness_backstop witness_backstop_kind witness_caught_backstop witness_caught_rethrow witness_outer_handler s3_sched_full s3_sched_stale s3_sched_query s3_sched_none s4_state_context s5_compiled_durable'.split())
        if id.startswith('s2_cost_') and id in {'s2_cost_fixed', 's2_cost_notional', 's2_cost_spread', 's2_cost_chain'}:
            no_repair.add(id)
        if id in {'s2_risk_nonbinding', 's2_risk_bind'}:
            no_repair.add(id)
        if id not in no_repair:
            step = 2; repair = 'params'
    rows.append(dict(workload=id, **{'class': cls}, step=step, ported='no' if reason else 'yes', reason=reason, strategy_repair=observed.get(id, repair)))
with open(dest / 'pin_port_classes.csv', 'w', newline='', encoding='utf-8') as f:
    writer = csv.DictWriter(f, fieldnames=rows[0].keys()); writer.writeheader(); writer.writerows(rows)
from collections import Counter
print('Class counts:', Counter((r['step'], r['ported']) for r in rows))
print('Recorded workloads:', len(rows))
