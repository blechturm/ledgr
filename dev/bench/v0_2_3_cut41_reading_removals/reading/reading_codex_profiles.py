import csv, re
from collections import Counter
from pathlib import Path
stems = [Path('E:/ledgr-data/sharadar/experiments/WS14-cut40-removals/fine/long-cand40-5811b926')]
stems += [Path('E:/ledgr-data/sharadar/experiments/WS14-reading-pass') / s for s in
          ['run-short-unscheduled', 'sweep-short-scheduled', 'sweep-long-scheduled', 'run-long-unscheduled']]
functions = ['loop_publish', 'loop_layout', 'loop_expand', 'loop_explicit_block', 'loop_keep', 'tick',
 'ledgr_facts_moves', 'ledgr_lot_input', 'ledgr_lot_general', 'ledgr_lot_simple', 'ledgr_cash_scan',
 'ledgr_position_fact_field', 'ledgr_marks_pulse', 'advance', 'ledgr_apply_risk_plan',
 'ledgr_target_size', 'ledgr_target_named_amount', 'ledgr_strategy_type_origin',
 'ledgr_select_ranked', 'ledgr_signal_values', 'post_cash', 'post_disposition',
 'ledgr_accounting_rows', 'ledgr_accounting_empty_columns', 'ledgr_columnar_diagnostic_writer',
 'append_implicit', 'writer$append_implicit', 'vs$advance', 'ledgr_facts_post',
 'ledgr_facts_dispose', 'ledgr_fill_event_payload', 'ledgr_fill_leg_block',
 'ledgr_diagnostic_implicit_columns', 'ledgr_availability_diagnostic_columns',
 'build', 'build_implicit', 'reset', 'reset_implicit']
out = []
for stem in stems:
    if not stem.with_suffix('.csv').exists():
        continue
    meta = next(csv.reader(stem.with_suffix('.csv').open()))
    stacks = [re.findall(r'"([^"]*)"', l) for l in stem.with_suffix('.rprof').open(encoding='utf-8')][1:]
    stacks = [s for s in stacks if s]
    incl = Counter(f for s in stacks for f in set(s))
    print(stem.name, ','.join(meta), 'parsed_samples', len(stacks))
    for f in functions:
        # Restrict generic closure names to the fold call tree.
        count = sum(f in s and 'ledgr_fold_envelope' in s for s in stacks)
        row = dict(profile=stem.name, function=f, fold_inclusive_samples=count,
                   sampled_ms_per_run=round(count * 5 / int(meta[6]), 3))
        out.append(row)
        if count:
            print(f, count, row['sampled_ms_per_run'])
with open('C:/Users/maxth/ledgr-wt/quiet-shared/reviews/reading_codex_profile_counts.csv', 'w', newline='') as f:
    w = csv.DictWriter(f, fieldnames=out[0].keys()); w.writeheader(); w.writerows(out)
