#!/usr/bin/env bash
# CODION v1.1 test suite: OWL 2 DL profile, metrics, HermiT consistency and expected inferences,
# inconsistency tests, competency queries. Requires Java, ROBOT (robot.jar) and Python with rdflib.
# Usage, from the repository root: ROBOT=/path/to/robot.jar tests/run_tests.sh
set -u
cd "$(dirname "$0")/.."
ROBOT=${ROBOT:-robot.jar}
R="java -jar $ROBOT"
T=$(mktemp -d)
pass=0; fail=0
ok() { echo "PASS  $1"; pass=$((pass+1)); }
ko() { echo "FAIL  $1"; fail=$((fail+1)); }

echo "== OWL 2 DL profile"
$R validate-profile --input CODION-v1.1.ttl --profile DL --output $T/dl.txt >/dev/null 2>&1 \
  && grep -q "in profile" $T/dl.txt && ok "CODION-v1.1.ttl is in OWL 2 DL" || ko "OWL 2 DL profile"

echo "== Release check (not counted among the ontology tests): Turtle and RDF/XML files identical in content"
python3 - <<'PYEOF'
import rdflib
from rdflib.compare import isomorphic
g = rdflib.Graph(); g.parse('CODION-v1.1.ttl')
h = rdflib.Graph(); h.parse('CODION-v1.1.owl', format='xml')
ok = isomorphic(g, h)
print(('OK    ' if ok else 'ERROR ') + f'CODION-v1.1.owl has the same {len(g)} statements as CODION-v1.1.ttl')
open('/tmp/syn.bad', 'w').write('0' if ok else '1')
PYEOF
synbad=$(cat /tmp/syn.bad)

echo "== Metrics (OWL API, as reported by Protégé)"
$R measure --input CODION-v1.1.ttl --metrics extended --output $T/m.tsv >/dev/null 2>&1
grep -E "^(axiom_count|logical_axiom_count|class_count|obj_property_count|dataproperty_count|annotation_property_count|individual_count|expressivity)	" $T/m.tsv | cut -f1,2

echo "== Consistency and expected inferences (HermiT; ontology + alignment + test graph)"
grep -v "owl:imports" CODION-v1.1-align.ttl > $T/align.ttl
$R merge --input CODION-v1.1.ttl --input $T/align.ttl --input CODION-v1.1-test-graph.ttl --output $T/merged.owl >/dev/null 2>&1
if $R reason --input $T/merged.owl --reasoner hermit --axiom-generators "ClassAssertion PropertyAssertion" \
     --include-indirect true --output $T/inferred.owl >/dev/null 2>&1; then ok "consistent"; else ko "consistent"; fi
python3 - "$T/inferred.owl" <<'EOF'
import sys, rdflib
from rdflib import URIRef as U
from rdflib.namespace import RDF
g = rdflib.Graph(); g.parse(sys.argv[1], format='xml')
C = 'https://ontology.cogops.eu/codion#'; E = 'https://example.org/codion-test#'
T = lambda s, p, o: (U(E + s), RDF.type if p == 'a' else U(C + p) if ':' not in p else U(p), U(C + o) if ':' not in o else U(o))
checks = [
    ('post1 is CoordinatedContent (defined class)', T('post1', 'a', 'CoordinatedContent'), True),
    ('post2 coordinatedWith post1 (symmetric)', (U(E + 'post2'), U(C + 'coordinatedWith'), U(E + 'post1')), True),
    ('tr1 is InstitutionalTargeting (defined class)', T('tr1', 'a', 'InstitutionalTargeting'), True),
    ('tr2 is not InstitutionalTargeting', T('tr2', 'a', 'InstitutionalTargeting'), False),
    ('claim1 is FactCheckedClaim (defined class)', T('claim1', 'a', 'FactCheckedClaim'), True),
    ('attr1 is EvidencedAssertion (defined class)', T('attr1', 'a', 'EvidencedAssertion'), True),
    ('campaign1 is CampaignWithDocumentedHarm (defined class)', T('campaign1', 'a', 'CampaignWithDocumentedHarm'), True),
    ('vuln1 vulnerabilityContributesToImpact impact1 (property chain)',
     (U(E + 'vuln1'), U(C + 'vulnerabilityContributesToImpact'), U(E + 'impact1')), True),
    ('narrative1 narrativeIncludesClaim claim1 (inverse)', (U(E + 'narrative1'), U(C + 'narrativeIncludesClaim'), U(E + 'claim1')), True),
    ('ev1 evidenceSupports attr1 (inverse)', (U(E + 'ev1'), U(C + 'evidenceSupports'), U(E + 'attr1')), True),
    ('actorA actorHasParticipation part1 (inverse)', (U(E + 'actorA'), U(C + 'actorHasParticipation'), U(E + 'part1')), True),
    ('actorA is prov:Agent (alignment)', (U(E + 'actorA'), RDF.type, U('http://www.w3.org/ns/prov#Agent')), True),
    ('fc1 is schema:ClaimReview (alignment)', (U(E + 'fc1'), RDF.type, U('https://schema.org/ClaimReview')), True),
    ('electoralCommission is org:Organization (alignment)',
     (U(E + 'electoralCommission'), RDF.type, U('http://www.w3.org/ns/org#Organization')), True),
]
bad = 0
for name, t, expected in checks:
    r = (t in g) == expected
    bad += not r
    print(('PASS  ' if r else 'FAIL  ') + name)
