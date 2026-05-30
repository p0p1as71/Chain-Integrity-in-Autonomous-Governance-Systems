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
