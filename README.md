# CODION: Cognitive Operations, Disinformation and Influence Ontology

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.24103508.svg)](https://doi.org/10.5281/zenodo.24103508)

CODION is an OWL 2 ontology for knowledge-graph representation of disinformation campaigns, influence operations and cognitive warfare. It connects content, actors, targets, operations, consequences, countermeasures and evidence in one model, and aligns with DISARM, FIMI, STIX 2.1, MITRE ATT&CK, ABCDE, ENISA, AMAS, RESIST and ETSI TR 104 159.

CODION separates persistent domain entities from contextual relations and from analytical or evidentiary constructs. Relationships that carry role, confidence, time or evidence are modelled as qualified relations (`ActorParticipation`, `ActorRelationship`, `TargetingRelation`, `Assertion` and its specialisations), so that attribution, targeting and effect can be represented as contested or probabilistic claims rather than unconditional facts.

## Files

| File | Content |
|---|---|
| `CODION-v1.1.ttl` | The ontology: OWL 2 DL in RDF Turtle, self-contained (no `owl:imports`). |
| `CODION-v1.1.owl` | The same ontology in RDF/XML, for tools that prefer or require it (for example the OOPS! pitfall scanner). Identical in content to the Turtle file; the test script checks this. |
| `CODION-v1.1-align.ttl` | Alignment module: CODION terms as subclasses or subproperties of PROV-O, schema.org, W3C ORG, MITRE D3FEND and OWL-Time terms. Imports the ontology. |
| `CODION-v1.1-competency-queries.rq` | Six SPARQL competency queries, as described in the accompanying publication. |
| `CODION-v1.1-test-graph.ttl` | A small fictitious population that exercises the six queries and the inferences added in version 1.1, with the expected result for each. |
| `CODION-v1.1-worked-example.ttl` | A worked example: one connected, fictitious campaign represented across all five modules. |
| `CODION-v1.1-worked-example-queries.rq` | Five competency queries (CQ7–CQ11) over the worked example; CQ11 needs a reasoner. |
| `tests/` | Inconsistency tests, the test script (`run_tests.sh`), its latest results, and the ontology merged with the alignment and the test graph, for loading into Protégé in one step. |
| `docs/index.html` | HTML documentation of all classes and properties, generated with pyLODE. |
| `CHANGELOG.md` | Changes between versions. |
| `catalog-v001.xml` | Maps the ontology IRI to the local file, so that Protégé resolves the import of the alignment module offline. |

## Namespaces

| Prefix | Namespace | Content |
|---|---|---|
| `codion:` | `https://ontology.cogops.eu/codion#` | CODION classes and properties |
| `disarm:` | `https://ontology.cogops.eu/codion/disarm#` | DISARM v1.6 alignment |

Ontology IRI: `https://ontology.cogops.eu/codion` · Version IRI: `https://ontology.cogops.eu/codion/1.1.0` · Alignment module: `https://ontology.cogops.eu/codion/align`

## Structure

CODION is organised in five modules. Every top-level class records its module, and whether it is a domain entity or relation or an analytical or evidentiary construct, through the annotation `codion:belongsToModule`. All top-level classes belong to one hierarchy under the root class `codion:CogOpsEntity`; a subclass belongs to the module of its top-level ancestor:

```sparql
SELECT ?class ?module WHERE { ?class rdfs:subClassOf* ?top . ?top codion:belongsToModule ?module }
```

| Module | Content |
|---|---|
| A. Information and Meaning | ContentItem, Claim, Narrative, Topic, Channel |
| B. Actors and Targeting | Actor (eight rigid entity types), Account, OperationalAsset, ActorParticipation, ActorRelationship, TargetingRelation, AudienceSegment |
| C. Operations | Campaign, Incident, Activity, Objective, Motivation, ManipulationTechnique, Infrastructure |
| D. Consequences and Response | Effect (ImmediateEffect, Outcome, Impact, Harm), Vulnerability, Countermeasure, DetectionEvent |
| E. Evidence, Assessment and Context | Assertion and its specialisations, Evidence, Event, Location, AffectiveProfile, SemanticCluster, SimilarityRelation |

| Element (OWL API count, as shown by Protégé) | Count |
|---|---|
| Classes | 191 |
| Object properties | 257 |
| Datatype properties | 473 |
| Annotation properties | 25 |
| Individuals | 130 |
| Axioms / logical axioms | 5,584 / 2,610 |
| DISARM phases, tactics, techniques, sub-techniques, countermeasures | 4, 16, 76, 12, 10 |

The DISARM individuals are a representative subset of DISARM v1.6, which defines 103 techniques, 288 sub-techniques and 140 countermeasures.

## Axioms and inferences

Version 1.1 adds the axioms needed for a reasoner to check data and to derive new facts:

- **Disjointness.** The main categories of the ontology are pairwise disjoint (for example Actor, Account and OperationalAsset; Claim, Narrative and Topic; the four stages ImmediateEffect, Outcome, Impact and Harm), so that a reasoner reports an individual classified in two incompatible categories.
- **Property characteristics.** 13 pairs of inverse properties, 73 functional properties (the roles of qualified relations and their confidence, value and time properties), 23 symmetric, 4 irreflexive and 4 transitive properties.
- **Property chain.** `vulnerabilityContributesToEffect` followed by `immediateEffectLeadsToOutcome` and `outcomeManifestsAsImpact` implies `vulnerabilityContributesToImpact`.
- **Defined classes.** `FactCheckedClaim`, `CoordinatedContent`, `InstitutionalTargeting`, `CampaignWithDocumentedHarm` and `EvidencedAssertion`, whose members are inferred.
- **Unidentified actors.** Being unknown is a state of knowledge, not a kind of actor. The property `identificationStatus` (Identified, Pseudonymous or Unidentified) replaces the class `UnknownActor`; each unidentified actor is represented by its own instance.

## Testing

`tests/run_tests.sh` checks that the ontology is in OWL 2 DL, reports its metrics, runs the HermiT reasoner on the ontology, the alignment module and the test graph, checks 14 expected inferences, checks that 7 inconsistent graphs are detected, runs the six competency queries on the test graph, and checks the worked example and its five queries. It needs Java, [ROBOT](https://robot.obolibrary.org/) and Python with rdflib:

```bash
ROBOT=/path/to/robot.jar tests/run_tests.sh
```

The results of the latest run are in `tests/test-results.txt` (35 passed, 0 failed).

To see the inferences in Protégé, open `tests/CODION-v1.1-with-test-graph.owl`, start the HermiT reasoner (Reasoner menu), and select an individual such as `claim1`, `tr1` or `vuln1` in the Individuals tab; inferred types and property values are shown highlighted.

## Using CODION

Open `CODION-v1.1.ttl` in an ontology editor such as Protégé, or load it with any RDF library. The example below uses Python and rdflib to load the ontology and the test graph, and runs the six competency queries:

```python
import re
import rdflib

g = rdflib.Graph()
g.parse("CODION-v1.1.ttl", format="turtle")
g.parse("CODION-v1.1-test-graph.ttl", format="turtle")

queries = re.split(r"^#### ", open("CODION-v1.1-competency-queries.rq").read(), flags=re.M)[1:]
for q in queries:
    title, body = q.split("\n", 1)
    print(title, "->", len(list(g.query(body))), "row(s)")
```

Expected result: 1, 2, 1, 1, 1 and 6 rows. Without an OWL reasoner, the symmetric property `codion:coordinatedWith` matches only in the asserted direction; with a reasoner, the first query returns each pair in both directions.

To use the alignment module, open `CODION-v1.1-align.ttl`; it imports `CODION-v1.1.ttl`. Protégé finds the imported file locally through `catalog-v001.xml`, which maps the ontology IRI to the file in the same folder. Other tools can load both files directly.

## Citation

The accompanying article, "CODION: An OWL Ontology for Knowledge-Graph Representation of Disinformation Campaigns and Cognitive Warfare" by T. Tagarev and G. Sharkov, is under review. Until it is published, please cite this release:

Tagarev, T.; Sharkov, G. *CODION: Cognitive Operations, Disinformation and Influence Ontology*, version 1.1.0. Zenodo, 2026. https://doi.org/10.5281/zenodo.24872415

To cite all versions, use https://doi.org/10.5281/zenodo.24103508, which always resolves to the latest release.

See also `CITATION.cff`.

## Method

The method used to develop CODION, with templates for each step, the scripts that produce the comparison figures and the CODION tables as a worked example, is published separately: https://github.com/ESIcenter/ontology-derivation-method (https://doi.org/10.5281/zenodo.24919608).

## Earlier name

CODION was first released under the name CODO (https://doi.org/10.5281/zenodo.24086889). Before publication it was renamed, to avoid confusion with an unrelated COVID-19 ontology of the same name.

## Licence

CODION is licensed under [Creative Commons Attribution 4.0 International (CC BY 4.0)](https://creativecommons.org/licenses/by/4.0/). You may share and adapt it for any purpose, provided you give appropriate credit.

## Authors

Todor Tagarev and George Sharkov.
