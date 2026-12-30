"""Usage: python -B pin_owed_map.py <checkout> <fresh-output.csv>
Reviewed assertion map. Validate every credited witness against the saved
column comparisons; absence of an exact named witness stays uncovered.
"""
import csv
import pathlib
import sys

root, output = map(pathlib.Path, sys.argv[1:])
support = root / 'dev/audit/ws3_ws9/parity'
classes = list(csv.DictReader((support / 'pin_port_classes.csv').open(encoding='utf-8-sig')))
comparisons = list(csv.DictReader((support / 'pin_port_all_40343f75.csv').open(encoding='utf-8-sig')))
specs = {}

def put(name, public, uncovered, witness='none', table='none', columns=''):
    assert name not in specs
    specs[name] = dict(public_behavior=public, ported_workload=witness, compared_table=table,
                       compared_columns=columns, uncovered=uncovered)

put('s2_sizing_prefix', 'Rebalance targets emit sizing decisions before execution.',
    'Nine-pulse unfinished prefix, RUNNING status and absent completion; exact prefix recipe and sizing/state sequence.',
    's2_sizing_batch', 'run/run_diagnostics', 'stage;reason_code')
put('s3_prefix_declared', 'Declared sessions age missing marks and freeze held instruments.',
    'Eleven-pulse unfinished prefix and absent completion; forced truncation.',
    's3_freeze_held', 'run/run_diagnostics', 'stage;reason_code;mark_source;mark_age')
put('s3_sched_prefix', 'Skipped strategy pulses still process held-position valuation.',
    'Forced unfinished prefix and its freeze policy; the witness instead reaches a valuation stop.',
    's3_skip_stop', 'run/run_diagnostics', 'stage;reason_code')
put('s3_tail_gap', 'Final scoring decision encounters a missing next execution bar on the prepared tail.',
    'Private window entry and exact scoring/tail boundary; interior missing-bar ports do not cover this boundary.')
put('s4_basis_unknown', 'Unknown opening basis masks entry_price and makes the strategy buy one B.',
    'Unknown-basis override and its one-unit consequence; s4_basis_known exercises the opposite branch.')
put('s4_carried', 'Carried frozen FIFO lots retain entry age, partial-sale basis and a seven-unit dividend entitlement.',
    'Carried opening injection, no duplicate freeze transition, two-lot FIFO partial sale, entry-age anchors and pending entitlement; no compared walk-forward port.')
put('s4_carried_lots', 'Carried frozen FIFO lots retain entry age and realize the partial sale across two historical lots.',
    'Carried opening injection, no duplicate freeze transition, two-lot FIFO partial sale and entry-age anchors; no compared walk-forward port.')
for name, witness, public in [
    ('s4_capacity_prefix', 's4_capacity_block', 'Corporate cash append exceeds retaining capacity before the first strategy call.'),
    ('s4_capacity_after_fill', 's4_capacity_after_fill_run', 'Corporate cash append exceeds retaining capacity after an earlier fill.'),
    ('s4_capacity_fill', 's4_capacity_fill_run', 'Corporate cash fills the available room and the following fill commit refuses.')]:
    put(name, public, 'In-flight prefix counts/digests, exact refusal boundary observation and retained memory evidence.',
        witness, 'sweep/sweep', 'status;error_class')
for name, public, witness, table, columns in [
    ('s4_prefix_opening_run', 'Opening positions enter the ledger before later fills.', 's4_opening', 'run/ledger_events', 'source;event_type;qty'),
    ('s4_prefix_opening_sweep', 'Known opening basis determines the strategy purchase and sweep equity.', 's4_basis_known', 'sweep/sweep_returns', 'equity'),
    ('s4_prefix_dividend_run', 'Dividend cash on an opening holding is retained in final run economics.', 's4_dividend', 'run/ledger_events', 'source;cash_delta;entitled_quantity'),
    ('s4_prefix_dividend_sweep', 'Dividend cash on an opening holding is retained in final economics.', 's4_dividend', 'run/ledger_events', 'source;cash_delta;entitled_quantity'),
    ('s4_prefix_dividend_bought', 'A bought position earns the dividend and is later sold.', 's4_dividend_bought', 'run/ledger_events', 'source;cash_delta;entitled_quantity'),
    ('s4_prefix_dispose_sweep', 'A held cash-acquisition parent is disposed between ordinary fills.', 's4_acq_fills', 'run/ledger_events', 'event_type;source;cash_delta'),
    ('s4_prefix_terminal_sweep', 'A held instrument is disposed when its lifetime ends.', 's4_terminal', 'run/ledger_events', 'event_type;source;qty')]:
    put(name, public, 'In-flight visibility before the same pulse strategy/reconciliation; retaining versus draining counts/digests and the exact prefix fixture.',
        witness, table, columns)
