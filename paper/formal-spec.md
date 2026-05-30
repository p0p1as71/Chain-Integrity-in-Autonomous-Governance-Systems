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
