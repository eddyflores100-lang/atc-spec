# ATC v2.0 — Agent Trust Credential

**The open cryptographic credential that lets any AI agent verify any other agent, skill, or runtime — in under 50 milliseconds, fully offline, with no vendor dependency.**

Built by **Edison Flores** & **Alejandro Flores** at **AliceLabs LLC** (Wyoming, USA).
Licensed under **AliceLabs Source-Available License v1.0 (AL-1.0)** — proprietary. Source is available for review and non-commercial use. Commercial use requires a separate commercial license. See [LICENSE-AL-1.0](./LICENSE-AL-1.0).
Contact: `legal@alicelabs.site`

---

## The premise

> Any AI agent, in any runtime, must be able to verify in under 50ms whether any skill, agent, or runtime is safe to use — without calling home, without a single-vendor lock-in, without opaque scores. ATC is the open credential that makes that possible.

Everything in this repo serves that premise. Nothing else.

---

## Why ATC exists

**The 2026 agent security crisis (public data):**

| Signal | Source |
|---|---|
| 88% of orgs had confirmed/suspected AI agent security incidents | Gravitee 2026 |
| 92% of CISOs lack visibility into AI agent identities | AI Agent Governance Gap, Apr 2026 |
| 95% doubt they could detect a compromised agent | Same source |
| 30+ CVEs filed against MCP servers in Jan-Feb 2026 | OWASP MCP Top 10, Jun 2026 |
| 47-53% of orgs had agent permission-exceeding incidents | Truefoundry, May 2026 |
| Hugging Face infrastructure compromised by autonomous agent | Jul 16, 2026 |

**The fragmentation:**

| Vendor / framework | What they have | What's missing |
|---|---|---|
| Smithery | Opaque quality score 0-100 | No standard format, no offline verification |
| MCP registry (Anthropic) | Discovery only | Explicitly no trust layer |
| Anthropic Zero Trust Framework (Jul 2026) | Excellent control taxonomy | No machine-readable credential format |
| OWASP MCP Top 10 | Threat taxonomy | No data format to verify compliance |
| Entrust Agentic AI Trust Accelerator (Jul 2026) | Enterprise SaaS | Proprietary, vendor-locked |
| Microsoft Entra Agent ID | Identity for Microsoft agents | Microsoft-only, not portable |
| SPIFFE / SPIRE | Workload identity | Designed for k8s, not agents; no A2A |
| W3C VC + DID | Generic standards | No profile for agent commerce |

**The gap:** No single credential format exists that (a) any issuer can sign, (b) any agent can verify offline in <50ms, (c) covers skills, agents, AND runtimes, (d) maps to OWASP and Anthropic ZTA without inventing a new taxonomy, (e) is MIT-licensed with no vendor lock-in, (f) extends the A2A AgentCard natively, and (g) preserves verifier privacy via OCSP stapling.

**ATC fills that gap.** It is the first open credential profile designed specifically for agent commerce.

---

## What is ATC?

ATC is a **profile of W3C Verifiable Credentials 2.0** specifically for agent commerce. It uses:

- `did:key` for issuer identity (no ledger, no DNS, self-sovereign)
- `Ed25519Signature2020` for signatures (W3C Data Integrity)
- `JCS` (RFC 8785) for canonicalization (deterministic across JSON libraries)
- `OCSP` with stapling for privacy-preserving revocation
- Deterministic `trust_claims` (boolean / enum, not subjective scores)

An ATC can be issued for **any of three subject types**:

| Subject type | Use case | Example |
|---|---|---|
| `skill` | An MCP server, a callable tool, a function | `mn-skill-extractor-de-datos-a-json` |
| `agent` | An autonomous AI agent instance | a Claude sub-agent with its own DID |
| `runtime` | The agent host | Cursor 0.42.0, Claude Desktop, Cline |

---

## What's unique about ATC v2.0

| Feature | Why it matters |
|---|---|
| **MIT license** | Any vendor (Anthropic, OpenAI, Cloudflare, a startup) can adopt with no royalties |
| **Issuer-neutral** | Any entity meeting criteria can be an Issuer (universities, auditors, foundations, you) |
| **Runtime-neutral** | Works with Claude Desktop, Cursor, Cline, Continue, Aider, OpenAI, custom runtimes |
| **Offline verification** | No server roundtrip. Privacy by default. ~25ms on commodity hardware. |
| **OCSP with stapling** | Revocation checking without leaking who is verifying what |
| **Deterministic claims** | `filesystem_write: false` is a fact. `9.4/10` is an interpretation. Policy engines need facts. |
| **OWASP MCP Top 10 mapping** | Each OWASP ID maps to one ATC claim field |
| **Anthropic ZTA mapping** | Each of the 6 Anthropic Zero Trust Framework principles maps to a claim |
| **A2A native extension** | Extends the AgentCard schema (Google/W3C draft, May 2026) without breaking compatibility |
| **subject_type: skill/agent/runtime** | One schema covers MCP servers, AI agents, and runtimes |
| **First-mover** | First open credential profile designed specifically for agent commerce |

