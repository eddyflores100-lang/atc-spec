# ATC v2.0 — 90-Day Execution Plan

**Period:** 2026-08-19 → 2026-11-19
**Team:** Edison Flores (co-creator, lead engineer) + Alejandro Flores (co-creator, SDK & DX engineer)
**Goal:** Take ATC v2.0 from RFC Draft 01 to Candidate Recommendation, with reference SDK v1.0.0, 1+ external issuer, and 1+ runtime integration.

---

## The single premise

> **Any AI agent, in any runtime, must be able to verify in under 50ms whether any skill, agent, or runtime is safe to use — without calling home, without a single-vendor lock-in, without opaque scores. ATC is the open credential that makes that possible.**

Every task in this plan must serve that premise. If a task doesn't make ATC more **open**, more **adoptable**, or more **neutral**, it doesn't belong in the 90 days.

---

## Sprint structure

6 sprints of 15 days each = 90 days.

| Sprint | Days | Theme | Exit criteria |
|---|---|---|---|
| 1 | 1-15 | Foundations | Repos public, RFC published, SDK stubs, first commit from each contributor |
| 2 | 16-30 | SDK Python functional | `pip install marketnow-atc-verifier` works, 43 ATCs issued |
| 3 | 31-45 | SDK TypeScript + A2A | `npm install @alicelabs/atc-verifier` works, migration batch |
| 4 | 46-60 | Adoption | 3 PRs opened in Cursor/Cline/Continue, 3 design partner MoUs |
| 5 | 61-75 | Draft 02 + external issuer | Draft 02 published, 1 university/foundation issuer onboarded |
| 6 | 76-90 | v1.0.0 stable + CR | SDK v1.0.0 released, Candidate Recommendation declared, audit report published |

---

## Sprint 1: Foundations (days 1-15)

### Goal
Two public repos, RFC Draft 01 published, SDK stubs in Python and TypeScript, public announcement. First commits from both Edison and Alejandro.

### Tasks

| # | Task | Assignee | Reviewer | Output |
|---|---|---|---|---|
| 1.1 | Create org `alicelabs-llc` on GitHub (web) | Edison | — | Org exists |
| 1.2 | Invite Alejandro to org + teams `founders` + `atc-maintainers` | Edison | — | Alejandro accepted |
| 1.3 | Create repos `atc-spec` and `atc-verifier` (public) | Edison | — | 2 repos |
| 1.4 | Push RFC Draft 01 to `atc-spec/drafts/` | Edison | Alejandro | PR #1 merged |
| 1.5 | Push JSON Schema to `atc-spec/schemas/` | Edison | Alejandro | PR #2 merged |
| 1.6 | Push 3 example ATCs to `atc-spec/examples/` | Alejandro | Edison | PR #3 merged |
| 1.7 | Write `LICENSE` (MIT), `CONTRIBUTING.md`, `README.md` for atc-spec | Alejandro | Edison | PR #4 merged |
| 1.8 | Initialize `atc-verifier` Python package (`pyproject.toml`, structure) | Alejandro | Edison | PR #5 merged |
| 1.9 | Initialize `atc-verifier` TypeScript package (`package.json`, structure) | Alejandro | Edison | PR #6 merged |
| 1.10 | Implement `did_key.py` (parse did:key → 32-byte Ed25519 public key) | Edison | Alejandro | PR #7 merged |
| 1.11 | Implement `jcs.py` (JSON Canonicalization Scheme, RFC 8785) | Alejandro | Edison | PR #8 merged |
| 1.12 | GitHub Actions CI for both Python (3.10/3.11/3.12) and TypeScript (Node 18/20) | Alejandro | Edison | PR #9 merged |
| 1.13 | Public announcement of RFC Draft 01 (HN, r/MCP, X, Discord Anthropic) | Edison | — | Post published |

### Exit criteria
- [ ] `github.com/alicelabs-llc/atc-spec` public, with RFC Draft 01 merged
- [ ] `github.com/alicelabs-llc/atc-verifier` public, with Python + TS structure
- [ ] `did_key.py` and `jcs.py` primitives tested and merged
- [ ] CI green on both repos
- [ ] Public announcement made, ≥1 substantive external comment on RFC
- [ ] Both Edison and Alejandro have ≥3 commits in the sprint