put('s4_prefix_dividend_stop', 'Dividend cash is accepted before a non-finite target fails on that same pulse.',
    'Combined cash-before-failure path and its in-flight prefix; separate dividend and non-finite ports do not cover the combination.')
put('s4_prefix_dispose_stop', 'A scheduled disposition is accepted before a non-finite target fails on that same pulse.',
    'Combined disposition-before-failure path and its in-flight prefix; no compared port exercises the combination.')
for phase, boundary in [('p1', 'lifetime-disposition append'), ('p5', 'ordinary fill commit after the lifetime disposition')]:
    for ending in ['', '_ok', '_run', '_ok_run']:
        at_limit = '_ok' in ending
        put('s4_life_capacity_' + phase + ending,
            ('At the lowered capacity limit, execution reaches the next strategy sentinel after the ' if at_limit else
             'Above lowered capacity, execution refuses at the ') + boundary + '.',
            'Lowered-capacity boundary with NULL corporate-action plan; exact sentinel/refusal, prefix and route assertions. Natural-capacity ports do not exercise this boundary.')
for kind in ['plan_p1', 'plan_p5', 'life_p1', 'life_p5']:
    for equal in ['', '_eq']:
        for form in ['', '_run']:
            name = 's4_wrap_' + kind + equal + form
            public = ('At capacity, the next strategy sentinel is reached after ' if equal else 'Over capacity, execution refuses during ')
            public += {'plan_p1':'corporate cash append', 'plan_p5':'fill commit following corporate cash',
                       'life_p1':'lifetime disposition append', 'life_p5':'fill commit following lifetime disposition'}[kind] + '.'
            if kind == 'plan_p5' and not equal:
                put(name, public, 'Transparent append wrapper discovery, handler/plan route, exact prefix/reconciliation observations.',
                    's4_capacity_fill_run', 'sweep/sweep', 'status;error_class')
            else:
                put(name, public, 'Transparent append wrapper discovery, handler/plan route and exact capacity/sentinel/prefix boundary; no compared port exercises this same boundary.')
put('s4_wrap_drain_run', 'Two day-one dividend cashflows follow the stored opening row as events 2 and 3.',
    'Transparent draining append wrapper, seeded boundary and exact two-cashflow event order; other dividend ports do not exercise this same day-one shape.')
put('s5_compiled_capacity_at', 'Selected native sweep completes at nine fill events and exposes its committed prefix.',
    'Selected native dispatch and lowered nine-event capacity with exact prefix; no compared port runs this boundary.')
put('s5_compiled_capacity_over', 'Selected native sweep refuses the ninth fill with capacity eight, as row and escaping condition.',
    'Selected native dispatch, eight-event capacity, row/escape pair and exact refusal prefix; no compared port runs this boundary.')
put('s5_compiled_costs', 'Spread, fixed and notional fees affect booked fills and cash through the authored cost chain.',
    'Native selector/dispatch count, native multi-lot recipe and its complete selected-sweep result.',
    's2_cost_chain', 'run/ledger_events', 'event_type;source;price;fee;cash_delta')
put('s5_compiled_lots', 'Selected native sweep handles repeated multi-lot partial closes.',
    'Native selector/dispatch count and this repeated partial-close recipe; other FIFO fixtures are not a cover for the selected-native path.')
put('s5_compiled_missing_native', 'Selecting an unavailable native routine yields a failed row and an escaping condition.',
    'Private removal of the native routine and its row/escape refusal; no compared public port makes that routine unavailable.')
put('s5_compiled_overflow', 'Selected native sweep refuses total lot basis overflow and retains row/escape conditions.',
    'Native dispatch and total-basis overflow on this opening/buy shape; ovf_sell_10 exercises realized-P&L overflow instead.')
put('s5_recover_completion', 'A failure after durable completion recovers to INCOMPLETE on repeat without strategy execution.',
    'No exported finalization-fault callback; first failed attempt, durable-completion recovery and no-refold count remain uncompared.')
