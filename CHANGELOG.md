# Changelog

## 1.1.0 (2026-12-04)

Version 1.1 answers the reviews of the accompanying article. It adds axioms, documentation and an alignment module. Apart from the removal of `UnknownActor`, no identifier of version 1.0 has changed, and data valid under version 1.0 remains valid unless it combines categories that are now declared disjoint.

### Added

- **Disjointness.** Seven `owl:AllDisjointClasses` axioms (the 28 main categories of the ontology; the five actor types; the four effect stages; the four kinds of vulnerability; the six kinds of location; the four kinds of assertion; the four affective annotations) and 39 `owl:disjointWith` axioms for classes that may overlap with some categories but not others (Channel, Infrastructure, AudienceSegment, Evidence, CoordinatedNetwork).
- **Inverse properties.** Five new properties (`actorHasParticipation`, `topicHasAssessment`, `authorOf`, `narrativeIncludesClaim`, `evidenceSupports`) and two existing pairs declared inverse; 13 inverse pairs in all.
- **Property characteristics.** 73 functional properties, 4 irreflexive properties (`claimContradictsClaim`, `narrativeContradicts`, `objectiveConflictsWith`, `motivationConflictsWith`) and 4 transitive properties (`subtopicOf`, `locationPartOf`, `partOfPlatformEcosystem`, `disarm:tacticallyPrecedes`).
- **Property chain.** `vulnerabilityContributesToEffect` ∘ `immediateEffectLeadsToOutcome` ∘ `outcomeManifestsAsImpact` ⊑ `vulnerabilityContributesToImpact`.
- **Defined classes.** `FactCheckedClaim`, `CoordinatedContent`, `InstitutionalTargeting`, `CampaignWithDocumentedHarm`, `EvidencedAssertion`.
- **identificationStatus.** A functional datatype property of Actor with the values Identified, Pseudonymous and Unidentified.
- **Alignment module** `CODION-v1.1-align.ttl` with PROV-O, schema.org, the W3C Organization Ontology, MITRE D3FEND and OWL-Time, including the new property `hasTemporalExtent`.
- **Documentation.** A description (`rdfs:comment`) for each of the 366 properties that had none, generated from its label, domain and range and marked as such; HTML documentation in `docs/`.
- **Tests.** Seven inconsistency tests, an extended test graph with the expected inferences, and `tests/run_tests.sh` (35 tests).
- **RDF/XML copy.** `CODION-v1.1.owl`, the ontology in RDF/XML alongside the Turtle file, checked by the test script to be identical in content.
- **Worked example.** One connected, fictitious campaign across all five modules, with five competency queries (CQ7–CQ11).

### Changed

- The ontology is now in the OWL 2 DL profile. Version 1.0 was not, for three reasons, now corrected: the values of `disarm:sourceUrl` were IRIs although the property is a datatype property (they are now `xsd:anyURI` literals); the metadata annotation properties (Dublin Core, VANN, SKOS) were not declared; and two ranges used datatypes outside the OWL 2 datatype map (`channelFoundedDate` is now `xsd:dateTime`, and `patternRecurrenceInterval` is now `xsd:string`, holding an ISO 8601 duration).
- The redundant axiom `channelCompetingWith rdfs:subPropertyOf owl:topObjectProperty` was removed. It made Protégé count 253 object properties for version 1.0, where 252 are declared.
- 39 properties that shared a label with another property received a unique label derived from their identifier.
- `belongsToModule` is documented as recording both the module and the kind of construct.
- Corrections after a scan with the OntOlogy Pitfall Scanner (OOPS!): descriptions added for five DISARM properties (P08); explicit range, any CODION or DISARM entity, for `assertionSubject` and `assertionObject` (P11); fuller descriptions for `topicallySimilarTo` and `vulnerabilityAffectsAudienceSegment` (P20) and for `Event` and `Effect`, which OOPS! flagged as possibly equivalent but which are distinct and disjoint by design (P30). The remaining P13 cases (object properties without a declared inverse) are left by design: inverses are declared where they serve the competency questions.

### Removed

- `UnknownActor`. Being unknown is a state of knowledge about an actor, not a kind of actor; use an instance of `Actor` with `identificationStatus` instead, one instance per unidentified actor.

## 1.0.0 (2026-11-10)

First release under the name CODION (previously released as CODO, https://doi.org/10.5281/zenodo.24086889).
