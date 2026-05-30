#!/usr/bin/env bash
# setup.sh — Chain-Integrity-in-Autonomous-Governance-Systems
# Run from inside the repo directory
set -e
echo "Creating directory structure..."
mkdir -p paper diagrams adr references
echo "Writing files..."

cat > 'README.md' << 'ENDOFFILE_CHAIN_INTEGRITY_REPO'
# Chain Integrity in Autonomous Governance Systems

**AMO Research Series — Conceptual Paper Repository**

> *Governance without chain integrity is policy, not constraint. Chain integrity is what transforms a sequence of delegations into a verifiable authority structure.*

---

## What This Repository Is

This repository contains the conceptual paper and formal specification that extract the structural law evidenced by the [AI-Delegation-Learning-Lab](https://github.com/p0p1as71/AI-Delegation-Learning-Lab): **Chain Integrity as a governance primitive**.

The lab demonstrated, through four executable scenarios, that delegation does not transfer authority — it issues a derived, scoped, time-bounded grant. This paper formalises the structural law that makes that distinction load-bearing across any autonomous governance domain.

Chain integrity is **not a feature to be added** to a governance system. It is the minimal structural condition that makes a governance system verifiable at all.

---

## Thesis

A governance system is chain-integral if and only if:

1. Every state transition in every node of the authority chain is **replayable**
2. Every grant is **causally traceable** to a root grant
3. Revocation at any node **propagates structurally** to all derived grants
4. No delegation can **exceed the scope** of its parent grant

These four properties are domain-independent. They hold identically for filesystem capabilities, AI agent authority channels, API permission hierarchies, and hardware governance architectures.

---

## Positioning in the AMO Corpus

```
AMO Core v3 (architecture — Spanish, orbital repository model)
    └── AMO Research Series (English, Zenodo)
            ├── Papers 1–8 (published)
            │       ├── Paper 1: Structural governance foundations
            │       ├── Paper 2–7: Authority collapse, commit boundary, admissibility
            │       └── Paper 8: AMO vs. OTANIS comparison
            │
            ├── AI-MCP-Learning-Lab
            │       └── empirical: identity ≠ authority
            │
            ├── AI-Delegation-Learning-Lab
            │       └── empirical: derivation mechanics, cascade revocation, chain replay
            │
            └── Chain-Integrity-in-Autonomous-Governance-Systems  ← THIS REPO
                    └── conceptual: the structural law the lab evidence supports
```

**Relationship layer:**
- AMO Core v3 defines *how* authority is encoded structurally (orbital architecture, radial not vertical).
- The Research Series defines *why* those structural choices are necessary (governance theory).
- The Labs provide *empirical validation* of specific mechanics.
- This paper extracts the **minimal formal condition** that unifies all three layers.

---

## Repository Structure

```
Chain-Integrity-in-Autonomous-Governance-Systems/
├── README.md                          ← you are here
├── paper/
│   ├── chain-integrity-paper.md       ← full academic paper (10 sections)
│   └── formal-spec.md                 ← formal definitions, properties, proofs
├── diagrams/
│   ├── chain-integrity-model.svg      ← authority chain structure
│   ├── derivation-vs-transfer.svg     ← conceptual distinction diagram
│   └── cascade-revocation.svg        ← revocation propagation model
├── adr/
│   └── ADR-001-paper-scope.md        ← why standalone paper, not lab extension
└── references/
    └── implementation-evidence.md    ← AI-Delegation-Learning-Lab as empirical basis
```

---

## Reading Order

| Step | File | Purpose |
|------|------|---------|
| 1 | `adr/ADR-001-paper-scope.md` | Understand why this exists as a standalone artefact |
| 2 | `paper/chain-integrity-paper.md` | Full conceptual and theoretical treatment |
| 3 | `paper/formal-spec.md` | Machine-checkable definitions and properties |
| 4 | `references/implementation-evidence.md` | Grounding in the lab's empirical results |
| 5 | `diagrams/` | Visual models of all three structural concepts |

---

## Relation to AMO Core v3

AMO Core v3's orbital architecture encodes authority as **radial, not vertical**. The orbital model is a structural consequence of chain integrity: a node at orbit *n* cannot hold authority that has not propagated inward from orbit *n−1*. The `amo-foundation` repository defines the root grant semantics. Every outer orbit is a derived grant with scope ⊆ parent scope.

Chain integrity is therefore not an addition to AMO Core — it is the mathematical condition that the orbital architecture is designed to satisfy.

---

## Status

| Artefact | Status |
|----------|--------|
| Paper (all 10 sections) | Complete |
| Formal specification (all 7 definitions) | Complete |
| Diagrams (SVG) | Complete |
| ADR-001 | Complete |
| Implementation evidence | Complete |

---

## Citation

> Rubio Albacete, R. (2025). *Chain Integrity in Autonomous Governance Systems*. AMO Research Series. Zenodo. [https://zenodo.org/communities/amo_research/](https://zenodo.org/communities/amo_research/)

---

*AMO Research Series — Architecture-first governance for autonomous systems.*
ENDOFFILE_CHAIN_INTEGRITY_REPO

cat > 'paper/chain-integrity-paper.md' << 'ENDOFFILE_CHAIN_INTEGRITY_REPO'
# Chain Integrity in Autonomous Governance Systems

**AMO Research Series — Conceptual Paper**

*Ricardo Rubio Albacete*
AMO Research Series, 2025

---

## Abstract

Contemporary autonomous systems increasingly operate through layered delegation: an orchestrating agent authorises a subordinate agent, which in turn authorises a tool, which accesses a resource. Each step in this chain may be individually sanctioned, yet the aggregate can produce authority structures that no designer intended and no audit log can reconstruct. This paper identifies **chain integrity** as the minimal structural primitive required to prevent that collapse.

Chain integrity is not a security feature, an access-control policy, or a runtime check. It is a property of the authority structure itself — a boolean predicate that either holds for an entire delegation chain or fails the chain as a whole. A system that lacks chain integrity does not have weak governance; it has no governance in the formal sense, only policy expressed as text.

We formalise four necessary and sufficient conditions for chain integrity: scope containment, causal traceability, revocation propagation, and replay verifiability. We show that cascade revocation is a *logical consequence* of chain integrity, not an optional feature. We show that replay is a *governance requirement*, not optional tooling. And we show that these conditions are domain-independent — identical in structure whether applied to filesystem capability systems, AI agent authority hierarchies, API permission graphs, or hardware authority channels.

The AI-Delegation-Learning-Lab of the AMO Research Series provides empirical validation of the mechanics described here. This paper extracts the structural law those mechanics evidence.

---

## 1. The Problem: Delegation Without Traceability

### 1.1 The Authority Ambiguity Failure Mode

When a governance system permits delegation without enforcing traceability, it creates what we term **authority ambiguity**: a state in which it is impossible to determine, for any active permission, whether that permission is still valid, what its scope boundaries are, or what root authority it derives from.

Authority ambiguity is not primarily a security risk — it is a logical defect. A permission that cannot be traced to a root grant is not a derived permission; it is an asserted permission. An asserted permission cannot be revoked through the authority chain because it has no chain. It can only be revoked by direct enumeration — which requires knowing it exists in the first place.

Consider a three-node delegation: Root → Orchestrator → SubAgent → Tool. If each step records only the immediate grant (Orchestrator authorised SubAgent, SubAgent authorised Tool) without recording the derivation relationship (SubAgent's authority is derived from Orchestrator's, which is derived from Root's), then:

- Revoking Orchestrator's authority does not automatically revoke SubAgent's authority.
- SubAgent's scope cannot be compared against Root's scope to check for violation.
- The state of the chain at time *t* cannot be reconstructed from logs at time *t+Δ*.

This is not a failure of implementation. It is a failure of the governance model's structure.

### 1.2 Why Policy Is Insufficient

The conventional response to authority ambiguity is to impose policy: rules specifying what agents may and may not do, enforced at runtime by a policy engine. Policy-based approaches fail to address the structural problem for two reasons.

**Policy enforces permitted state, not permitted transitions.** A policy engine checks whether an agent's current action is authorised. It does not check whether the agent's authority to perform that action was validly derived. An agent that received authority through an invalid delegation chain will pass policy checks if the action itself is within its stated scope — even if its scope was expanded beyond what its parent grant permitted.

**Policy cannot enforce what it cannot observe.** Cascade revocation requires knowing the complete set of derived grants at the moment of revocation. A policy engine that does not maintain the derivation graph cannot enumerate those grants. It can only refuse future requests from known revoked principals — it cannot proactively invalidate grants already issued.

Chain integrity is the structural property that makes policy enforcement coherent. Without it, policy is advice expressed formally.

### 1.3 The Multi-Agent Amplification

The authority ambiguity problem is not new — it appears in capability-based operating systems research from the 1970s. What is new is the scale and dynamism introduced by multi-agent AI systems.

In a classical capability system, the delegation graph is static or slowly changing, managed by human administrators. In a multi-agent AI system, delegation events occur at inference time, may be initiated by agents without explicit human authorisation, and can produce delegation chains of arbitrary depth within a single task execution. The failure modes scale with delegation depth and velocity.

A governance framework adequate for multi-agent autonomous systems must therefore treat chain integrity not as a desirable property but as a minimum viable condition.

---

## 2. Derivation vs. Transfer: The Structural Distinction

### 2.1 Why the Distinction Is Load-Bearing

The entire theoretical architecture of chain integrity rests on one foundational distinction: **derivation is not transfer**.

When a principal *P* transfers authority to principal *Q*, *P* loses that authority and *Q* gains it. The grant is unitary. There is no ongoing structural relationship between the two principals mediated by the grant — the grant's validity is independent of *P*'s continued authority.

When a principal *P* derives a grant for principal *Q*, *P* retains its authority and *Q* receives a scoped, bounded, causally linked grant. The grant's validity is structurally dependent on *P*'s continued authority. If *P*'s authority is revoked, *Q*'s derived grant is logically invalid — not as a matter of policy, but as a matter of derivation structure.

This distinction is not semantic. It determines whether chain integrity is possible at all.

### 2.2 Transfer-Based Systems Cannot Be Chain-Integral

In a transfer-based authority system, there is no derivation graph — only a current-state ownership map. Revoking *P*'s authority has no effect on *Q* because *Q*'s authority does not depend on *P*'s. Cascade revocation is therefore impossible by construction. A transfer-based system may implement cascade revocation as an explicit policy, but that policy requires maintaining a separate tracking structure that is not part of the authority model itself. The tracking structure can go out of sync with the actual grant state.

### 2.3 Derivation-Based Systems Satisfy Chain Integrity By Construction

In a derivation-based system, every grant contains a reference to its parent grant. This reference is not metadata — it is a structural component of the grant's identity. A grant without a valid parent reference is not a derived grant; it is a root grant. A system that allows grants to exist without parent references (except for explicitly designated root grants) has broken its own derivation invariant.

Given a correct derivation-based model:

- The scope containment property follows from the derivation relationship: a derived grant cannot contain permissions not present in its parent, because the parent is the authority from which permissions are issued.
- Causal traceability follows by induction: if every grant references its parent, then every grant has a path to root.
- Revocation propagation follows from structural dependency: revoking a grant invalidates all grants whose derivation path passes through it.
- Replay verifiability follows if grant issuance and revocation events are logged with full grant content.

### 2.4 Implications for Agent Design

An agent architecture that treats authority as a token to be passed (transfer model) cannot be made chain-integral without fundamental redesign. An agent architecture that treats authority as a derived grant (derivation model) satisfies chain integrity by construction, provided the four formal properties are implemented without exception.

This has direct implications for AI agent system design: the authority model must be chosen before the delegation mechanics are implemented. Retrofitting chain integrity onto a transfer-based system produces a hybrid that satisfies neither model cleanly.

---

## 3. Chain Integrity: Formal Definition

The formal definitions are specified fully in `formal-spec.md`. This section provides conceptual grounding for each property.

### 3.1 The Four Necessary and Sufficient Conditions

**Condition 1: Scope Containment**

For every derived grant *G_d* with parent grant *G_p*:
```
scope(G_d) ⊆ scope(G_p)
```

A delegation cannot create permissions. It can only narrow, time-bound, or context-restrict the permissions already present in the parent grant. Any grant whose scope is not a subset of its parent's scope represents either an implementation error or a deliberate attempt at scope escalation. Both must be detectable and rejectable at grant issuance time.

**Condition 2: Causal Traceability**

For every grant *G* in the system, there exists a finite derivation path:
```
G → G_parent → G_grandparent → ... → G_root
```

Every grant must have an unbroken chain of parent references terminating at a designated root grant. Orphaned grants — grants whose parent has been revoked or deleted without triggering revocation of derived grants — violate causal traceability. An orphaned grant is an asserted permission masquerading as a derived permission.

**Condition 3: Revocation Propagation**

For every grant *G* in the derivation graph, let *Derived(G)* denote the set of all grants that have *G* in their causal trace:
```
revoke(G) → ∀ G' ∈ Derived(G): revoke(G')
```

Revocation must be immediate and structural, not eventual and policy-based. A system in which revocation propagates asynchronously creates a window during which derived grants remain valid after their parent has been revoked — a window that can be exploited deliberately or create inconsistent state inadvertently.

**Condition 4: Replay Verifiability**

The complete state of every grant and the complete state of the derivation graph at any time *t* must be reconstructable from the event log alone:
```
∀ t: state(chain, t) = replay(event_log[0..t])
```

This condition transforms the event log from an audit trail (a record of what happened, consulted post-hoc) into a governance primitive (the authoritative source of truth from which current state is derived). If current state cannot be replayed from the log, the log is not a governance primitive — it is a report.

### 3.2 The Predicate

```
ChainIntegral(chain) ⟺
    ScopeContainment(chain) ∧
    CausalTraceability(chain) ∧
    RevocationPropagation(chain) ∧
    ReplayVerifiability(chain)
```

The predicate is boolean and applies to the chain as a whole. A chain that satisfies three of the four conditions is not "mostly chain-integral" — it is not chain-integral. The conditions are jointly necessary because each one depends on the others for its own validity:

- Scope containment without causal traceability cannot be verified (you cannot check the parent scope if you cannot find the parent).
- Causal traceability without revocation propagation produces orphaned valid grants after parent revocation.
- Revocation propagation without replay verifiability cannot be audited after the fact.
- Replay verifiability without scope containment can reconstruct a history of scope violations without preventing them.

---

## 4. Cascade Revocation as Structural Consequence

### 4.1 Not a Feature

Cascade revocation is typically presented as a feature of governance systems: "when a principal is revoked, all its delegations are automatically revoked." This framing is misleading. It suggests that cascade revocation is an optional capability that can be added to a governance system.

In a chain-integral system, cascade revocation is not a feature. It is a logical consequence of the revocation propagation condition. A chain-integral system that does not implement cascade revocation is a contradiction in terms — it claims to satisfy the chain integrity predicate while violating one of the predicate's necessary conditions.

Conversely, a system that *does* implement cascade revocation but does not satisfy the other three conditions of chain integrity has a revocation mechanism without a governance structure. The mechanism can revoke grants that are known — it cannot revoke grants it cannot enumerate because causal traceability is not maintained.

### 4.2 The Enumeration Dependency

Cascade revocation requires, at the moment of revocation of grant *G*, the complete enumeration of *Derived(G)*. This enumeration is only possible if the derivation graph is maintained as a first-class data structure, not reconstructed on demand.

Three architectural consequences follow:

1. Every grant issuance event must register the new grant in the derivation graph immediately, as part of the issuance transaction — not asynchronously.
2. The derivation graph must be queryable by parent grant: given *G*, return all *G'* where *G* is in the causal trace of *G'*.
3. Revocation must be a transaction over the derivation graph: atomic enumeration followed by atomic state update for all derived grants.

If any of these three conditions are relaxed, cascade revocation cannot be guaranteed to be complete.

### 4.3 Depth-Unbounded Revocation

A key correctness requirement is that cascade revocation must operate at unbounded depth. Given a chain Root → A → B → C → D, revoking A must revoke B, C, and D — not only B. A system that implements single-level revocation (revoke A, revoke its direct children) and relies on subsequent propagation rounds is not performing cascade revocation — it is performing iterative revocation, which has a time window of inconsistency at each depth level.

The formal requirement is that `revoke(G)` atomically updates the state of all grants *G'* ∈ *Derived(G)* in a single operation. In practice, this requires either a recursive traversal of the derivation graph within a single transaction, or a topological sort of *Derived(G)* with a batch state update.

---

## 5. Replay as Audit Primitive

### 5.1 The Distinction Between Audit Trail and Governance Primitive

An **audit trail** records what happened so it can be reviewed post-hoc. An **audit primitive** is the authoritative source of truth from which current system state is derived. The distinction is whether the log is consulted to understand state or used to *construct* state.

In most production systems, the event log is an audit trail: current state is stored in a mutable state store, and the log is a record of mutations. The state store is authoritative; the log is derivative. This is appropriate for many applications. It is not appropriate for chain-integral governance systems, because a mutable state store that diverges from the event log destroys the replay verifiability condition.

In a chain-integral system, the event log is the governance primitive: current state is the result of replaying the event log from genesis. The state store (if present) is a cache of the current replay result, not an independent source of truth.

### 5.2 Why Replay Must Be Complete

Partial replay — replaying from a snapshot — is acceptable for performance if two conditions hold:

1. The snapshot was generated by a verified replay from genesis.
2. The snapshot itself is stored in the event log as a verified state commitment.

A snapshot generated by reading current state from a mutable store and writing it to the log does not satisfy condition 1. If the current state store has diverged from the log (due to a bug, an out-of-band mutation, or a failed transaction), the snapshot encodes the divergence and subsequent replays from that snapshot will produce incorrect state.

### 5.3 Replay as Detection Mechanism

Beyond its role as a governance requirement, replay serves as a detection mechanism for chain integrity violations:

- A replay that produces a different chain state than the current state store indicates that the store has been mutated outside the event log — a chain integrity violation.
- A replay that encounters a grant with no valid parent reference indicates an orphaned grant — a causal traceability violation.
- A replay that encounters a scope-expanding delegation indicates a scope containment violation.

Because replay is independent of current state, it cannot be fooled by mutations to the state store. This makes it the correct instrument for governance audits, not periodic state inspections.

### 5.4 Relation to the AI-Delegation-Learning-Lab

The AI-Delegation-Learning-Lab implemented chain replay auditing as Scenario 4. That scenario demonstrated that a complete delegation chain — including grants, revocations, and scope changes — could be reconstructed from the event log alone, and that the reconstructed state matched the expected state exactly. It also demonstrated that introducing a deliberate state mutation (modifying the state store without a log entry) was detectable by replay divergence.

This empirical result validates the theoretical claim: replay is not tooling, it is the governance mechanism.

---

## 6. Implications for Multi-Agent Autonomous Systems

### 6.1 Agent Authority as Derived Grant

In a multi-agent AI system, each agent operates with some set of capabilities: tools it can invoke, resources it can access, sub-agents it can delegate to. These capabilities constitute the agent's authority scope. The question chain integrity poses is: what is the derivation structure of that scope?

In most current multi-agent frameworks, agent authority is configured statically (at system design time) or asserted dynamically (an orchestrator tells a sub-agent what it can do, with no structural enforcement). Neither model supports chain integrity:

- Static configuration produces a transfer model: authority is assigned, not derived, so revocation does not propagate.
- Dynamic assertion without derivation records produces orphaned grants: the sub-agent's authority has no traceable relationship to the orchestrator's authority scope.

A chain-integral multi-agent system requires that:
1. Every agent's authority scope is a derived grant from its delegating agent's scope.
2. Every delegation event is recorded in the event log with full grant content.
3. Scope is checked at delegation time: the orchestrator cannot grant a sub-agent permissions not present in its own scope.
4. Agent termination or revocation triggers cascade revocation of all grants issued by that agent.

### 6.2 The Inference-Time Delegation Problem

Multi-agent AI systems introduce a class of delegation events that has no classical analogue: **inference-time delegation**. An orchestrating agent, in the course of generating a response, may decide to invoke a sub-agent or tool. That invocation is a delegation event — the sub-agent receives a scope to operate within for that invocation. But in most implementations, this delegation is implicit: there is no grant object created, no scope check performed, no event logged.

Implicit inference-time delegation is incompatible with chain integrity. To satisfy chain integrity, every delegation event — including inference-time invocations — must produce a grant object, check scope containment, and generate a log entry. This has latency implications (grant creation and scope checking add overhead to each inference step) and requires that the authority system be integrated into the inference loop, not layered on top of it.

This integration requirement is one of the primary reasons authority must be treated as an architectural primitive, not a security add-on.

### 6.3 Scope Creep in Long-Running Chains

Multi-agent systems that operate over extended time horizons (persistent agents, long-running tasks) face a specific chain integrity risk: **incremental scope creep**. Each delegation in a chain may be individually valid (derived scope ⊆ parent scope), but if the root grant's scope changes over time and derived grants are not revalidated, the chain can become invalid without any individual delegation being obviously incorrect.

Chain integrity requires that derived grants are revalidated whenever a parent grant's scope changes. In practice, this means that scope changes should trigger cascade revocation of derived grants, requiring re-delegation under the new scope. This is operationally expensive but is the correct behaviour under the chain integrity predicate.

### 6.4 Hardware Authority Channels

Chain integrity applies without modification to hardware authority channels — the mechanism by which software agents are granted access to hardware resources (sensors, actuators, communication interfaces). In the AMO hardware governance architecture, hardware access is mediated by an authority channel that issues derived grants scoped to specific hardware capabilities.

A hardware authority channel that satisfies chain integrity ensures that:
- An AI agent cannot access hardware capabilities not present in its derived grant.
- Revocation of an agent's hardware grant immediately removes hardware access.
- The history of hardware access grants is replayable and auditable.

This is structurally identical to the software delegation case — which confirms the domain-independence claim.

---

## 7. Relation to AMO Core

### 7.1 The Orbital Architecture as Structural Expression of Chain Integrity

AMO Core v3's orbital architecture models authority as radial rather than vertical. The root authority resides at the innermost orbit (orbit 0: `amo-foundation`). Each outer orbit holds derived authority: orbit *n* can only hold authority granted by orbit *n−1*.

This is a direct architectural expression of the causal traceability condition: a grant at orbit *n* has a causal trace that passes through orbits *n−1*, *n−2*, ..., 0. The orbital structure makes it architecturally impossible to create a grant at orbit *n* without a valid parent at orbit *n−1* — scope containment is enforced by structure, not policy.

The AMO orbital repositories are:
```
amo-foundation (orbit 0, root grant)
    └── amo-core (orbit 1)
            ├── amo-design-orbit (orbit 2)
            ├── amo-validation-orbit (orbit 2)
            ├── amo-runtime (orbit 2)
            └── amo-observability-orbit (orbit 2)
```

Each orbit's authority scope is a subset of its parent orbit's scope. Revocation propagates inward-to-outward: revoking `amo-core` revokes all orbit-2 authorities simultaneously.

### 7.2 The Commit Boundary and Chain Integrity

AMO Core's central architectural law — "Authority must collapse before mutation becomes reachable" — is a specific instantiation of the chain integrity predicate applied to state mutation events.

The Commit Boundary is the point at which a proposed state transition is evaluated for admissibility. For a state transition to be admissible, the requesting agent must present a valid authority chain traceable to root. If the chain is not intact — if any grant in the path has been revoked, has expired, or was issued with scope exceeding its parent — the transition is inadmissible and the commit boundary is not crossed.

The Authority Collapse Law follows: if the authority chain is not chain-integral at the moment of commit, authority collapses (is treated as absent) rather than being partially enforced. Partial enforcement of a broken chain produces unpredictable state transitions. Authority collapse produces a well-defined failure mode: the transition is rejected.

### 7.3 QubesOS Implementation Mirror

The QubesOS software implementation of AMO mirrors the hardware architecture structurally. Each QubesOS Qube corresponds to an orbit: the innermost Qube (dom0 equivalent in the AMO model) holds root authority. Derived Qubes hold derived authority scoped to specific operations.

The QubesOS isolation model enforces scope containment at the OS level: a Qube cannot access resources not explicitly granted by its parent Qube's policy. This is a structural enforcement of chain integrity, not a policy-layer enforcement.

---

## 8. Implementation Evidence

The AI-Delegation-Learning-Lab provides empirical validation of the chain integrity properties described in this paper. The lab implemented four executable scenarios:

**Scenario 1: Basic delegation chain construction**
Demonstrated that a three-node delegation chain (Root → Orchestrator → SubAgent → Tool) produces valid derived grants when each delegation records the parent grant reference and checks scope containment. Confirmed that grant objects contain the full derivation metadata required for causal traceability.

**Scenario 2: Scope violation detection**
Demonstrated that an attempt to issue a derived grant with scope exceeding the parent grant's scope is detected and rejected at grant issuance time. Confirmed that the rejection is structural (the grant object is never created) rather than policy-based (the grant is created but flagged).

**Scenario 3: Cascade revocation**
Demonstrated that revoking the Orchestrator's grant produces immediate, complete revocation of all derived grants (SubAgent, Tool) without explicit enumeration at the call site. The revocation traversal was performed over the derivation graph, not over a separately maintained revocation list.

**Scenario 4: Chain replay auditing**
Demonstrated that the complete derivation graph state at any point in time is reconstructable from the event log alone. Confirmed that deliberate mutations to the state store (simulating out-of-band modifications) are detectable as divergence between replay state and current state.

Full evidence documentation is in `references/implementation-evidence.md`.

---

## 9. Conclusion

Chain integrity is the minimal structural condition for verifiable autonomous governance.

A system that lacks chain integrity may enforce correct behaviour most of the time. It may pass audits conducted against its current state. It may satisfy every policy rule its designers intended. But it cannot be verified — it cannot be proven that its current state is the correct result of a traceable sequence of authorised transitions from a known root state.

Verifiability is not an optional property of governance systems. It is the property that makes governance meaningful. A governance system that cannot be verified is a system whose compliance can only be asserted, not demonstrated. In autonomous systems operating without continuous human oversight, asserted compliance is no compliance at all.

The four conditions of chain integrity — scope containment, causal traceability, revocation propagation, replay verifiability — are jointly necessary and sufficient for a delegation chain to constitute a governance structure rather than a delegation policy. They are domain-independent because they describe properties of the delegation structure itself, not properties of the domain in which that structure operates.

Building autonomous systems that satisfy these conditions requires treating authority as an architectural primitive: an object with formal structure, a defined derivation semantics, and a mandatory event record. This is more complex than treating authority as a configuration parameter or a runtime token. But the complexity is not incidental — it is the complexity of the problem of verifiable governance, and it cannot be elided by a simpler model without losing the verifiability property that justifies the governance claim.

Chain integrity is not an aspiration for future governance systems. It is the minimum condition for calling a system governed at all.

---

*AMO Research Series — Architecture-first governance for autonomous systems.*
*Ricardo Rubio Albacete, 2025*
ENDOFFILE_CHAIN_INTEGRITY_REPO

cat > 'paper/formal-spec.md' << 'ENDOFFILE_CHAIN_INTEGRITY_REPO'
# Chain Integrity — Formal Specification

**AMO Research Series — Formal Specification Document**

*Companion to: Chain Integrity in Autonomous Governance Systems*

---

## Notation Conventions

| Symbol | Meaning |
|--------|---------|
| `∀` | for all |
| `∃` | there exists |
| `∈` | element of |
| `⊆` | subset of (proper or equal) |
| `⊂` | proper subset of |
| `∧` | logical AND |
| `∨` | logical OR |
| `¬` | logical NOT |
| `→` | implies (material conditional) |
| `↦` | maps to |
| `⟺` | if and only if |
| `⊥` | bottom / undefined / invalid |
| `ℕ` | natural numbers |
| `𝒫(X)` | power set of X |
| `T` | totally ordered time domain |

---

## Definition 1: Grant

A **Grant** is a tuple encoding a single delegation event in the authority structure.

### Formal Structure

```
Grant = (id, scope, issuer, delegated_from, timestamp, expiry, state)
```

where:

```
id            : UUID                     -- globally unique grant identifier
scope         : 𝒫(Permission)            -- set of permissions this grant conveys
issuer        : Principal                -- the principal issuing this grant
delegated_from: UUID ∪ {ROOT}            -- parent grant id, or ROOT for root grants
timestamp     : T                        -- issuance time
expiry        : T ∪ {∞}                  -- expiration time; ∞ for non-expiring grants
state         : {ACTIVE, REVOKED, EXPIRED}  -- current lifecycle state
```

### Auxiliary Definitions

```
Permission  ::= (resource: ResourceID, operations: 𝒫(Operation), conditions: Condition*)
Principal   ::= an agent, human operator, hardware node, or system component that can hold authority
ResourceID  ::= opaque identifier for any governable resource
Operation   ::= any discrete action performable on a resource
```

### Well-Formedness Conditions

A Grant *G* is **well-formed** if and only if:

```
1. G.id is unique across all grants in the system
2. G.timestamp < G.expiry  (or G.expiry = ∞)
3. G.delegated_from = ROOT  ⟹  G.issuer is a designated root authority
4. G.delegated_from ≠ ROOT  ⟹  ∃ G_p : Grant such that G_p.id = G.delegated_from
5. G.state ∈ {ACTIVE, REVOKED, EXPIRED}
```

### Root Grant

A **root grant** is a Grant where `delegated_from = ROOT`. A system may have one or more root grants, but each root grant must be issued by a designated root authority. Root authorities are defined outside the grant system (by system design / hardware trust anchor).

---

## Definition 2: DelegationChain

A **DelegationChain** is an ordered sequence of Grants forming a causal derivation path from a root grant to a terminal grant.

### Formal Structure

```
DelegationChain(G_root, [G_1, G_2, ..., G_n]) where:

    G_root.delegated_from = ROOT
    G_1.delegated_from    = G_root.id
    G_2.delegated_from    = G_1.id
    ...
    G_n.delegated_from    = G_{n-1}.id
```

### Derived Set

For any Grant *G*, the set of all Grants derived from *G* (at any depth) is:

```
Derived(G) = { G' : Grant | G ∈ CausalTrace(G') }

CausalTrace(G) = {
    ∅                                         if G.delegated_from = ROOT
    {G_parent} ∪ CausalTrace(G_parent)        otherwise,
        where G_parent.id = G.delegated_from
}
```

Note: `CausalTrace(G)` is the set of ancestors of *G*. `Derived(G)` is the set of descendants of *G*.

### Derivation Graph

The **DerivationGraph** is the directed acyclic graph:

```
DerivationGraph = (V, E) where:
    V = { all Grants in the system }
    E = { (G_p, G_c) | G_c.delegated_from = G_p.id }
```

---

## Definition 3: ChainIntegrity Predicate

The **ChainIntegrity** predicate is a boolean function over a DelegationChain.

### Formal Definition

```
ChainIntegrity(chain) ⟺
    ScopeContainment(chain)    ∧
    CausalTraceability(chain)  ∧
    RevocationPropagation(chain) ∧
    ReplayVerifiability(chain)
```

### Global Predicate

For a system *S* containing a set of all grants *Grants(S)*:

```
SystemChainIntegrity(S) ⟺
    ∀ G ∈ Grants(S): ChainIntegrity(DelegationChain leading to G)
```

### Failure Semantics

When `ChainIntegrity(chain) = false`, the correct system response is authority collapse, not partial enforcement:

```
¬ChainIntegrity(chain) → AuthorityCollapse(chain)

AuthorityCollapse(chain): all state transitions requesting authority
    via `chain` are rejected; chain state is marked INTEGRITY_VIOLATED
```

This is the AMO Authority Collapse Law applied to the chain context.

---

## Definition 4: ScopeContainment

**ScopeContainment** requires that no derived grant conveys permissions not present in its parent grant.

### Formal Definition

```
ScopeContainment(chain) ⟺
    ∀ G ∈ chain where G.delegated_from ≠ ROOT:
        let G_p = grant where G_p.id = G.delegated_from
        in G.scope ⊆ G_p.scope
```

Expanded for the full chain:

```
∀ i ∈ [1..n]:  G_i.scope ⊆ G_{i-1}.scope
```

which implies, by transitivity:

```
∀ i ∈ [1..n]:  G_i.scope ⊆ G_root.scope
```

### Permission Ordering

The subset relation on `𝒫(Permission)` requires a partial order on Permission that respects resource and operation granularity:

```
P_1 ⊆ P_2 ⟺
    P_1.resource = P_2.resource
    ∧ P_1.operations ⊆ P_2.operations
    ∧ P_1.conditions are at least as restrictive as P_2.conditions
```

A derived grant may:
- Restrict operations (remove operations from the set)
- Add conditions (impose additional constraints)
- Narrow resource identifiers (e.g., restrict to a subtree)

A derived grant may not:
- Add operations not present in the parent
- Remove conditions present in the parent
- Expand resource scope beyond the parent's resource identifier

### Violation Detection

```
ScopeViolation(G, G_p) ⟺ ¬(G.scope ⊆ G_p.scope)
```

Scope violations must be detected and rejected at grant issuance time:

```
issue(G) ⟺ WellFormed(G) ∧ ScopeContainment({G_p, G}) → register(G)
          | otherwise                                     → reject(G, SCOPE_VIOLATION)
```

---

## Definition 5: CausalTraceability

**CausalTraceability** requires that every grant in the system has an unbroken derivation path to a root grant.

### Formal Definition

```
CausalTraceability(chain) ⟺
    ∀ G ∈ chain:
        ∃ finite sequence [G, G_{k-1}, ..., G_1, G_root] such that:
            G_{i}.delegated_from = G_{i-1}.id  ∀ i
            G_root.delegated_from = ROOT
            G_root.state = ACTIVE
```

The termination condition on `G_root.state` is critical: a chain whose root has been revoked violates causal traceability even if every intermediate link is structurally present.

### Orphan Detection

A Grant *G* is an **orphan** if its parent has been revoked or deleted without triggering revocation of *G*:

```
Orphan(G) ⟺
    G.delegated_from ≠ ROOT
    ∧ (¬∃ G_p: G_p.id = G.delegated_from
       ∨ G_p.state = REVOKED)
    ∧ G.state = ACTIVE
```

An orphan grant represents a chain integrity violation:

```
Orphan(G) → ¬CausalTraceability(any chain containing G)
```

### Invariant Maintenance

The system must maintain the following invariant at all times:

```
∀ G ∈ Grants(S) where G.state = ACTIVE:
    ¬Orphan(G)
```

This invariant is maintained by ensuring revocation is atomic with orphan elimination (see Definition 6).

---

## Definition 6: RevocationPropagation

**RevocationPropagation** requires that revoking any grant in the derivation graph atomically revokes all descendants.

### Formal Definition

```
RevocationPropagation(chain) ⟺
    ∀ G ∈ chain:
        revoke(G) → ∀ G' ∈ Derived(G) ∪ {G}: G'.state = REVOKED
```

The operation `revoke(G)` must be defined as an atomic operation over the derivation graph:

```
revoke(G):
    let D = Derived(G) ∪ {G}        -- compute full descendant set
    atomic:
        ∀ G' ∈ D: G'.state ← REVOKED
        ∀ G' ∈ D: emit(RevocationEvent(G'.id, timestamp=now()))
```

### Atomicity Requirement

The atomicity requirement is strict: there must be no time window in which some members of `Derived(G) ∪ {G}` are REVOKED and others remain ACTIVE. Such a window creates an exploitable inconsistency.

In distributed systems, this requirement implies either:

1. **Synchronous cascade**: revocation is not acknowledged until all descendants are confirmed revoked across all nodes.
2. **Pessimistic invalidation**: upon revocation of *G*, all authority checks for any grant in the derivation subtree rooted at *G* immediately return REVOKED, even before the distributed revocation is complete.

Option 2 is the correct choice for governance systems: a grant that is being revoked must be treated as revoked during the revocation operation, not as active until the operation completes.

### Expiry as Implicit Revocation

Grant expiry is a special case of revocation:

```
expired(G) ⟺ now() ≥ G.expiry
```

Expiry does not trigger cascade revocation by default — derived grants may have shorter expiry than their parent. However:

```
∀ G ∈ chain: expired(G_p) → AuthorityCollapse(any chain containing G_p)
```

An expired parent grant breaks causal traceability for its children. The system may either implement cascade expiry or implement authority collapse on expired-parent chains. The latter is stricter and preferred.

---

## Definition 7: ReplayVerifiability

**ReplayVerifiability** requires that the complete state of the derivation graph at any time *t* is reconstructable from the event log alone.

### Event Log Structure

```
EventLog = [Event_0, Event_1, ..., Event_k]

Event = GrantIssuance(grant: Grant, timestamp: T)
      | GrantRevocation(grant_id: UUID, reason: RevocationReason, timestamp: T)
      | GrantExpiry(grant_id: UUID, timestamp: T)
      | ScopeModification(grant_id: UUID, old_scope: 𝒫(Permission), new_scope: 𝒫(Permission), timestamp: T)
      | StateSnapshot(graph_hash: Hash, timestamp: T)   -- optional, for replay optimisation
```

Events are immutable once written. The log is append-only.

### Replay Function

```
replay(EventLog[0..k]) → DerivationGraph

replay([]) = DerivationGraph(∅, ∅)   -- empty graph

replay(EventLog[0..k]) =
    let G_{k-1} = replay(EventLog[0..k-1])
    in apply(G_{k-1}, EventLog[k])

apply(G, GrantIssuance(grant, _))      = G ∪ {grant}
apply(G, GrantRevocation(id, _, _))    = G with ∀ g ∈ Derived(id) ∪ {id}: g.state ← REVOKED
apply(G, GrantExpiry(id, _))           = G with g.state ← EXPIRED where g.id = id
apply(G, ScopeModification(id, _, s, _)) = G with g.scope ← s where g.id = id
apply(G, StateSnapshot(h, _))          = G   -- snapshot is evidence, not state mutation
```

### Formal Definition

```
ReplayVerifiability(chain) ⟺
    ∀ t ∈ T:
        let G_t = state of chain at time t (from live system)
        let G_t' = replay(EventLog[0..t])
        in G_t = G_t'
```

### Divergence Detection

```
Divergence(t) ⟺ ¬(state(chain, t) = replay(EventLog[0..t]))
```

A divergence at time *t* indicates a state mutation that was not recorded in the event log. This is a chain integrity violation:

```
Divergence(t) → ¬ReplayVerifiability(chain) → ¬ChainIntegrity(chain)
```

Divergence detection should be performed:
1. Continuously, by maintaining a live replay hash and comparing against the state store hash.
2. Periodically, by full replay from genesis.
3. On demand, by auditors querying the system.

### Snapshot Integrity

If `StateSnapshot` events are used to optimise replay from a checkpoint:

```
ValidSnapshot(s) ⟺
    s.graph_hash = hash(replay(EventLog[0..s.timestamp]))
```

A snapshot is valid only if it was generated from a verified full replay, not from the live state store. Using the live state store to generate a snapshot encodes any existing divergence into the snapshot.

---

## Composability Theorem

**Theorem (Chain Integrity Composability):**
If two chains *C_1* and *C_2* share a grant *G* (i.e., *G* ∈ *C_1* ∩ *C_2*), and both chains are individually chain-integral, then the merged derivation graph containing both chains remains chain-integral if and only if revocation propagation is evaluated over the full derivation graph, not over individual chains.

**Proof sketch:**
Chain integrity of *C_1* guarantees `ScopeContainment(C_1)`, `CausalTraceability(C_1)`, `RevocationPropagation(C_1)`, `ReplayVerifiability(C_1)`. Similarly for *C_2*. The only condition that requires cross-chain evaluation is `RevocationPropagation`: revoking *G* must propagate to all descendants in `Derived(G)`, which spans both *C_1* and *C_2*. If revocation is evaluated per-chain, revocation of *G* in *C_1* would not propagate to *G*'s descendants in *C_2*. Therefore, revocation must be evaluated over the full `DerivationGraph`, not per-chain. ∎

**Corollary:** In any system where a single grant may be a parent to grants across multiple independently managed chains, the revocation mechanism must maintain and query a global derivation graph.

---

## Minimal Implementation Checklist

A system satisfies the formal specification if and only if it implements:

- [ ] `Grant` object with all seven fields, enforcing well-formedness at creation
- [ ] `DelegationChain` as a first-class data structure with explicit parent references
- [ ] `DerivationGraph` as a persistent, queryable, append-only graph
- [ ] `issue(G)` with scope containment check before registration
- [ ] `revoke(G)` as an atomic operation over `Derived(G) ∪ {G}`
- [ ] `EventLog` as append-only, with all four event types recorded
- [ ] `replay(EventLog[0..t])` function producing identical state to live system at *t*
- [ ] Divergence detection running continuously or periodically
- [ ] Orphan detection on every grant access

---

*AMO Research Series — Formal Specification*
*Ricardo Rubio Albacete, 2025*
ENDOFFILE_CHAIN_INTEGRITY_REPO

cat > 'adr/ADR-001-paper-scope.md' << 'ENDOFFILE_CHAIN_INTEGRITY_REPO'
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
ENDOFFILE_CHAIN_INTEGRITY_REPO

cat > 'references/implementation-evidence.md' << 'ENDOFFILE_CHAIN_INTEGRITY_REPO'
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
ENDOFFILE_CHAIN_INTEGRITY_REPO

cat > 'diagrams/chain-integrity-model.svg' << 'ENDOFFILE_CHAIN_INTEGRITY_REPO'
<!--
  DIAGRAM: chain-integrity-model.svg
  TITLE: Authority Chain Structure — Chain Integrity Model
  PURPOSE: Show the structural anatomy of a chain-integral derivation graph,
           with scope containment represented visually as nested sets,
           causal links as arrows with grant metadata annotations,
           and lifecycle state as node colour coding.
  RENDERING: SVG, 900×600 viewBox
-->
<svg viewBox="0 0 900 600" xmlns="http://www.w3.org/2000/svg" font-family="monospace, sans-serif">

  <!-- Background -->
  <rect width="900" height="600" fill="#0d1117"/>

  <!-- Title -->
  <text x="450" y="36" text-anchor="middle" fill="#e6edf3" font-size="15" font-weight="bold">Chain Integrity Model — Authority Chain Structure</text>
  <text x="450" y="56" text-anchor="middle" fill="#8b949e" font-size="11">Scope nesting · Causal links · Lifecycle state</text>

  <!-- SCOPE CONTAINMENT nested rings (background visual) -->
  <!-- Root scope — outermost -->
  <ellipse cx="450" cy="330" rx="390" ry="200" fill="none" stroke="#1f6feb" stroke-width="1" stroke-dasharray="6,4" opacity="0.4"/>
  <text x="75" y="175" fill="#1f6feb" font-size="10" opacity="0.7">scope(G_root)</text>

  <!-- Orchestrator scope -->
  <ellipse cx="450" cy="350" rx="290" ry="145" fill="none" stroke="#388bfd" stroke-width="1" stroke-dasharray="4,4" opacity="0.4"/>
  <text x="172" y="222" fill="#388bfd" font-size="10" opacity="0.7">scope(G_orch) ⊆ scope(G_root)</text>

  <!-- SubAgent scope -->
  <ellipse cx="450" cy="380" rx="175" ry="85" fill="none" stroke="#58a6ff" stroke-width="1" stroke-dasharray="3,3" opacity="0.4"/>
  <text x="283" y="303" fill="#58a6ff" font-size="10" opacity="0.7">scope(G_sub) ⊆ scope(G_orch)</text>

  <!-- NODES -->
  <!-- Root Grant -->
  <rect x="375" y="88" width="150" height="72" rx="6" fill="#161b22" stroke="#3fb950" stroke-width="2"/>
  <text x="450" y="111" text-anchor="middle" fill="#3fb950" font-size="12" font-weight="bold">ROOT GRANT</text>
  <text x="450" y="129" text-anchor="middle" fill="#8b949e" font-size="10">id: G_root</text>
  <text x="450" y="145" text-anchor="middle" fill="#8b949e" font-size="10">delegated_from: ROOT</text>
  <text x="450" y="158" text-anchor="middle" fill="#3fb950" font-size="9">● ACTIVE</text>

  <!-- Orchestrator Grant -->
  <rect x="135" y="238" width="150" height="80" rx="6" fill="#161b22" stroke="#388bfd" stroke-width="2"/>
  <text x="210" y="259" text-anchor="middle" fill="#388bfd" font-size="12" font-weight="bold">ORCHESTRATOR</text>
  <text x="210" y="275" text-anchor="middle" fill="#8b949e" font-size="10">id: G_orch</text>
  <text x="210" y="289" text-anchor="middle" fill="#8b949e" font-size="10">from: G_root</text>
  <text x="210" y="305" text-anchor="middle" fill="#3fb950" font-size="9">● ACTIVE</text>

  <!-- SubAgent Grant -->
  <rect x="375" y="238" width="150" height="80" rx="6" fill="#161b22" stroke="#388bfd" stroke-width="2"/>
  <text x="450" y="259" text-anchor="middle" fill="#388bfd" font-size="12" font-weight="bold">SUB-AGENT</text>
  <text x="450" y="275" text-anchor="middle" fill="#8b949e" font-size="10">id: G_sub</text>
  <text x="450" y="289" text-anchor="middle" fill="#8b949e" font-size="10">from: G_orch</text>
  <text x="450" y="305" text-anchor="middle" fill="#3fb950" font-size="9">● ACTIVE</text>

  <!-- Tool Grant (Terminal) -->
  <rect x="375" y="400" width="150" height="80" rx="6" fill="#161b22" stroke="#58a6ff" stroke-width="2"/>
  <text x="450" y="421" text-anchor="middle" fill="#58a6ff" font-size="12" font-weight="bold">TOOL GRANT</text>
  <text x="450" y="437" text-anchor="middle" fill="#8b949e" font-size="10">id: G_tool</text>
  <text x="450" y="451" text-anchor="middle" fill="#8b949e" font-size="10">from: G_sub</text>
  <text x="450" y="467" text-anchor="middle" fill="#3fb950" font-size="9">● ACTIVE</text>

  <!-- Revoked Grant (sibling) -->
  <rect x="615" y="238" width="150" height="80" rx="6" fill="#161b22" stroke="#da3633" stroke-width="2" stroke-dasharray="5,3"/>
  <text x="690" y="259" text-anchor="middle" fill="#da3633" font-size="12" font-weight="bold">REVOKED</text>
  <text x="690" y="275" text-anchor="middle" fill="#8b949e" font-size="10">id: G_rev</text>
  <text x="690" y="289" text-anchor="middle" fill="#8b949e" font-size="10">from: G_root</text>
  <text x="690" y="305" text-anchor="middle" fill="#da3633" font-size="9">✕ REVOKED</text>

  <!-- DERIVATION ARROWS -->
  <!-- Root → Orchestrator -->
  <line x1="410" y1="160" x2="260" y2="238" stroke="#3fb950" stroke-width="1.5" marker-end="url(#arrowGreen)"/>
  <text x="310" y="195" fill="#3fb950" font-size="9" transform="rotate(-25, 310, 195)">derive</text>

  <!-- Root → SubAgent -->
  <line x1="450" y1="160" x2="450" y2="238" stroke="#3fb950" stroke-width="1.5" marker-end="url(#arrowGreen)"/>
  <text x="456" y="202" fill="#3fb950" font-size="9">derive</text>

  <!-- Root → Revoked -->
  <line x1="490" y1="160" x2="640" y2="238" stroke="#da3633" stroke-width="1.5" stroke-dasharray="4,2" marker-end="url(#arrowRed)"/>
  <text x="578" y="195" fill="#da3633" font-size="9" transform="rotate(25, 578, 195)">derive</text>

  <!-- SubAgent → Tool -->
  <line x1="450" y1="318" x2="450" y2="400" stroke="#388bfd" stroke-width="1.5" marker-end="url(#arrowBlue)"/>
  <text x="456" y="362" fill="#388bfd" font-size="9">derive</text>

  <!-- CAUSAL TRACE annotations -->
  <text x="20" y="510" fill="#8b949e" font-size="10">CausalTrace(G_tool) = {G_sub, G_orch, G_root}</text>
  <text x="20" y="528" fill="#8b949e" font-size="10">Derived(G_root) = {G_orch, G_sub, G_tool, G_rev}</text>
  <text x="20" y="546" fill="#da3633" font-size="10">revoke(G_root) → all descendants REVOKED atomically</text>

  <!-- LEGEND -->
  <rect x="650" y="380" width="230" height="130" rx="4" fill="#161b22" stroke="#30363d" stroke-width="1"/>
  <text x="765" y="400" text-anchor="middle" fill="#e6edf3" font-size="11" font-weight="bold">Legend</text>
  <rect x="662" y="412" width="12" height="12" fill="none" stroke="#3fb950" stroke-width="2"/>
  <text x="682" y="423" fill="#e6edf3" font-size="10">Root / Active grant</text>
  <rect x="662" y="430" width="12" height="12" fill="none" stroke="#388bfd" stroke-width="2"/>
  <text x="682" y="441" fill="#e6edf3" font-size="10">Derived active grant</text>
  <rect x="662" y="448" width="12" height="12" fill="none" stroke="#da3633" stroke-width="2" stroke-dasharray="4,2"/>
  <text x="682" y="459" fill="#e6edf3" font-size="10">Revoked grant</text>
  <line x1="662" y1="472" x2="674" y2="472" stroke="#3fb950" stroke-width="1.5" marker-end="url(#arrowGreen)"/>
  <text x="682" y="476" fill="#e6edf3" font-size="10">Derivation edge</text>
  <ellipse cx="668" cy="494" rx="6" ry="4" fill="none" stroke="#1f6feb" stroke-width="1" stroke-dasharray="3,2" opacity="0.8"/>
  <text x="682" y="498" fill="#e6edf3" font-size="10">Scope boundary</text>

  <!-- Arrow markers -->
  <defs>
    <marker id="arrowGreen" markerWidth="8" markerHeight="8" refX="6" refY="3" orient="auto">
      <path d="M0,0 L0,6 L8,3 z" fill="#3fb950"/>
    </marker>
    <marker id="arrowBlue" markerWidth="8" markerHeight="8" refX="6" refY="3" orient="auto">
      <path d="M0,0 L0,6 L8,3 z" fill="#388bfd"/>
    </marker>
    <marker id="arrowRed" markerWidth="8" markerHeight="8" refX="6" refY="3" orient="auto">
      <path d="M0,0 L0,6 L8,3 z" fill="#da3633"/>
    </marker>
  </defs>
</svg>
ENDOFFILE_CHAIN_INTEGRITY_REPO

cat > 'diagrams/derivation-vs-transfer.svg' << 'ENDOFFILE_CHAIN_INTEGRITY_REPO'
<!--
  DIAGRAM: derivation-vs-transfer.svg
  TITLE: Derivation vs. Transfer — The Structural Distinction
  PURPOSE: Side-by-side comparison of transfer-based (left) and derivation-based (right)
           authority models, illustrating what revocation achieves in each model.
  RENDERING: SVG, 900×500 viewBox
-->
<svg viewBox="0 0 900 500" xmlns="http://www.w3.org/2000/svg" font-family="monospace, sans-serif">

  <!-- Background -->
  <rect width="900" height="500" fill="#0d1117"/>

  <!-- Title -->
  <text x="450" y="34" text-anchor="middle" fill="#e6edf3" font-size="15" font-weight="bold">Derivation vs. Transfer — Structural Distinction</text>

  <!-- Divider -->
  <line x1="450" y1="50" x2="450" y2="480" stroke="#30363d" stroke-width="1" stroke-dasharray="4,4"/>

  <!-- === LEFT PANEL: TRANSFER MODEL === -->
  <text x="225" y="70" text-anchor="middle" fill="#da3633" font-size="13" font-weight="bold">TRANSFER MODEL</text>
  <text x="225" y="88" text-anchor="middle" fill="#8b949e" font-size="10">Authority moves. P loses what Q gains.</text>

  <!-- P (before transfer) -->
  <rect x="155" y="110" width="140" height="56" rx="6" fill="#161b22" stroke="#da3633" stroke-width="2"/>
  <text x="225" y="133" text-anchor="middle" fill="#da3633" font-size="12" font-weight="bold">P</text>
  <text x="225" y="150" text-anchor="middle" fill="#8b949e" font-size="10">scope: {A, B, C}</text>
  <text x="225" y="163" text-anchor="middle" fill="#3fb950" font-size="9">● ACTIVE</text>

  <!-- Transfer arrow -->
  <line x1="225" y1="166" x2="225" y2="210" stroke="#da3633" stroke-width="2" marker-end="url(#arrowTransfer)"/>
  <text x="234" y="193" fill="#da3633" font-size="10">transfer</text>

  <!-- Q (after transfer) -->
  <rect x="155" y="210" width="140" height="56" rx="6" fill="#161b22" stroke="#da3633" stroke-width="2"/>
  <text x="225" y="233" text-anchor="middle" fill="#da3633" font-size="12" font-weight="bold">Q</text>
  <text x="225" y="250" text-anchor="middle" fill="#8b949e" font-size="10">scope: {A, B, C}</text>
  <text x="225" y="263" text-anchor="middle" fill="#3fb950" font-size="9">● ACTIVE (independent)</text>

  <!-- P state after transfer -->
  <rect x="155" y="110" width="140" height="56" rx="6" fill="none" stroke="#30363d" stroke-width="1" stroke-dasharray="3,3"/>
  <text x="60" y="143" fill="#8b949e" font-size="9">P's scope →</text>
  <text x="60" y="155" fill="#da3633" font-size="9">∅ (transferred)</text>

  <!-- Revoke P — no effect on Q -->
  <rect x="80" y="285" width="290" height="56" rx="4" fill="#1c1c1c" stroke="#30363d" stroke-width="1"/>
  <text x="225" y="308" text-anchor="middle" fill="#da3633" font-size="11" font-weight="bold">revoke(P)</text>
  <text x="225" y="325" text-anchor="middle" fill="#8b949e" font-size="10">Q.state = ACTIVE  ← unchanged</text>
  <text x="225" y="340" text-anchor="middle" fill="#da3633" font-size="10">Cascade revocation: IMPOSSIBLE</text>

  <!-- Problem callout -->
  <rect x="80" y="355" width="290" height="75" rx="4" fill="#200c0c" stroke="#da3633" stroke-width="1"/>
  <text x="225" y="376" text-anchor="middle" fill="#da3633" font-size="11" font-weight="bold">⚠ Authority Ambiguity</text>
  <text x="225" y="394" text-anchor="middle" fill="#8b949e" font-size="10">Q holds authority with no</text>
  <text x="225" y="410" text-anchor="middle" fill="#8b949e" font-size="10">traceable relationship to P.</text>
  <text x="225" y="426" text-anchor="middle" fill="#da3633" font-size="10">ChainIntegrity = FALSE</text>

  <!-- === RIGHT PANEL: DERIVATION MODEL === -->
  <text x="675" y="70" text-anchor="middle" fill="#3fb950" font-size="13" font-weight="bold">DERIVATION MODEL</text>
  <text x="675" y="88" text-anchor="middle" fill="#8b949e" font-size="10">Authority scoped and derived. P retains; Q receives subset.</text>

  <!-- P (issuer) -->
  <rect x="605" y="110" width="140" height="56" rx="6" fill="#161b22" stroke="#3fb950" stroke-width="2"/>
  <text x="675" y="133" text-anchor="middle" fill="#3fb950" font-size="12" font-weight="bold">P (issuer)</text>
  <text x="675" y="150" text-anchor="middle" fill="#8b949e" font-size="10">scope: {A, B, C}</text>
  <text x="675" y="163" text-anchor="middle" fill="#3fb950" font-size="9">● ACTIVE  (retains scope)</text>

  <!-- Derive arrow -->
  <line x1="675" y1="166" x2="675" y2="210" stroke="#3fb950" stroke-width="2" marker-end="url(#arrowDerive)"/>
  <text x="684" y="193" fill="#3fb950" font-size="10">derive</text>

  <!-- Q (derived) -->
  <rect x="605" y="210" width="140" height="56" rx="6" fill="#161b22" stroke="#388bfd" stroke-width="2"/>
  <text x="675" y="233" text-anchor="middle" fill="#388bfd" font-size="12" font-weight="bold">Q (derived)</text>
  <text x="675" y="250" text-anchor="middle" fill="#8b949e" font-size="10">scope: {A, B}  ⊆ P.scope</text>
  <text x="675" y="263" text-anchor="middle" fill="#8b949e" font-size="9">delegated_from: P.id</text>

  <!-- Revoke P — propagates to Q -->
  <rect x="530" y="285" width="290" height="56" rx="4" fill="#1c1c1c" stroke="#30363d" stroke-width="1"/>
  <text x="675" y="308" text-anchor="middle" fill="#3fb950" font-size="11" font-weight="bold">revoke(P)</text>
  <text x="675" y="325" text-anchor="middle" fill="#da3633" font-size="10">Q.state ← REVOKED  (structural cascade)</text>
  <text x="675" y="340" text-anchor="middle" fill="#3fb950" font-size="10">Cascade revocation: GUARANTEED</text>

  <!-- Result callout -->
  <rect x="530" y="355" width="290" height="75" rx="4" fill="#0c1f0c" stroke="#3fb950" stroke-width="1"/>
  <text x="675" y="376" text-anchor="middle" fill="#3fb950" font-size="11" font-weight="bold">✓ Chain Integrity Preserved</text>
  <text x="675" y="394" text-anchor="middle" fill="#8b949e" font-size="10">Q's authority is structurally</text>
  <text x="675" y="410" text-anchor="middle" fill="#8b949e" font-size="10">dependent on P's authority.</text>
  <text x="675" y="426" text-anchor="middle" fill="#3fb950" font-size="10">ChainIntegrity = TRUE</text>

  <!-- Scope arrow (right panel) showing nesting -->
  <line x1="760" y1="238" x2="800" y2="238" stroke="#8b949e" stroke-width="1"/>
  <text x="808" y="232" fill="#8b949e" font-size="9">{A,B} ⊆ {A,B,C}</text>
  <text x="808" y="244" fill="#3fb950" font-size="9">ScopeContainment ✓</text>

  <!-- Arrow markers -->
  <defs>
    <marker id="arrowTransfer" markerWidth="8" markerHeight="8" refX="6" refY="3" orient="auto">
      <path d="M0,0 L0,6 L8,3 z" fill="#da3633"/>
    </marker>
    <marker id="arrowDerive" markerWidth="8" markerHeight="8" refX="6" refY="3" orient="auto">
      <path d="M0,0 L0,6 L8,3 z" fill="#3fb950"/>
    </marker>
  </defs>
</svg>
ENDOFFILE_CHAIN_INTEGRITY_REPO

cat > 'diagrams/cascade-revocation.svg' << 'ENDOFFILE_CHAIN_INTEGRITY_REPO'
<!--
  DIAGRAM: cascade-revocation.svg
  TITLE: Cascade Revocation — Propagation Model
  PURPOSE: Show a five-node derivation tree before and after cascade revocation,
           with event log entries, atomicity boundary, and the depth-unbounded
           propagation requirement.
  RENDERING: SVG, 900×560 viewBox
-->
<svg viewBox="0 0 900 560" xmlns="http://www.w3.org/2000/svg" font-family="monospace, sans-serif">

  <!-- Background -->
  <rect width="900" height="560" fill="#0d1117"/>

  <!-- Title -->
  <text x="450" y="34" text-anchor="middle" fill="#e6edf3" font-size="15" font-weight="bold">Cascade Revocation — Depth-Unbounded Propagation</text>
  <text x="450" y="52" text-anchor="middle" fill="#8b949e" font-size="10">revoke(A) → all of Derived(A) revoked atomically · no time window of inconsistency</text>

  <!-- === BEFORE STATE (left) === -->
  <text x="200" y="80" text-anchor="middle" fill="#e6edf3" font-size="12" font-weight="bold">BEFORE  revoke(A)</text>

  <!-- Root -->
  <rect x="150" y="100" width="100" height="46" rx="5" fill="#161b22" stroke="#3fb950" stroke-width="2"/>
  <text x="200" y="121" text-anchor="middle" fill="#3fb950" font-size="11" font-weight="bold">ROOT</text>
  <text x="200" y="137" text-anchor="middle" fill="#8b949e" font-size="9">G_root · ACTIVE</text>

  <!-- A -->
  <rect x="150" y="180" width="100" height="46" rx="5" fill="#161b22" stroke="#388bfd" stroke-width="2"/>
  <text x="200" y="201" text-anchor="middle" fill="#388bfd" font-size="11" font-weight="bold">A</text>
  <text x="200" y="217" text-anchor="middle" fill="#8b949e" font-size="9">G_A · ACTIVE</text>
  <line x1="200" y1="146" x2="200" y2="180" stroke="#3fb950" stroke-width="1.5" marker-end="url(#arrowG)"/>

  <!-- B -->
  <rect x="70" y="265" width="100" height="46" rx="5" fill="#161b22" stroke="#388bfd" stroke-width="2"/>
  <text x="120" y="286" text-anchor="middle" fill="#388bfd" font-size="11" font-weight="bold">B</text>
  <text x="120" y="302" text-anchor="middle" fill="#8b949e" font-size="9">G_B · ACTIVE</text>
  <line x1="185" y1="226" x2="155" y2="265" stroke="#388bfd" stroke-width="1.5" marker-end="url(#arrowB)"/>

  <!-- C -->
  <rect x="230" y="265" width="100" height="46" rx="5" fill="#161b22" stroke="#388bfd" stroke-width="2"/>
  <text x="280" y="286" text-anchor="middle" fill="#388bfd" font-size="11" font-weight="bold">C</text>
  <text x="280" y="302" text-anchor="middle" fill="#8b949e" font-size="9">G_C · ACTIVE</text>
  <line x1="215" y1="226" x2="255" y2="265" stroke="#388bfd" stroke-width="1.5" marker-end="url(#arrowB)"/>

  <!-- D (child of B) -->
  <rect x="70" y="350" width="100" height="46" rx="5" fill="#161b22" stroke="#58a6ff" stroke-width="2"/>
  <text x="120" y="371" text-anchor="middle" fill="#58a6ff" font-size="11" font-weight="bold">D</text>
  <text x="120" y="387" text-anchor="middle" fill="#8b949e" font-size="9">G_D · ACTIVE</text>
  <line x1="120" y1="311" x2="120" y2="350" stroke="#388bfd" stroke-width="1.5" marker-end="url(#arrowB)"/>

  <!-- Sibling of A (not revoked) -->
  <rect x="320" y="180" width="100" height="46" rx="5" fill="#161b22" stroke="#3fb950" stroke-width="2"/>
  <text x="370" y="201" text-anchor="middle" fill="#3fb950" font-size="11" font-weight="bold">A2</text>
  <text x="370" y="217" text-anchor="middle" fill="#8b949e" font-size="9">G_A2 · ACTIVE</text>
  <line x1="230" y1="128" x2="350" y2="180" stroke="#3fb950" stroke-width="1" stroke-dasharray="3,2" marker-end="url(#arrowG)"/>
  <text x="305" y="156" fill="#8b949e" font-size="8">sibling (not affected)</text>

  <!-- === REVOCATION TRIGGER === -->
  <rect x="148" y="178" width="104" height="50" rx="5" fill="#200c0c" stroke="#da3633" stroke-width="2" opacity="0.5"/>
  <text x="200" y="460" text-anchor="middle" fill="#da3633" font-size="12" font-weight="bold">▶ revoke(A) called</text>
  <text x="200" y="478" text-anchor="middle" fill="#8b949e" font-size="10">Derived(A) = {B, C, D}</text>
  <text x="200" y="494" text-anchor="middle" fill="#8b949e" font-size="10">Atomic: all → REVOKED</text>

  <!-- Propagation arrows down -->
  <line x1="200" y1="226" x2="120" y2="265" stroke="#da3633" stroke-width="2" stroke-dasharray="5,2" marker-end="url(#arrowR)"/>
  <line x1="200" y1="226" x2="280" y2="265" stroke="#da3633" stroke-width="2" stroke-dasharray="5,2" marker-end="url(#arrowR)"/>
  <line x1="120" y1="311" x2="120" y2="350" stroke="#da3633" stroke-width="2" stroke-dasharray="5,2" marker-end="url(#arrowR)"/>

  <!-- Atomicity boundary box -->
  <rect x="58" y="168" width="280" height="240" rx="6" fill="none" stroke="#da3633" stroke-width="1.5" stroke-dasharray="8,4" opacity="0.6"/>
  <text x="200" y="420" text-anchor="middle" fill="#da3633" font-size="9" opacity="0.8">atomic revocation boundary</text>

  <!-- === AFTER STATE (right) === -->
  <text x="680" y="80" text-anchor="middle" fill="#e6edf3" font-size="12" font-weight="bold">AFTER  revoke(A)</text>

  <!-- Root (still active) -->
  <rect x="630" y="100" width="100" height="46" rx="5" fill="#161b22" stroke="#3fb950" stroke-width="2"/>
  <text x="680" y="121" text-anchor="middle" fill="#3fb950" font-size="11" font-weight="bold">ROOT</text>
  <text x="680" y="137" text-anchor="middle" fill="#8b949e" font-size="9">G_root · ACTIVE</text>

  <!-- A2 still active -->
  <rect x="760" y="180" width="100" height="46" rx="5" fill="#161b22" stroke="#3fb950" stroke-width="2"/>
  <text x="810" y="201" text-anchor="middle" fill="#3fb950" font-size="11" font-weight="bold">A2</text>
  <text x="810" y="217" text-anchor="middle" fill="#8b949e" font-size="9">G_A2 · ACTIVE</text>
  <line x1="710" y1="128" x2="785" y2="180" stroke="#3fb950" stroke-width="1" marker-end="url(#arrowG)"/>

  <!-- A REVOKED -->
  <rect x="630" y="180" width="100" height="46" rx="5" fill="#200c0c" stroke="#da3633" stroke-width="2" stroke-dasharray="4,2"/>
  <text x="680" y="201" text-anchor="middle" fill="#da3633" font-size="11" font-weight="bold">A ✕</text>
  <text x="680" y="217" text-anchor="middle" fill="#da3633" font-size="9">G_A · REVOKED</text>
  <line x1="680" y1="146" x2="680" y2="180" stroke="#da3633" stroke-width="1.5" stroke-dasharray="3,2" marker-end="url(#arrowR)"/>

  <!-- B REVOKED -->
  <rect x="550" y="265" width="100" height="46" rx="5" fill="#200c0c" stroke="#da3633" stroke-width="2" stroke-dasharray="4,2"/>
  <text x="600" y="286" text-anchor="middle" fill="#da3633" font-size="11" font-weight="bold">B ✕</text>
  <text x="600" y="302" text-anchor="middle" fill="#da3633" font-size="9">G_B · REVOKED</text>
  <line x1="665" y1="226" x2="635" y2="265" stroke="#da3633" stroke-width="1.5" stroke-dasharray="3,2" marker-end="url(#arrowR)"/>

  <!-- C REVOKED -->
  <rect x="710" y="265" width="100" height="46" rx="5" fill="#200c0c" stroke="#da3633" stroke-width="2" stroke-dasharray="4,2"/>
  <text x="760" y="286" text-anchor="middle" fill="#da3633" font-size="11" font-weight="bold">C ✕</text>
  <text x="760" y="302" text-anchor="middle" fill="#da3633" font-size="9">G_C · REVOKED</text>
  <line x1="695" y1="226" x2="745" y2="265" stroke="#da3633" stroke-width="1.5" stroke-dasharray="3,2" marker-end="url(#arrowR)"/>

  <!-- D REVOKED -->
  <rect x="550" y="350" width="100" height="46" rx="5" fill="#200c0c" stroke="#da3633" stroke-width="2" stroke-dasharray="4,2"/>
  <text x="600" y="371" text-anchor="middle" fill="#da3633" font-size="11" font-weight="bold">D ✕</text>
  <text x="600" y="387" text-anchor="middle" fill="#da3633" font-size="9">G_D · REVOKED</text>
  <line x1="600" y1="311" x2="600" y2="350" stroke="#da3633" stroke-width="1.5" stroke-dasharray="3,2" marker-end="url(#arrowR)"/>

  <!-- After summary -->
  <text x="680" y="460" text-anchor="middle" fill="#3fb950" font-size="11">A2 unaffected (not in Derived(A))</text>
  <text x="680" y="478" text-anchor="middle" fill="#da3633" font-size="11">A, B, C, D — all REVOKED</text>
  <text x="680" y="496" text-anchor="middle" fill="#3fb950" font-size="11">RevocationPropagation ✓</text>

  <!-- Arrow markers -->
  <defs>
    <marker id="arrowG" markerWidth="7" markerHeight="7" refX="5" refY="3" orient="auto">
      <path d="M0,0 L0,6 L7,3 z" fill="#3fb950"/>
    </marker>
    <marker id="arrowB" markerWidth="7" markerHeight="7" refX="5" refY="3" orient="auto">
      <path d="M0,0 L0,6 L7,3 z" fill="#388bfd"/>
    </marker>
    <marker id="arrowR" markerWidth="7" markerHeight="7" refX="5" refY="3" orient="auto">
      <path d="M0,0 L0,6 L7,3 z" fill="#da3633"/>
    </marker>
  </defs>
</svg>
ENDOFFILE_CHAIN_INTEGRITY_REPO

echo ""
echo "All files created:"
find . -type f | sort
echo ""
echo "Next: git add . && git commit -m \"feat: initial scaffold\" && git push -u origin main"