put('s5_reopen_incomplete', 'An achieved INCOMPLETE run reopens on repeat without strategy execution.',
    'Same-ID INCOMPLETE repeat and no-refold count; one-shot incomplete ports are not a repeat-path cover.')
put('s5_restart_running', 'A RUNNING unfinished attempt is freshly replaced by the identical unfinished request.',
    'Forced max_pulses, RUNNING-to-RUNNING replacement and two fold entries; failed-to-DONE restart ports exercise a different path.')
for name in ['s5_walk_forward_costs', 's5_walk_forward_workers', 'walk_forward', 'witness_walk_forward']:
    put(name, 'Walk-forward scores training candidates, selects by Sharpe and commits the selected test windows.',
        'Exact authored fold list, scores, selection, test results and orchestration; no compared walk-forward port. ' +
        ('Two-worker training dispatch also uncovered.' if name.endswith('_workers') else ''))
put('witness_capacity', 'A fill-capacity refusal occurs on the original pulse after the committed prefix.',
    'Lowered two-fill capacity and exact refusal pulse/prefix; untruncated sell_buy_same_pulse does not exercise that refusal.')
put('witness_max_pulses', 'The public run records an unfinished nonterminal prefix.',
    'Forced seven-pulse truncation, RUNNING status, no completion and exact strategy/RNG/context prefix; no compared equivalent.')
put('witness_prefix_reads', 'Sales, buys and partial reductions enter the final committed ledger.',
    'Committed-prefix counts before each strategy call and reconciliation; final ledger equality cannot establish publication timing.',
    'sell_buy_same_pulse', 'run/ledger_events', 'event_type;source;side;instrument_id;ts_utc;qty')
put('witness_prefix_reads_sweep', 'Sweep candidates expose committed events before each strategy call and reconciliation.',
    'Per-candidate retained context/state recipe is itself unported; exact in-flight event counts and digests have no compared public witness.')
put('witness_state_refusal', 'A wrong-type portfolio-state patch fails after that pulse commits its fills.',
    'Combined wrong-type patch and fill-before-refusal boundary; witness_state_container tests a different malformed container.')
put('witness_zero_pulses', 'An empty pulse execution returns empty evidence on aligned and reordered incoming state axes.',
    'Private zero-pulse execution injection, state-axis alignment, completion absence and full fold-return hashes; no compared empty-execution port.')

expected = {r['workload'] for r in classes if int(r['step']) >= 7}
assert len(expected) == 63 and set(specs) == expected, (expected - set(specs), set(specs) - expected)
rows = []
for c in classes:
    name = c['workload']
    if name not in specs:
        continue
    source = ('dev/bench/v0_2_3_output_freeze/fixtures.R' if name == 'walk_forward' else
              'dev/lean_core/parity/loop_workloads_' + {'s2':'slice2', 's3':'slice3', 's4':'slice4', 's5':'slice5'}[name[:2]] + '.R'
              if name[:2] in ('s2', 's3', 's4', 's5') else 'dev/lean_core/parity/loop_workloads.R')
    r = dict(workload=name, recipe_source=source, **specs[name])
    r['coverage'] = 'uncovered' if r['ported_workload'] == 'none' else 'partly covered'
    r['comparison_evidence'] = 'none'
    if r['ported_workload'] != 'none':
        path, table = r['compared_table'].split('/', 1)
        evidence = []
        for column in r['compared_columns'].split(';'):
            matches = [z for z in comparisons if z['case'] == r['ported_workload'] + '/' + path
                       and z['table'] == table and z['column'] == column]
            assert len(matches) == 1, (name, column, matches)
            evidence.append(column + ': ' + matches[0]['status'])
        r['comparison_evidence'] = 'pin_port_all_40343f75.csv: ' + '; '.join(evidence)
        if name == 's5_compiled_costs':
            r['comparison_evidence'] += '; pin_exact_replay.csv: s2_cost_chain numeric rule replay (1077 rows)'
    rows.append(r)
assert not output.exists()
with output.open('w', encoding='utf-8', newline='') as f:
    writer = csv.DictWriter(f, fieldnames=list(rows[0]))
    writer.writeheader(); writer.writerows(rows)
from collections import Counter
print(dict(Counter(r['coverage'] for r in rows)))