open(sys.argv[1] + '.bad', 'w').write(str(bad))
EOF
bad=$(cat $T/inferred.owl.bad); fail=$((fail+bad)); pass=$((pass+14-bad))

echo "== Inconsistency tests (each must be detected)"
python3 - "$T" <<'EOF'
import re, sys
s = open('tests/CODION-v1.1-inconsistency-tests.ttl').read()
for blk in re.split(r'^#### T ', s, flags=re.M)[1:]:
    name, body = blk.split('\n', 1)
    open(f'{sys.argv[1]}/neg_{name.strip()}.ttl', 'w').write(body)
EOF
for f in $T/neg_*.ttl; do
  name=$(basename $f .ttl | sed 's/^neg_//')
  $R merge --input CODION-v1.1.ttl --input $f --output $T/n.owl >/dev/null 2>&1
  if $R reason --input $T/n.owl --reasoner hermit --output $T/nr.owl >/dev/null 2>&1; then ko "detected: $name"; else ok "detected: $name"; fi
done

echo "== Competency queries (no reasoner; expected 1, 2, 1, 1, 1, 6 rows)"
python3 - <<'EOF'
import re, rdflib
g = rdflib.Graph(); g.parse('CODION-v1.1.ttl'); g.parse('CODION-v1.1-test-graph.ttl')
exp = [1, 2, 1, 1, 1, 6]
qs = re.split(r'^#### ', open('CODION-v1.1-competency-queries.rq').read(), flags=re.M)[1:]
bad = 0
for (q, e) in zip(qs, exp):
    t, b = q.split('\n', 1); k = len(list(g.query(b)))
    print(('PASS  ' if k == e else 'FAIL  ') + f'{t.strip()}: {k} row(s)'); bad += k != e
open('/tmp/cq.bad', 'w').write(str(bad))
EOF
bad=$(cat /tmp/cq.bad); fail=$((fail+bad)); pass=$((pass+6-bad))
echo "== Worked example (CQ7-CQ11; expected 2, 3, 6, 3 rows, and CQ11: 0 rows asserted, 1 row inferred)"
$R merge --input CODION-v1.1.ttl --input CODION-v1.1-worked-example.ttl --output $T/we.owl >/dev/null 2>&1
if $R reason --input $T/we.owl --reasoner hermit --axiom-generators "ClassAssertion PropertyAssertion" \
     --include-indirect true --output $T/we-inf.owl >/dev/null 2>&1; then ok "worked example consistent"; else ko "worked example consistent"; fi
python3 - "$T/we-inf.owl" <<'PYEOF'
import re, sys, rdflib
qs = re.split(r'^#### ', open('CODION-v1.1-worked-example-queries.rq').read(), flags=re.M)[1:]
g = rdflib.Graph(); g.parse('CODION-v1.1.ttl'); g.parse('CODION-v1.1-worked-example.ttl')
gi = rdflib.Graph(); gi.parse(sys.argv[1], format='xml')
exp = [(2, 2), (3, 3), (6, 6), (3, 3), (0, 1)]
bad = 0
for q, (ea, ei) in zip(qs, exp):
    t, b = q.split('\n', 1); a = len(list(g.query(b))); i = len(list(gi.query(b)))
    r = (a, i) == (ea, ei); bad += not r
    print(('PASS  ' if r else 'FAIL  ') + f'{t.split()[0]}: {a} row(s) asserted, {i} inferred')
open('/tmp/we.bad', 'w').write(str(bad))
PYEOF
bad=$(cat /tmp/we.bad); fail=$((fail+bad)); pass=$((pass+5-bad))

echo "== $pass passed, $fail failed"
rm -rf $T
[ $fail -eq 0 ] && [ "$synbad" -eq 0 ]
