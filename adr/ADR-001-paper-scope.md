# ADR-001: Paper Scope — Standalone Conceptual Paper, Not Lab Extension

**Date:** 2025
**Status:** Accepted
**Context:** AMO Research Series — Chain Integrity in Autonomous Governance Systems

---

## Context

The AI-Delegation-Learning-Lab produced four executable scenarios demonstrating:
1. Valid derivation chain construction with scope containment
2. Scope violation detection at grant issuance time
3. Cascade revocation via derivation graph traversal
4. Chain replay auditing with divergence detection

Upon completing the lab, two architectural options were available for packaging the theoretical claims the lab evidences:

**Option A:** Extend the lab's README with a theory section explaining the structural principles.

**Option B:** Create a standalone conceptual paper repository that treats the lab as empirical evidence and derives the formal theory independently.

---

## Decision

**Option B is adopted.** This repository is a standalone paper, not an extension of the lab.

---

## Rationale

### 1. The Lab and the Theory Operate at Different Layers

The AI-Delegation-Learning-Lab is an **empirical artefact**: it demonstrates that specific mechanics work correctly in a specific implementation. Its claims are bounded: "in this implementation, cascade revocation propagated correctly through a three-node chain."

Chain integrity is a **structural claim**: it is a domain-independent property that must hold in any governance system, regardless of implementation language, agent framework, or domain. Embedding that claim in a lab README would conflate the empirical scope of the lab with the theoretical scope of the claim.

The AMO Research Series distinguishes these layers explicitly:
- Labs: empirical, implementation-specific, mechanics-focused
- Papers: theoretical, domain-independent, structure-focused

Placing the theory inside the lab violates this layer separation.

### 2. Referenceability and Citability

A standalone paper can be:
- Published to Zenodo with a DOI independent of the lab
- Referenced in future AMO papers without implying lab dependency
- Read by practitioners who do not need to understand the lab's implementation

A README section cannot be independently cited, versioned, or published.

### 3. The Formal Specification Requires Separation

The formal specification (`formal-spec.md`) defines seven formal structures with mathematical notation, proofs, and composability theorems. This content is categorically inappropriate for a lab README. It constitutes a standalone specification document that will be referenced by future AMO Core v3 implementation work.

### 4. The Theory Extends Beyond the Lab's Scope

The lab demonstrates chain integrity for a software agent delegation scenario. The paper extends the claim to:
- Hardware authority channels (AMO hardware governance architecture)
- Multi-agent AI systems at inference time
- QubesOS isolation architecture
- AMO Core v3's orbital authority model

None of these extensions are implemented in the lab. Including them in the lab README would overstate the lab's empirical scope. They belong in a theory document with a clearly stated scope.

### 5. Corpus Architecture Consistency

The AMO Research Series corpus architecture is:
```
Papers (Zenodo, academic) → abstract, cite, extend
Labs (GitHub, executable) → demonstrate, validate, evidence
```

This pattern must be maintained consistently. Labs cite the papers they implement. Papers cite the labs that evidence them. Mixing the two types into a single artefact breaks the corpus navigation model and makes the relationship between theory and evidence ambiguous.

---

## Consequences

### Positive
- Clean separation between empirical evidence (lab) and structural theory (paper)
- Paper can be cited independently with a Zenodo DOI
- Formal specification is accessible to implementers without requiring lab knowledge
- Theory scope is not artificially constrained by lab implementation choices
- Consistent with AMO Research Series corpus architecture

### Negative
- Requires maintaining two repositories for related material
- Readers must navigate between lab and paper to get the full picture

### Mitigations
- `references/implementation-evidence.md` provides explicit links from paper to lab
- Lab README will cross-reference this paper in its theory section
- Both repositories are listed in the AMO Research Series index

---

## Alternatives Considered and Rejected

| Option | Reason Rejected |
|--------|----------------|
| Extend lab README | Conflates empirical and theoretical layers; breaks corpus architecture |
| Merge lab and paper into single repo | Lab is executable code; paper is mathematical theory — different tooling, audiences, and versioning needs |
| Publish as a section of an existing AMO paper | Chain integrity is a first-class primitive warranting standalone treatment; embedding it dilutes both documents |
| Defer until more labs exist | The structural law is derivable from existing lab evidence; deferral adds no theoretical value |

---

*AMO Research Series — Architecture Decision Records*