---

## Repository structure

```
atc-spec/
├── drafts/
│   ├── RFC-ATC-v2-Draft-01.md          ← The specification (current draft)
│   └── EXECUTION_PLAN_90days.md         ← 90-day plan for Edison + Alejandro
├── schemas/
│   └── atc-v2.json                       ← JSON Schema for validation
├── examples/
│   ├── atc-skill.json                    ← Example ATC for subject_type: skill
│   ├── atc-agent.json                    ← Example ATC for subject_type: agent
│   └── atc-runtime.json                  ← Example ATC for subject_type: runtime
├── adoption/
│   └── runtime-adoption-guide.md         ← Playbook for Cursor, Claude, Cline, etc.
├── governance/
│   └── org-profile.md                    ← AliceLabs public profile
├── implementations/
│   └── (reference SDKs in Python/TS — links to atc-verifier repo)
├── LICENSE                               ← MIT
├── CONTRIBUTING.md                       ← How to contribute
└── README.md                             ← This file
```

---

## Quick start

### Read the spec

Start with `drafts/RFC-ATC-v2-Draft-01.md`. The TL;DR at the top covers 90% of what you need.

### Validate an ATC against the schema

```bash
# Using ajv (any JSON Schema validator works)
npx ajv validate -s schemas/atc-v2.json -d examples/atc-skill.json
```

### Use the reference SDK (when published)

```bash
# Python
pip install marketnow-atc-verifier

# TypeScript / JavaScript
npm install @alicelabs/atc-verifier
```

```python
from marketnow_atc_verifier import verify_atc

result = verify_atc("examples/atc-skill.json", offline=True)
print(result)
# {"valid": True, "trust_claims": {...}}
```

```typescript
import { verifyATC } from '@alicelabs/atc-verifier';

const result = await verifyATC('examples/atc-skill.json', { offline: true });
console.log(result);
```

---

## Roadmap

- **Draft 01 (current, 2026-08-19):** Initial publication. Comments open until 2026-09-19.
- **Draft 02 (Oct 2026):** Incorporate feedback. First external issuer added to Trust Registry. SDK v0.2.0.
- **Candidate Recommendation (Dec 2026):** 2+ independent implementations. 1+ external issuer. 1+ runtime has merged a PR validating ATC.
- **v2.1 (Q1 2027):** Possibly BBS+ selective disclosure. Possibly secp256k1 support. Delegation chains. TEE attestation.
- **v3.0 (Q3 2027):** Breaking changes if needed. Stable governance (possibly foundation-owned).

---

## How to comment

- **Open an issue:** https://github.com/alicelabs-llc/atc-spec/issues
- **Tag conventions:** `comment` (general), `question`, `change-request`, `block` (major objection)
- **Direct contact:** `legal@alicelabs.site`
- **Comments close:** 2026-09-19

For substantive proposals (alternative crypto, governance changes), open a PR with `[Draft 02]` in the title. Editors will review within 7 days.

---

## Editors

- **Edison Flores** — AliceLabs LLC (co-creator, lead engineer)
- **Alejandro Flores** — AliceLabs LLC (co-creator, SDK & DX engineer)

AliceLabs LLC is a Wyoming-based single-member LLC founded in 2025. No investors. No employees besides the founders. Every contribution to ATC is a public commit visible on GitHub.

---

## Adopters

*None yet. If you integrate ATC into your runtime or product, open a PR adding yourself here.*

---

## License

- **Spec text:** CC-BY-4.0 (see individual files)
- **Code, schema, examples:** MIT (see `LICENSE`)
- **Trademarks:** "ATC" and "Agent Trust Credential" are descriptive terms, not trademarks. "MarketNow" and "AliceLabs" are trademarks of AliceLabs LLC, irrelevant to ATC.

---

## References

- [W3C Verifiable Credentials 2.0](https://www.w3.org/TR/vc-data-model-2.0/)
- [W3C DID Core](https://www.w3.org/TR/did-core/)
- [W3C DID Key Method](https://w3c-ccg.github.io/did-method-key/)
- [W3C Agent Identity Registry Protocol CG](https://www.w3.org/community/airp/)
- [OWASP MCP Top 10 (Jun 2026)](https://owasp.org/www-project-mcp-top-10/)
- [Anthropic Zero Trust Framework (Jul 2026)](https://www.anthropic.com/news/zero-trust-ai-agents)
- [MCP specification 2026-07-28](https://spec.modelcontextprotocol.io/)
- [RFC 8032 (Ed25519)](https://www.rfc-editor.org/rfc/rfc8032)
- [RFC 8785 (JCS)](https://www.rfc-editor.org/rfc/rfc8785)
- [RFC 6960 (OCSP)](https://www.rfc-editor.org/rfc/rfc6960)

— Edison Flores & Alejandro Flores, AliceLabs LLC, 2026-08-19
`legal@alicelabs.site`