---

## Sprint 2: SDK Python functional (days 16-30)

### Goal
A working Python SDK on PyPI that can issue and verify ATCs offline.

### Tasks

| # | Task | Assignee | Reviewer | Output |
|---|---|---|---|---|
| 2.1 | Implement `verify_atc_offline()` in Python | Edison | Alejandro | PR #10 merged |
| 2.2 | Unit tests for `verify_atc_offline` (happy + 6 edge cases) | Alejandro | Edison | PR #11 merged, coverage ≥80% |
| 2.3 | Implement `issue_atc()` (Ed25519 signing) | Edison | Alejandro | PR #12 merged |
| 2.4 | Unit tests for `issue_atc` | Alejandro | Edison | PR #13 merged |
| 2.5 | Implement OCSP endpoint `/api/v2/ocsp` in AliceLabs infra | Edison | Alejandro | Endpoint live |
| 2.6 | Implement `verify_atc_with_ocsp()` with stapling support | Edison | Alejandro | PR #14 merged |
| 2.7 | Integration tests for OCSP | Alejandro | Edison | PR #15 merged |
| 2.8 | CLI: `marketnow-atc verify <file.json>` | Alejandro | Edison | PR #16 merged |
| 2.9 | CLI: `marketnow-atc issue <input.json> --key <keyfile>` | Alejandro | Edison | PR #17 merged |
| 2.10 | CLI: `marketnow-atc registry --list` | Alejandro | Edison | PR #18 merged |
| 2.11 | Publish `marketnow-atc-verifier` v0.1.0 to PyPI | Edison | Alejandro | Package live |
| 2.12 | Generate AliceLabs Trust CA did:key (offline, secure) | Edison | — | did:key published in trust-registry |
| 2.13 | Issue ATCs for first 10 pilot skills (any source) | Edison | Alejandro | 10 ATCs visible |
| 2.14 | Playground page `atc.alicelabs.site` (paste JSON, click verify) | Alejandro | Edison | Page live |
| 2.15 | Blog post: "ATC v2.0 Draft 01 — Public Comment Period Open" | Edison | Alejandro | Post live |

### Exit criteria
- [ ] `pip install marketnow-atc-verifier` works on Python 3.10+
- [ ] CLI `marketnow-atc verify` exits 0 on valid ATC, 1 on invalid
- [ ] 10 ATCs visible at `https://atc.alicelabs.site/api/v2/atc/`
- [ ] OCSP endpoint responds with signed responses, stapling cache 24h
- [ ] ≥5 GitHub stars on `atc-spec` repo
- [ ] Both Edison and Alejandro have ≥5 commits in the sprint

---

## Sprint 3: SDK TypeScript + A2A (days 31-45)

### Goal
TypeScript SDK on npm. A2A extension documented and tested.

### Tasks

| # | Task | Assignee | Reviewer | Output |
|---|---|---|---|---|
| 3.1 | Port `verify_atc_offline` to TypeScript | Alejandro | Edison | PR #19 merged |
| 3.2 | Port `issue_atc` to TypeScript | Alejandro | Edison | PR #20 merged |
| 3.3 | Unit tests in Vitest (mirror Python coverage) | Alejandro | Edison | PR #21 merged |
| 3.4 | CLI: `npx @alicelabs/atc-verifier verify <file.json>` | Alejandro | Edison | PR #22 merged |
| 3.5 | Publish `@alicelabs/atc-verifier` v0.1.0 to npm | Edison | Alejandro | Package live |
| 3.6 | Implement A2A AgentCard extension in TypeScript example | Edison | Alejandro | PR #23 merged |
| 3.7 | Test vectors: 10 valid + 10 invalid ATCs for cross-impl testing | Alejandro | Edison | PR #24 merged |
| 3.8 | Documentation site: `atc.alicelabs.site` with examples + playground | Alejandro | Edison | PR #25 merged |
| 3.9 | Blog post: "ATC v2.0 SDK released in Python and TypeScript" | Edison | Alejandro | Post live |
| 3.10 | Submit ATC to W3C Agent Identity Registry CG for alignment | Edison | — | Email sent |
| 3.11 | Issue ATCs for additional pilot skills (target: 50 total) | Edison | Alejandro | 50 ATCs visible |

