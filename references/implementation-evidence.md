# Implementation Evidence — AI-Delegation-Learning-Lab

**AMO Research Series — Evidence Reference Document**

*Companion to: Chain Integrity in Autonomous Governance Systems*

---

## Purpose

This document records the empirical basis for the theoretical claims made in `paper/chain-integrity-paper.md`. Chain integrity is a structural law. The AI-Delegation-Learning-Lab is the executable demonstration that the mechanics implied by that law are implementable and produce the predicted outcomes.

The relationship is precise: the lab does not *prove* chain integrity — it *evidences* the mechanics that chain integrity requires. The proof is in `paper/formal-spec.md`. The lab validates that the formal conditions can be implemented without contradiction.

---

## Primary Evidence Repository

| Field | Value |
|-------|-------|
| Repository | AI-Delegation-Learning-Lab |
| URL | https://github.com/p0p1as71/AI-Delegation-Learning-Lab |
| Series | AMO Research Series |
| Type | Executable lab (empirical validation) |
| Status | Complete — four scenarios implemented and verified |

---

## Evidence Mapping

The following table maps each chain integrity condition (from `formal-spec.md`) to the specific lab scenario that demonstrates its implementability.

### Condition 1: ScopeContainment → Lab Scenario 2

**Scenario name:** Scope Violation Detection

**What it demonstrates:**
- An attempt to issue a derived grant with `scope ⊄ parent.scope` is intercepted at grant issuance time.
- The grant object is never created — rejection is structural, not policy-layer.
- The event log records the rejection event with the violating scope and the parent scope.

**Relevance to formal spec:**
- Validates `issue(G)` precondition: `ScopeContainment({G_p, G})` checked before `register(G)`.
- Confirms that `ScopeViolation(G, G_p)` detection is O(1) per grant issuance, not deferred.

**Key result:** Scope escalation attempts produce `SCOPE_VIOLATION` rejections, not silent grant issuances. No scope-violating grant exists in the system after any scenario run.

---

### Condition 2: CausalTraceability → Lab Scenario 1

**Scenario name:** Basic Delegation Chain Construction

**What it demonstrates:**
- A three-node chain (Root → Orchestrator → SubAgent → Tool) is constructed with full derivation metadata.
- Each grant contains a `delegated_from` field correctly referencing its parent's `id`.
- The `CausalTrace(G_tool)` function traverses the chain correctly: `{G_sub, G_orch, G_root}`.
- Orphan detection: introducing a deliberate orphan (grant with invalid `delegated_from`) is detected on access.

**Relevance to formal spec:**
- Validates `Grant` well-formedness condition 4: `∃ G_p: G_p.id = G.delegated_from`.
- Confirms `CausalTrace(G)` terminates at `G_root` for all well-formed grants.

**Key result:** All grants in all scenario runs have unbroken causal traces to root. Orphaned grants are detected and rejected on first access.

---

### Condition 3: RevocationPropagation → Lab Scenario 3

**Scenario name:** Cascade Revocation

**What it demonstrates:**
- Revoking the Orchestrator grant (`G_orch`) produces immediate revocation of `G_sub` and `G_tool`.
- Revocation traversal is performed over the DerivationGraph, not a separately maintained revocation list.
- The revocation operation is atomic: no intermediate state exists in which some descendants are REVOKED and others are ACTIVE.
- Grants not in `Derived(G_orch)` (including other root-level grants) are unaffected.

**Relevance to formal spec:**
- Validates `revoke(G)` postcondition: `∀ G' ∈ Derived(G) ∪ {G}: G'.state = REVOKED`.
- Confirms depth-unbounded propagation: the lab uses a three-level depth; the traversal algorithm is recursive over the DerivationGraph with no hard depth limit.
- Confirms sibling non-interference: grants sharing a common ancestor with `G_orch` but not descended from `G_orch` retain `ACTIVE` state.

**Key result:** After `revoke(G_orch)`, the system contains zero `ACTIVE` grants with `G_orch` in their causal trace. The revocation was completed in a single transaction.

---

### Condition 4: ReplayVerifiability → Lab Scenario 4

**Scenario name:** Chain Replay Auditing

**What it demonstrates:**
- The complete DerivationGraph state at any timestamp *t* is reconstructable by `replay(EventLog[0..t])`.
- `replay()` applied to the complete event log produces identical state to the live system at each checkpoint.
- A deliberate out-of-band state mutation (modifying a grant's state directly in the state store without a log entry) is detected as divergence: `replay(log) ≠ current_state`.
- Divergence detection identifies the specific grant and timestamp of the mutation.

**Relevance to formal spec:**
- Validates `ReplayVerifiability` formal definition: `∀ t: state(chain, t) = replay(EventLog[0..t])`.
- Validates `Divergence(t)` detection.
- Confirms that `StateSnapshot` events produced by verified replay can be used for checkpoint-based replay optimisation.

**Key result:** Replay is deterministic. Every scenario run that does not introduce deliberate mutations produces `Divergence = false` at all checkpoints. Scenarios with deliberate mutations produce `Divergence = true` at the mutation timestamp, with correct identification of the affected grant.

---

## Evidence Boundary

The lab's empirical scope is **bounded**. The following claims are *not* evidenced by the lab and are established by theoretical argument in the paper alone:

| Claim | Status | Location |
|-------|--------|----------|
| Domain-independence of chain integrity | Theoretical | Paper §6, §7 |
| Applicability to hardware authority channels | Theoretical | Paper §6.4 |
| Inference-time delegation requirements | Theoretical | Paper §6.2 |
| AMO Core v3 orbital model as structural expression | Theoretical | Paper §7 |
| Composability Theorem | Formal proof | formal-spec.md |
| Optimised cascade revocation (topological batch update) | Design guidance | formal-spec.md, Def. 6 |

The lab is intentionally scoped to a software agent delegation scenario using Python. The theoretical claims generalise this scenario; the lab does not need to implement all generalisations to serve as valid evidence for the core mechanics.

---

## Relationship Diagram

```
AI-Delegation-Learning-Lab
    │
    ├── Scenario 1: Basic chain construction
    │       └── evidences → CausalTraceability (Def. 5)
    │
    ├── Scenario 2: Scope violation detection
    │       └── evidences → ScopeContainment (Def. 4)
    │
    ├── Scenario 3: Cascade revocation
    │       └── evidences → RevocationPropagation (Def. 6)
    │
    └── Scenario 4: Chain replay auditing
            └── evidences → ReplayVerifiability (Def. 7)

All four scenarios jointly evidence → ChainIntegrity predicate (Def. 3)

Chain-Integrity-in-Autonomous-Governance-Systems (this repo)
    └── extracts structural law from lab evidence
    └── formalises as domain-independent governance primitive
    └── extends to multi-agent AI, hardware, AMO Core architecture
```

---

## How to Reproduce

Clone the lab repository and run the scenario suite:

```bash
git clone https://github.com/p0p1as71/AI-Delegation-Learning-Lab
cd AI-Delegation-Learning-Lab
# Follow lab README for environment setup and scenario execution
```

Each scenario produces:
- A structured event log in JSON format
- A terminal summary of chain state before and after key operations
- A divergence report for Scenario 4

The formal correspondence between scenario output and the formal definitions in `formal-spec.md` is verified by the lab's test suite.

---

*AMO Research Series — Evidence Reference*
*Ricardo Rubio Albacete, 2025*
