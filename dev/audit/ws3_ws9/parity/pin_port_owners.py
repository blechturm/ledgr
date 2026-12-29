"""Usage: python -B dev/audit/ws3_ws9/parity/pin_port_owners.py <root> <fresh-evidence-out> <capture-dir> [...]

Inventories each changed structural field and the diagnostic field/texts.
Runs git log -S on each field/text, retaining the search output in scratch.
No git configuration is changed. Ownership requires a named-field code
citation joined to the ticket scope; a version resemblance is insufficient.
"""
import sys
sys.dont_write_bytecode=True
import csv
import json
import pathlib
import subprocess
from collections import defaultdict
from pin_port_bounds import decode,load_captures,rows

def main():
    root=pathlib.Path(sys.argv[1]).resolve();out=pathlib.Path(sys.argv[2]);out.mkdir(parents=True,exist_ok=False)
    here=root/'dev/audit/ws3_ws9/parity';caps=load_captures(sys.argv[3:])
    gitdir=(root/'.git').read_text(encoding='utf-8').strip().removeprefix('gitdir: ')
    git=['git','--git-dir='+gitdir,'--work-tree='+str(root)]
    def run(*args):
        r=subprocess.run(git+list(args),cwd=root,text=True,encoding='utf-8',errors='replace',capture_output=True,check=True)
        return r.stdout
    changed=defaultdict(lambda:dict(surfaces=set(),changes=set(),pairs=0,examples=[]))
    def inventory(surface,a,b):
        if not isinstance(a,dict) or not isinstance(b,dict):return
        for field in sorted(set(a)|set(b)):
            if a.get(field)==b.get(field) and (field in a)==(field in b):continue
            item=changed[field];item['surfaces'].add(surface);item['pairs']+=1
            item['changes'].add('added' if field not in a else 'removed' if field not in b else 'value changed')
            if len(item['examples'])<1:item['examples'].append([a.get(field),b.get(field)])
    for w,d in caps.items():
        for p,a in (d.get('oracle') or {}).items():
            b=(d.get('now') or {}).get(p,{})
            if not isinstance(a,dict) or not isinstance(b,dict) or 'sweep' not in a:continue
            by={str(r.get('candidate_row')):r for r in rows(b.get('sweep'))}
            for r in rows(a.get('sweep')):
                s=by.get(str(r.get('candidate_row')))
                if s:inventory('sweep.provenance',decode(r.get('provenance')),decode(s.get('provenance')))
            aa={r['attribute']:decode(r['value']) for r in rows(a.get('sweep_attrs'))}
            bb={r['attribute']:decode(r['value']) for r in rows(b.get('sweep_attrs'))}
            inventory('sweep_attrs',aa,bb)
            inventory('candidate_features',aa.get('candidate_features'),bb.get('candidate_features'))
    # Preparation 5 already fully reconciles these payloads/texts. Include
    # one owner row per changed field/text, without repeating the 111-row proof.
    for f,change in [('feature_identity_json','removed'),('detail_json','removed'),('feature_identity','added'),('detail','added'),('reasons','numeric bar/feature-history payload values changed'),('nonfinite message','text replaced; class and guard order unchanged')]:
        changed[f]['surfaces'].add('diagnostics' if f!='nonfinite message' else 'run_conditions/sweep.error_msg/condition.message')
        changed[f]['changes'].add(change)
    known={
      'alias_identity_map':('11352356be3daf877032b2ed326eb255e0d66de3','Cut 55 / LDG-3409','R/precompute-features.R; R/sweep.R','inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:27780; contracts.md#contract-native-sweep-inputs; NEWS.md:73'),
      'alias_map_json':('11352356be3daf877032b2ed326eb255e0d66de3','Cut 55 / LDG-3409','R/precompute-features.R; R/sweep.R','inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:27780; contracts.md#contract-native-sweep-inputs; NEWS.md:73'),
      'alias_map':('11352356be3daf877032b2ed326eb255e0d66de3','Cut 55 / LDG-3409','R/sweep.R','inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:27780; contracts.md#contract-native-sweep-inputs; NEWS.md:73'),
      'definition_links':('b41c7aeea52e7d137b8394457a945e171d090cde','Cut 54 / LDG-3398','R/precompute-features.R','inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:27186; contracts.md#contract-native-parameter-storage'),
      'sweep_definitions':('b41c7aeea52e7d137b8394457a945e171d090cde','Cut 54 / LDG-3398','R/sweep.R','inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:27186; contracts.md#contract-native-parameter-storage'),
      'strategy_source':('36d210b8788d0bac894b7df150a9f7342d174f5b','Cut 52 / LDG-3377','R/sweep.R','inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:25692; contracts.md#contract-native-sweep-inputs'),
      'strategy_identity':('36d210b8788d0bac894b7df150a9f7342d174f5b','Cut 52 / LDG-3377; Cut 55 typed component identity','R/sweep.R','inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:25692; contracts.md#contract-strategy-reproducibility'),
      'candidate_row':('b41c7aeea52e7d137b8394457a945e171d090cde','Cut 54 / LDG-3398 (mapping); LDG-3395 (coordinate)','R/precompute-features.R','inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:26951; :27119; contracts.md#contract-native-parameter-identity'),
      'feature_params_hash':('b41c7aeea52e7d137b8394457a945e171d090cde','Cut 54 / LDG-3398','R/precompute-features.R; R/sweep.R','inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:27119; contracts.md#contract-native-parameter-identity'),
      'params_hash':('b41c7aeea52e7d137b8394457a945e171d090cde','Cut 54 / LDG-3398','R/precompute-features.R; R/sweep.R','inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:27119; contracts.md#contract-native-parameter-identity'),
      'provenance_version':('11352356be3daf877032b2ed326eb255e0d66de3','Cut 52 / LDG-3377 (2->3); Cut 54 / LDG-3398 (3->4); Cut 55 / LDG-3409 (4->5)','R/experiment-store-schema.R; R/sweep.R','inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:11241; :11741; :11863; contracts.md#contract-promotion-candidate-evidence (ledgr_provenance_v5)'),
    }
    for f in ['candidate_seed_contract','pulse_seed_contract','seed_contract']:
        known[f]=('b41c7aeea52e7d137b8394457a945e171d090cde','Cut 54 / LDG-3398','R/sweep.R','inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:27176; contracts.md#contract-strategy-reproducibility; NEWS.md:216')
    for f in ['cost_plan','risk_plan','cost_plan_json','risk_plan_json','strategy_record','reproducibility_level']:
        known[f]=('11352356be3daf877032b2ed326eb255e0d66de3','Cut 55 / LDG-3409','R/sweep.R','inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:27780; contracts.md#contract-native-sweep-inputs; NEWS.md:73')
    for f in ['feature_identity_json','detail_json','feature_identity','detail']:
        known[f]=('2d08ee697e36062a26d4eea1aaa93e05c171f923','Cut 55 / LDG-3406','R/diagnostic-decoder.R; R/diagnostic-records.R','inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:27622; contracts.md#contract-result-read-surfaces; NEWS.md:90')
    known['nonfinite message']=('e9b46a706d289c61f5067b06dd21232bb70d761f','Cut 57 / LDG-3423','R/fold-engine.R; R/fold-loop.R','inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:28589; ws112_close_review.md F1; tests/testthat/fixtures/fold-carrier/PROVENANCE.md (Cut 57, LDG-3423)')
    search={};result=[]
    for field,item in sorted(changed.items()):
        needles=[field]
        if field=='nonfinite message':needles=['canonical_json() does not allow non-finite numeric values in config (Inf/-Inf/NaN).','Fold accounting requires finite numeric values (no Inf, -Inf or NaN).']
        logs=[run('log','40343f75','--format=%H %s','-S',needle,'--','R') for needle in needles]
        search[field]=dict(needles=needles,logs=logs)
        if field in known:
            commit,ticket,source,citation=known[field]
            patch=run('show','--format=fuller',commit,'--',*source.split('; '))
            assert any(n in patch for n in needles),field
            search[field]['named_field_patch']=patch
            status='owner cited'
            caveat='Owns the field/representation change; does not by itself regenerate changed hash or nested-value leaves.'
        elif field=='reasons':
            commit='';ticket='Cut 44 / exact fold prices';source='';citation='pin_port_reconciliation.md H and K53: 390 reason rows; every bar/feature-history element checked; contracts.md#contract-execution-accounting-events'
            status='preparation 5 complete';caveat='390 checked rows; numeric payloads, not a new reason-code text. No repeated run.'
        else:
            commit=logs[0].split()[0] if logs[0].strip() else ''
            ticket='';source='';citation='git log -S '+field+' -- R; tickets.yml, NEWS.md and contracts.md searched by exact field'
            status='undisposed';caveat='Search identifies field history, but no named-field owner for this changed value/compound payload was established. No owner inferred from a version.'
        result.append(dict(field=field,surfaces='; '.join(sorted(item['surfaces'])),what_changed='; '.join(sorted(item['changes'])),pairs=item['pairs'],commit=commit,ticket_or_cut=ticket,citation=(commit+':'+source+'; ' if source else '')+citation,status=status,limitation=caveat))
    # Retain exact searches without user-home or checkout locator text.
    (out/'owner_searches.json').write_text(json.dumps(search,indent=2,ensure_ascii=True),encoding='utf-8')
    with (here/'pin_port_attention_owners.csv').open('w',encoding='utf-8',newline='') as f:
        wr=csv.DictWriter(f,fieldnames=list(result[0]));wr.writeheader();wr.writerows(result)
    print(json.dumps(dict(fields=len(result),owner_cited=sum(r['status']=='owner cited' for r in result),prep5_complete=sum(r['status']=='preparation 5 complete' for r in result),undisposed=sum(r['status']=='undisposed' for r in result))))

if __name__=='__main__':main()