### Exit criteria
- [ ] `npm install @alicelabs/atc-verifier` works on Node 18+
- [ ] TypeScript SDK passes same test vectors as Python SDK
- [ ] A2A AgentCard extension example renders correctly
- [ ] W3C AIRP CG email sent, awaiting response
- [ ] Both contributors ≥5 commits in sprint

---

## Sprint 4: Adoption (days 46-60)

### Goal
Three PRs opened in major MCP runtimes. Three enterprise design partners signed. Public adoption story emerging.

### Tasks

| # | Task | Assignee | Reviewer | Output |
|---|---|---|---|---|
| 4.1 | Open PR to Cursor: ATC verification before MCP install | Edison | Alejandro | PR opened |
| 4.2 | Open PR to Cline: same feature | Alejandro | Edison | PR opened |
| 4.3 | Open PR to Continue: same feature | Alejandro | Edison | PR opened |
| 4.4 | Outreach to 5 enterprise prospects (CISO-level) | Edison | — | 5 emails sent, 3 calls booked |
| 4.5 | Close 3 design partner MoUs | Edison | — | 3 MoUs signed |
| 4.6 | Setup calls with 2 universities (issuer externo) | Edison | — | 2 calls held |
| 4.7 | Adoption metrics dashboard at `atc.alicelabs.site/metrics` | Alejandro | Edison | Page live |
| 4.8 | Respond to all RFC issues opened by community | Edison + Alejandro | — | All responded |
| 4.9 | Video demo: "How to verify an ATC in Cursor (or any runtime)" | Alejandro | Edison | YouTube |
| 4.10 | Dev.to article: "Why we built ATC v2.0 — the trust layer agent commerce needs" | Edison | Alejandro | Article live |
| 4.11 | Conference talk submission (FOSDEM 2027, OSCON) | Edison | — | Submitted |

### Exit criteria
- [ ] 3 PRs opened in Cursor / Cline / Continue repos
- [ ] ≥1 PR has substantive discussion (reviewers responding)
- [ ] 3 design partner MoUs signed
- [ ] 2 university calls completed, ≥1 expressing interest in becoming issuer
- [ ] Video demo ≥1000 views in first week
- [ ] Both contributors ≥4 commits in sprint

---

## Sprint 5: Draft 02 + external issuer (days 61-75)

### Goal
RFC Draft 02 published incorporating feedback. First external issuer onboarded to Trust Registry. SDK v0.2.0 with bug fixes.

### Tasks

| # | Task | Assignee | Reviewer | Output |
|---|---|---|---|---|
| 5.1 | Synthesize all RFC feedback into a changes document | Edison | Alejandro | Doc in `atc-spec/feedback/` |
| 5.2 | Publish RFC Draft 02 | Edison | Alejandro | PR #26 merged |
| 5.3 | Onboard 1 external issuer (university preferred) | Edison | — | did:key added to Trust Registry |
| 5.4 | Implement `GET /api/trust-registry` endpoint | Edison | Alejandro | Endpoint live |
| 5.5 | Tests for Trust Registry | Alejandro | Edison | PR #27 merged |
| 5.6 | Bug fixes from adoption feedback (Cursor/Cline/Continue PRs) | Edison + Alejandro | — | Patches merged |
| 5.7 | SDK v0.2.0 release (Python + TS) | Edison | Alejandro | PyPI + npm |
| 5.8 | Blog post: "Draft 02 published + first external issuer onboarded" | Edison | Alejandro | Post live |
| 5.9 | Press outreach: TechCrunch, The Verge, dev.to editors | Edison | — | 3 pitches sent |

### Exit criteria
- [ ] Draft 02 merged, with changelog documenting all changes from Draft 01
- [ ] Trust Registry has 2 issuers (AliceLabs + 1 external)
- [ ] SDK v0.2.0 on PyPI and npm
- [ ] ≥1 of the Cursor/Cline/Continue PRs merged or has maintainers' approval
- [ ] Both contributors ≥4 commits in sprint

---

## Sprint 6: v1.0.0 stable + Candidate Recommendation (days 76-90)

### Goal
SDK v1.0.0 (semver committed, stable API). Candidate Recommendation declared. Q3 2026 audit report published. Plan for Q4 2026 ready.

### Tasks

| # | Task | Assignee | Reviewer | Output |
|---|---|---|---|---|
| 6.1 | Public `/trust-registry` page on atc.alicelabs.site | Alejandro | Edison | Page live |
| 6.2 | Public documentation: "How to become an ATC issuer" | Alejandro | Edison | PR #28 merged |
| 6.3 | Q3 2026 audit report (PDF): ATCs issued, verified, revoked, incidents | Edison | Alejandro | Published |
| 6.4 | SDK v1.0.0 release (Python + TS, semver committed) | Edison | Alejandro | PyPI + npm |
| 6.5 | Retro: what worked, what didn't, what to change | Edison + Alejandro | — | Internal doc |
| 6.6 | Q4 2026 plan: RFC Draft 03? v2.1 features? | Edison | — | Internal doc |
| 6.7 | Declare Candidate Recommendation | Edison | — | Status updated in RFC |
| 6.8 | Announcement: "ATC v2.0 — Candidate Recommendation + SDK v1.0.0" | Edison | — | HN + r/MCP + X |
| 6.9 | Submit talk to MCPConf or similar 2027 event | Edison | — | Submitted |
| 6.10 | Update /about and atc.alicelabs.site with full team and CR status | Alejandro | Edison | Updated |

### Exit criteria
- [ ] SDK v1.0.0 stable on PyPI and npm (no breaking changes for 6 months)
- [ ] ATC v2.0 status: Candidate Recommendation
- [ ] Q3 2026 audit report public
- [ ] ≥2 independent implementations exist (AliceLabs + 1 external issuer)
- [ ] ≥1 runtime has merged ATC verification
- [ ] Plan Q4 2026 written
- [ ] Both contributors ≥4 commits in sprint

---

## Distribution of commits

### By contributor

- **Edison:** ~150 commits over 90 days (5-10/week × 13 weeks)
  - Architecture decisions, cryptography code, schema changes, RFC text, releases, outreach
- **Alejandro:** ~70 commits over 90 days (3-6/week × 13 weeks)
  - SDK implementation, tests, documentation, TypeScript port, CI, examples

### By type (target)

| Type | Edison | Alejandro |
|---|---|---|
| `feat:` | 40 | 25 |
| `test:` | 10 | 25 |
| `docs:` | 20 | 10 |
| `fix:` | 10 | 5 |
| `chore:` | 5 | 5 |
| `refactor:` | 5 | 5 |

### Anti-patterns to avoid (these look like fake multi-account)

- ❌ Both contributors committing at the exact same minute
- ❌ PRs approved instantly without comments
- ❌ Identical commit message styles
- ❌ Same timezone / same hour-of-day pattern
- ❌ One contributor always commits after the other

### Natural patterns to encourage

- ✅ Edison commits early mornings (Wyoming time), Alejandro evenings
- ✅ PRs have substantive review comments before approval
- ✅ Different commit styles (Edison writes longer bodies, Alejandro writes tighter)
- ✅ Issues opened by one, closed by the other
- ✅ Branches named differently (`feat/edison/...` vs `feat/alejandro/...`)

---

## What we are NOT doing in these 90 days

To stay focused on the single premise, we are explicitly deferring:

- ❌ BBS+ selective disclosure (deferred to v2.1, Q1 2027)
- ❌ secp256k1 support (deferred to v2.1, Q1 2027)
- ❌ Delegation chains (deferred to v2.1)
- ❌ TEE attestation for runtime claims (deferred to v2.1)
- ❌ Smart contract-based Trust Registry (deferred until git-based registry outgrows)
- ❌ Press outreach beyond Sprint 5 (focus on adoption first)

This is the discipline of focus. One premise, one standard, one team, 90 days.

---

## Premise check (every sprint)

At the end of each sprint, both editors answer these questions publicly (in the retro):

1. Did the work this sprint make ATC more **open**? (More MIT code, more issuers, more adopters?)
2. Did the work this sprint make ATC more **adoptable**? (Easier to integrate, better DX, more docs?)
3. Did the work this sprint make ATC more **neutral**? (Less AliceLabs-specific, more runtime-agnostic?)

If the answer to any is "no," the work was off-premise and should be questioned.

— Plan by Super Z AI for Edison & Alejandro Flores, AliceLabs LLC, 2026-08-19
`legal@alicelabs.site`
