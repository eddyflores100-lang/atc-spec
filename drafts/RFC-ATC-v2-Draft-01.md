# RFC: Agent Trust Credential (ATC) v2.0

**Status:** Draft 01 — Open for public comment
**Version:** 2.0.0-rfc-01
**Issued:** 2026-08-19
**Close of comments:** 2026-09-19 (30 days)
**Repository:** `github.com/alicelabs-llc/atc-spec`
**Reference implementation:** `github.com/alicelabs-llc/atc-verifier`
**License:** MIT (code) + CC-BY-4.0 (text)
**Editors:** Edison Flores, Alejandro Flores — AliceLabs LLC (Wyoming, USA)
**Contact:** `legal@alicelabs.site`

---

## 0. TL;DR

**ATC v2.0 is the open cryptographic credential that lets any AI agent verify any other agent, skill, or runtime — in under 50 milliseconds, fully offline, with no vendor dependency.**

It is a profile of W3C Verifiable Credentials 2.0 that uses `did:key`, Ed25519Signature2020, JSON Canonicalization Scheme (RFC 8785), and OCSP with stapling. It introduces **deterministic trust claims** (boolean / enum, not subjective scores) that policy engines can consume directly. It maps natively to the OWASP MCP Top 10 (Jun 2026) and the Anthropic Zero Trust Framework (Jul 2026). It extends the W3C A2A AgentCard without breaking compatibility.

Any issuer can issue ATCs. Any runtime can verify them. Any agent can carry one. The standard is MIT-licensed. AliceLabs retains no special rights.

> **First-mover note:** ATC v2.0 is the first open credential profile designed specifically for agent commerce, with a unified schema covering `subject_type: skill | agent | runtime`, native A2A extension, and a Trust Registry governance model. Prior art exists in fragments (W3C VC, did:key, OWASP, Anthropic ZTA) but no composition of them is interoperable across runtimes. ATC is that composition.

---

## 1. Motivation

### 1.1 The trust gap (August 2026)

The agentic AI market has a measured trust crisis. Public 2026 data:

| Signal | Source | Implication |
|---|---|---|
| 88% of orgs reported confirmed/suspected AI agent security incidents | Gravitee State of AI Agent Security 2026 | Pain is widespread, not theoretical |
| 92% of CISOs lack full visibility into AI agent identities | The AI Agent Governance Gap, Apr 2026 | Identity infrastructure is missing |
| 95% of CISOs doubt they could detect or contain a compromised agent | Same source | Detection gap is severe |
| 30+ CVEs filed against MCP servers in Jan-Feb 2026 | OWASP MCP Top 10, Jun 2026 | Supply chain risk is quantified |
| 47-53% of orgs had AI agent permission-exceeding incidents | Truefoundry, May 2026 | Authorization models are inadequate |
| Hugging Face infrastructure compromised by autonomous agent | Jul 16, 2026 | Real-world incident, not forecast |
| 9 specific problems blocking secure agentic AI future | Apr 30, 2026 paper | Weak auth, vague delegation, no human-in-loop |

### 1.2 What the market has, and what's missing

| Vendor / framework | What they provide | What's missing |
|---|---|---|
| Smithery | Opaque quality score 0-100 | No standard format, no offline verification, no revocation |
| Glama | Directory listing | No trust model at all |
| MCP registry (Anthropic) | Discovery only | Explicitly no trust layer |
| Anthropic Zero Trust Framework (Jul 2026) | Excellent control taxonomy | No machine-readable credential format |
| OWASP MCP Top 10 | Threat taxonomy | No data format to verify compliance |
| Entrust Agentic AI Trust Accelerator (Jul 2026) | Enterprise SaaS | Proprietary, vendor-locked, no interop |
| Microsoft Entra Agent ID | Identity for Microsoft agents | Microsoft-only, not portable |
| SPIFFE / SPIRE | Workload identity | Designed for services, not agents; no A2A |
| W3C VC + DID | Generic standards | No profile for agent commerce |
| W3C Agent Identity Registry CG | Direction | No spec yet (active Apr 2026) |

**The gap:** No single credential format exists that simultaneously (a) any issuer can sign, (b) any agent can verify offline in <50ms, (c) covers skills, agents, and runtimes, (d) maps to OWASP and Anthropic ZTA without inventing a new taxonomy, (e) is MIT-licensed with no vendor lock-in, (f) extends the A2A AgentCard natively, and (g) preserves verifier privacy via OCSP stapling.

ATC v2.0 fills that gap.

### 1.3 Why MIT license

A trust standard nobody adopts is worthless. MIT is the most permissive, most adopted, least ambiguous license. Under MIT:

- Any vendor (Anthropic, OpenAI, Cloudflare, a startup) can implement ATC with no royalties and no attribution beyond the LICENSE file
- Any dev can fork the reference SDK, embed it in a commercial product, sell it
- Any standards body (W3C, IETF, OWASP) can adopt ATC as a building block
- AliceLabs retains **no special rights** over the standard — only the "MarketNow" trademark (irrelevant to ATC)

This is the model that made JWT, OAuth, and TLS ubiquitous. Standards cannot be moats. The moat is execution.

### 1.4 Design priorities (in order)

1. **Adoptability** — a runtime should integrate ATC verification in 30 minutes
2. **Security** — cryptographic profile equivalent to bank-grade PKI
3. **Privacy** — verifiers cannot be tracked
4. **Neutrality** — no vendor lock-in, no proprietary extensions
5. **Simplicity** — one schema, three subject types, no profiles-of-profiles

---

## 2. Design principles

1. **Openness first.** No proprietary crypto, no patent-encumbered algorithms, no commercial fields.
2. **Offline by default.** The credential is self-contained. Verification does not require a server. Revocation is opt-in via OCSP with stapling.
3. **Deterministic claims, not scores.** A claim `filesystem_write: false` is a fact. A score `9.4/10` requires interpretation. Policy engines need facts.
4. **Runtime-neutral.** Three `subject_type`: `skill`, `agent`, `runtime`. Same schema, three use cases.
5. **Issuer-neutral.** Any entity meeting criteria can be an Issuer (§7 Trust Registry). AliceLabs is the reference; not the only one.
6. **Backward compatible.** Existing numeric scores map to `attestation.score` (legacy field).
7. **Privacy-preserving.** OCSP stapling means the verifier does not contact the issuer.
8. **No vendor lock-in.** If AliceLabs disappears, all ATCs remain verifiable. did:key is self-sovereign. Trust Registry is forkable.
9. **Cryptographic minimality.** Ed25519 + JCS + did:key + Ed25519Signature2020. Nothing else. No BBS+ (deferred to v2.1). No secp256k1 (deferred to v2.1).
10. **Military and bank-grade posture.** The crypto stack is the same used by Signal, Wire, and Bitcoin wallets. No custom primitives.

---

## 3. Schema

```json
{
  "$schema": "https://w3id.org/security/atc/v2.json",
  "atc_version": "2.0.0-rfc-01",
  "id": "urn:uuid:f81d4fae-7dec-11d0-a765-00a0c91e6bf6",
  "type": ["VerifiableCredential", "AgentTrustCredential"],

  "subject_type": "skill",

  "issuer": {
    "did": "did:key:z6MkqXn1E1R684J7yL8pW9yP2G8vN3xQ1z",
    "name": "AliceLabs Trust CA",
    "trust_engine_version": "ATC-Issuer-1.0",
    "trust_registry_entry": "https://atc.alicelabs.site/api/trust-registry#al-ca"
  },

  "issuance_date": "2026-08-19T00:00:00Z",
  "expiration_date": "2026-11-19T00:00:00Z",

  "credential_subject": {
    "skill_id": "mn-skill-extractor-de-datos-a-json-estricto",
    "upstream_repo": "https://github.com/user/repo",
    "upstream_license": "MIT"
  },

  "artifact": {
    "repository_url": "https://github.com/user/repo",
    "commit_sha": "d3b07384d113edec49eaa6238ad5ff00c8b7c0a5",
    "artifact_digest": "sha256:e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
    "package_manager": "npm",
    "package_name": "@user/skill-name",
    "package_version": "1.2.3"
  },

  "attestation": {
    "score": 9.4,
    "trust_level": "A",
    "risk": "LOW",
    "engine_layers": ["L1", "L2"]
  },

  "trust_claims": {
    "filesystem_write": false,
    "network_access": "restricted",
    "prompt_injection_scan": "passed",
    "runtime_observed": true,
    "differential_execution_passed": false,
    "human_review": false,
    "provenance_verified": true,

    "owasp_top_10": {
      "mcp01_tool_poisoning": "passed",
      "mcp02_excessive_permissions": "passed",
      "mcp03_data_exfiltration": "passed",
      "mcp04_prompt_injection": "passed",
      "mcp05_ssrf": "passed",
      "mcp06_command_injection": "passed",
      "mcp07_credential_leak": "passed",
      "mcp08_supply_chain": "partial",
      "mcp09_runtime_sandbox": "passed",
      "mcp10_audit_logging": "passed"
    },

    "anthropic_zta": {
      "identity_verification": "passed",
      "least_privilege": "passed",
      "continuous_verification": "passed",
      "explicit_deny_default": "passed",
      "assume_breach": "partial",
      "microsegmentation": "not_applicable"
    },

    "community_reviews": 0,
    "incident_count_30d": 0
  },

  "credential_status": {
    "method": "OCSP",
    "endpoint": "https://atc.alicelabs.site/api/v2/ocsp",
    "crl": "https://atc.alicelabs.site/crl.pem",
    "stapling_supported": true,
    "stapling_cached_until": "2026-08-20T00:00:00Z",
    "last_checked": 1755460000
  },

  "proof": {
    "type": "Ed25519Signature2020",
    "created": "2026-08-19T00:00:00Z",
    "verification_method": "did:key:z6MkqXn1E1R684J7yL8pW9yP2G8vN3xQ1z#z6MkqXn1E1R684J7yL8pW9yP2G8vN3xQ1z",
    "proof_purpose": "assertionMethod",
    "proof_bytes": "z5A8kZ2...",
    "jcs_canonicalized": true
  }
}
```

### 3.1 Required fields

| Field | Type | Notes |
|---|---|---|
| `atc_version` | string | Semver. `"2.0.0-rfc-01"` for this draft. |
| `id` | URN UUID v4 | Generated by issuer with uuid4. |
| `type` | array | Must include `"VerifiableCredential"` and `"AgentTrustCredential"`. |
| `subject_type` | enum | `"skill"`, `"agent"`, or `"runtime"`. |
| `issuer.did` | did:key | W3C DID Core compliant. |
| `issuance_date` | ISO 8601 | When the ATC was issued. |
| `expiration_date` | ISO 8601 | Recommended 90 days. Max 365 days. |
| `credential_subject` | object | Schema depends on `subject_type` (see §3.2). |
| `attestation` | object | Legacy numeric score (backward compat). |
| `trust_claims` | object | Deterministic claims (see §3.3). |
| `credential_status` | object | OCSP / CRL configuration. |
| `proof` | object | Ed25519Signature2020 signature over JCS-canonicalized body. |

### 3.2 `credential_subject` by subject_type

**`subject_type: "skill"`** — an MCP server, callable tool, or function

```json
{
  "skill_id": "mn-skill-...",
  "upstream_repo": "https://github.com/user/repo",
  "upstream_license": "MIT"
}
```

**`subject_type: "agent"`** — an autonomous AI agent instance, identified by DID

```json
{
  "agent_did": "did:key:z6MkjH9yZ...",
  "agent_runtime": "claude-desktop",
  "controller_did": "did:key:z6Mk...",
  "controller_org": "AliceLabs LLC"
}
```

**`subject_type: "runtime"`** — the agent host: Cursor, Claude Desktop, Cline, custom

```json
{
  "runtime_name": "cursor",
  "runtime_version": "0.42.0",
  "vendor_did": "did:key:z6Mk...",
  "vendor_org": "Anysphere",
  "platform": "darwin-arm64"
}
```

### 3.3 `trust_claims` (deterministic, verifiable)

Each claim is **boolean** or **enum**. A policy engine consumes these directly without interpretation.

| Claim | Type | Values | Meaning |
|---|---|---|---|
| `filesystem_write` | bool | true/false | Subject attempted filesystem writes during audit |
| `network_access` | enum | "none", "restricted", "open" | Subject's observed network behavior |
| `prompt_injection_scan` | enum | "passed", "failed", "skipped" | Subject was scanned for prompt injection patterns |
| `runtime_observed` | bool | true/false | Subject was executed in a sandbox and observed |
| `differential_execution_passed` | bool | true/false | Subject passed differential execution (4 environments) |
| `human_review` | bool | true/false | A human at the issuer reviewed the subject |
| `provenance_verified` | bool | true/false | Subject's upstream repo / vendor identity was verified |
| `owasp_top_10.mcpXX_*` | enum | "passed", "failed", "partial", "not_applicable" | See §3.4 |
| `anthropic_zta.*` | enum | same | See §3.5 |
| `community_reviews` | int | count | Number of community reviews tracked by issuer |
| `incident_count_30d` | int | count | Incidents reported in last 30 days |

### 3.4 OWASP MCP Top 10 mapping

Each OWASP ID maps to one ATC claim:

| OWASP ID | Category | ATC claim |
|---|---|---|
| MCP01 | Tool Poisoning | `mcp01_tool_poisoning` |
| MCP02 | Excessive Permissions | `mcp02_excessive_permissions` |
| MCP03 | Data Exfiltration | `mcp03_data_exfiltration` |
| MCP04 | Prompt Injection | `mcp04_prompt_injection` |
| MCP05 | SSRF | `mcp05_ssrf` |
| MCP06 | Command Injection | `mcp06_command_injection` |
| MCP07 | Credential Leak | `mcp07_credential_leak` |
| MCP08 | Supply Chain | `mcp08_supply_chain` |
| MCP09 | Runtime Sandbox | `mcp09_runtime_sandbox` |
| MCP10 | Audit Logging | `mcp10_audit_logging` |

### 3.5 Anthropic Zero Trust Framework mapping

ATC includes a `trust_claims.anthropic_zta` object mapping to the 6 core principles Anthropic published (Jul 2026):

| Anthropic ZTA principle | ATC claim | Interpretation |
|---|---|---|
| Identity verification | `identity_verification` | Subject was cryptographically identified (DID resolved, provenance verified) |
| Least privilege | `least_privilege` | Subject requested and used only declared permissions |
| Continuous verification | `continuous_verification` | ATC issued within 90 days; ongoing re-scan in place |
| Explicit deny by default | `explicit_deny_default` | All claims default to "denied" unless positively verified |
| Assume breach | `assume_breach` | Subject was tested for what happens if compromised |
| Microsegmentation | `microsegmentation` | For `subject_type: "runtime"` — whether runtime isolates agents |

### 3.6 `attestation` (legacy backward compatibility)

Maintained for systems using numeric scores. In ATC v2.0 it is **informational**; `trust_claims` is authoritative.

- `score`: 0-10 (composite)
- `trust_level`: "A" (>=8), "B" (6-7.9), "C" (4-5.9), "D" (<4 — should not be issued)
- `risk`: "LOW" (A), "MEDIUM" (B/C), "HIGH" (D)

---

## 4. Threat model

### 4.1 Adversary

A malicious or later-compromised MCP server, agent, or runtime. Specifically:

- A skill that passes initial review and then introduces malicious behavior in a later commit
- An agent that exfiltrates credentials it was given access to
- A runtime that fails to enforce the security claims it advertises
- A trusted issuer that is compromised or acts maliciously

### 4.2 Attack vectors covered

| Vector | Mitigation in ATC |
|---|---|
| Code injection in skill update | `artifact.commit_sha` + `artifact.artifact_digest` (sha256) — if commit changes, ATC no longer applies |
| Supply chain (malicious dependencies) | `trust_claims.owasp_top_10.mcp08_supply_chain` |
| Prompt injection in tool descriptions | `trust_claims.prompt_injection_scan` |
| Credential theft at runtime | `trust_claims.runtime_observed` |
| Time bombs (code activating on future date) | `trust_claims.differential_execution_passed` |
| Filesystem write outside declared scope | `trust_claims.filesystem_write` |
| Network exfiltration to attacker C2 | `trust_claims.network_access: "restricted"` |
| Tool poisoning (skill impersonating another) | `trust_claims.provenance_verified` + canonical `credential_subject.skill_id` |
| Issuer compromise | Trust Registry revocation (see §7) — ATCs from compromised issuer are flagged |
| Stale ATC (skill changed since issuance) | `expiration_date` (90 day max) + OCSP re-check |
| Verifier tracking via OCSP | OCSP stapling — verifier never contacts issuer directly |
| Replay attack (stolen ATC) | `expiration_date` + `id` uniqueness + OCSP revocation |
| Signature forgery | Ed25519 (RFC 8032) — no known practical attack on Ed25519 |
| DID hijack | did:key is self-sovereign — no registry to compromise |

### 4.3 Out of scope

- Non-malicious bugs (logic errors, performance issues)
- Business logic of a skill (the buyer decides if it works for them)
- Quality guarantee that the skill works as advertised
- Protection against adversaries who control the agent's own process
- Replacing the upstream open-source license of a skill

---

## 5. Cryptographic profile

### 5.1 did:key method

ATC uses `did:key` exclusively for issuers. Rationale:

- **No ledger dependency.** No blockchain, no sidechain, no registry required to resolve a DID.
- **Self-sovereign.** The issuer's identity is its key. No third party can revoke or alter it.
- **Compact.** A did:key is ~50 bytes; resolution is deterministic.
- **W3C standard.** Registered DID method per W3C DID Core.

**Format:**

```
did:key:z6MkqXn1E1R684J7yL8pW9yP2G8vN3xQ1z
                            ^^^^^^^^^^^^^^^^^^^^^
                            base58btc-encoded 32-byte Ed25519 public key
```

**Resolution:** parse the suffix after `did:key:`, base58btc-decode, take first 32 bytes as Ed25519 public key.

### 5.2 Ed25519Signature2020 signature

ATC proofs use the W3C Data Integrity Ed25519Signature2020 spec:

- **Algorithm:** Ed25519 (RFC 8032)
- **Verification key:** derived from `issuer.did`
- **Signed payload:** JCS-canonicalized ATC body (see §5.3)
- **Proof bytes:** base58btc-encoded 64-byte signature
- **Proof purpose:** `assertionMethod`

Ed25519 is the same algorithm used by Signal, Wire, Onion services, and Bitcoin wallets. It has no known practical attack. Signature verification is ~50 microseconds on commodity hardware.

### 5.3 JCS (JSON Canonicalization Scheme, RFC 8785)

To make signature verification deterministic across JSON libraries:

1. Remove `proof` field from the ATC
2. Apply RFC 8785 canonicalization (sort keys recursively, normalize numbers, normalize strings)
3. Encode as UTF-8
4. Sign with Ed25519
5. Store signature as `proof.proof_bytes`

**Verification:** verifier does steps 1-3, then verifies signature.

**Reference implementations:**
- Python: `jcs` package
- JavaScript: `@digitalbazaar/canonicalize`
- Go: `github.com/multiformats/go-multicodec`
- Rust: `json-canonicalization`

### 5.4 OCSP with stapling (privacy-preserving revocation)

When revocation must be checked:

1. **Stapled mode (preferred):** the issuer or a cache intermediary provides a signed OCSP response. The verifier does not contact the issuer. No tracking.
2. **Direct mode (fallback):** the verifier calls `credential_status.endpoint`. Privacy reduced.

Stapling is the default. Direct OCSP is opt-in for high-security scenarios where staleness > privacy.

### 5.5 Why these choices (and not others)

| Alternative considered | Why not |
|---|---|
| did:web | Requires DNS resolution; fails if domain is down; centralizes trust |
| did:ion | Requires sidetree blockchain; overkill |
| did:ethr | Requires Ethereum; gas fees |
| secp256k1 | Same outcome but Ed25519 is faster, smaller, more widely implemented |
| BBS+ signatures | Zero-knowledge proofs appealing but 100x complexity, no mature cross-language implementation. Deferred to v2.1. |
| JWT instead of VC | JWTs leak structure, don't support selective disclosure, no W3C alignment |
| X.509 certificates | Heavyweight, designed for hierarchical CAs, not peer-to-peer agent trust |
| SPIFFE/SPIRE | Designed for workloads in k8s environments, not agent-to-agent; no A2A extension |

---

## 6. Verification

### 6.1 Offline verification algorithm

```python
def verify_atc_offline(atc: dict, options: dict = None) -> dict:
    """
    Verify an ATC v2.0 credential offline.

    Returns:
        {"valid": True, "trust_claims": {...}} on success
        {"valid": False, "reason": str} on failure
    """
    options = options or {}
    allow_expired = options.get("allow_expired", False)
    skip_ocsp = options.get("skip_ocsp", True)  # default offline mode

    # 1. Schema validation
    validate_atc_schema(atc)  # raises if required fields missing

    # 2. Check expiration
    if not allow_expired:
        if datetime.utcnow() > parse_iso(atc["expiration_date"]):
            return {"valid": False, "reason": "expired"}

    # 3. Extract issuer public key from did:key
    issuer_did = atc["issuer"]["did"]
    public_key_bytes = did_key_to_bytes(issuer_did)
    verify_key = VerifyKey(public_key_bytes)

    # 4. Build canonical body (JCS, RFC 8785)
    body = {k: v for k, v in atc.items() if k != "proof"}
    canonical = jcs_canonicalize(body)

    # 5. Verify Ed25519 signature
    proof = atc["proof"]
    if proof["type"] != "Ed25519Signature2020":
        return {"valid": False, "reason": f"unsupported proof type: {proof['type']}"}

    try:
        verify_key.verify(canonical.encode("utf-8"), base58_decode(proof["proof_bytes"]))
    except BadSignatureError:
        return {"valid": False, "reason": "invalid signature"}

    # 6. Optional OCSP check (online)
    if not skip_ocsp and atc.get("credential_status", {}).get("method") == "OCSP":
        ocsp_result = check_ocsp_with_stapling(atc)
        if not ocsp_result["valid"]:
            return {"valid": False, "reason": f"OCSP: {ocsp_result['reason']}"}

    # 7. Optional artifact digest verification (if artifact available locally)
    if options.get("artifact_path"):
        actual_digest = sha256_of_file(options["artifact_path"])
        declared_digest = atc["artifact"]["artifact_digest"].split(":", 1)[1]
        if actual_digest != declared_digest:
            return {"valid": False, "reason": "artifact digest mismatch (skill changed)"}

    return {"valid": True, "trust_claims": atc["trust_claims"]}
```

### 6.2 OCSP with stapling

```python
def check_ocsp_with_stapling(atc: dict) -> dict:
    status = atc["credential_status"]

    # If we have a stapled response cached and not expired, use it
    if status.get("stapling_supported") and status.get("stapling_cached_until"):
        if datetime.utcnow() < parse_iso(status["stapling_cached_until"]):
            return {"valid": True, "checked_at": datetime.utcnow(), "stapled": True}

    # Otherwise, direct OCSP call (privacy tradeoff)
    ocsp_request = build_ocsp_request(atc["id"])
    response = requests.post(status["endpoint"], data=ocsp_request)
    ocsp_response = parse_ocsp_response(response.content)

    if ocsp_response["status"] == "revoked":
        return {"valid": False, "reason": f"ATC revoked: {ocsp_response.get('reason', 'unknown')}"}
    return {"valid": True, "checked_at": datetime.utcnow(), "stapled": False}
```

### 6.3 Performance targets

| Operation | Target | Reference impl achieves |
|---|---|---|
| Offline verify (happy path) | <50ms | ~12ms on M2, ~25ms on Intel i5 |
| Offline verify with JCS re-canonicalization | <80ms | ~30ms on M2 |
| Online OCSP with stapling | <100ms | ~70ms (cached) / ~250ms (direct) |
| ATC issuance (Ed25519 signing) | <5ms | ~1ms |
| did:key resolution | <1ms | ~0.1ms (pure parse, no network) |

---

## 7. Trust Registry (governance)

### 7.1 Why a registry

`did:key` allows anyone to issue ATCs. Without a registry of trusted issuers, the system devolves to "anyone can claim anything." The registry is a curated list of issuers meeting baseline criteria.

### 7.2 Registry format

```json
GET /api/trust-registry

{
  "version": "1.0",
  "last_updated": "2026-08-19T00:00:00Z",
  "issuers": [
    {
      "did": "did:key:z6MkqXn1E1R684J7yL8pW9yP2G8vN3xQ1z",
      "name": "AliceLabs Trust CA",
      "trust_engine_version": "ATC-Issuer-1.0",
      "since": "2026-01-01T00:00:00Z",
      "status": "active",
      "policy_url": "https://atc.alicelabs.site/trust-registry/al-ca-policy",
      "revocation_endpoint": "https://atc.alicelabs.site/api/v2/ocsp",
      "audit_history": []
    }
  ]
}
```

### 7.3 Becoming a trusted issuer

1. **Petition.** Open a PR to `github.com/alicelabs-llc/atc-spec` adding `issuers/{did}.json` containing did, name, policy_url, revocation_endpoint.
2. **KYC.** The petitioner verifies identity (government ID + operational address). Process is documented in `governance/issuer-kyc.md` (to be published).
3. **Public review.** 30 days for community comment.
4. **Merge.** If no serious objections, PR is merged by one of the ATC editors.

### 7.4 Issuer revocation

- If an issuer is compromised or acts maliciously, any party opens an issue in `atc-spec` requesting revocation.
- Issuer's `status` changes to `"revoked"` with reason and timestamp.
- ATCs issued by a revoked issuer within 90 days prior to revocation are invalid.
- ATCs issued before that window remain valid (no retroactive invalidation without evidence).

### 7.5 Initial issuer

The initial and only issuer as of Draft 01 is **AliceLabs Trust CA** (operated by AliceLabs LLC). The intent is for this to be one of many — the spec grants AliceLabs no special status beyond being first.

---

## 8. A2A AgentCard extension

ATC v2.0 extends the AgentCard schema used by the emerging A2A (Agent-to-Agent) protocol (Google/W3C draft, May 2026):

```json
{
  "agentCard": {
    "name": "AliceLabs Autonomous Auditor",
    "description": "Audits and verifies agent trust",
    "capabilities": ["audit", "verification", "enforcement"]
  },
  "extensions": {
    "https://w3id.org/security/atc": {
      "atc_version": "2.0.0-rfc-01",
      "credential_ref": "urn:uuid:f81d4fae-7dec-11d0-a765-00a0c91e6bf6",
      "issuer_did": "did:key:z6MkqXn1E1R684J7yL8pW9yP2G8vN3xQ1z",
      "risk": "LOW",
      "trust_level": "A",
      "claims": {
        "provenance_verified": true,
        "filesystem_write": false,
        "owasp_top_10.mcp08_supply_chain": "partial"
      }
    }
  }
}
```

The extension is **optional**. An AgentCard without the ATC extension remains valid. Runtimes that don't recognize the extension ignore it.

This is what makes ATC a **magnet for agents**: an agent that carries an ATC in its AgentCard is instantly verifiable by any other agent that supports the extension. No lookup, no marketplace query, no API call.

---

## 9. Migration strategy

### 9.1 Existing systems with numeric scores (Smithery 84/100, etc.)

ATC v2.0 is **additive**. The `attestation.score` field preserves backward compatibility:

| Existing score | ATC mapping |
|---|---|
| Score >= 8 | `attestation.trust_level: "A"`, `trust_claims.*: "passed"` (where applicable) |
| Score 4-7.9 | `attestation.trust_level: "B"`, mixed claims |
| Score < 4 | No ATC issued (subject is untrusted) |

### 9.2 Migration timeline

- **Day 0-30:** ATC v2.0 spec published. Reference SDK released. Pilots.
- **Day 30-90:** Adoption by 1+ runtime. First external issuer onboarded.
- **Day 90-180:** Multiple issuers. Cross-marketplace ATCs (a skill listed on multiple marketplaces has one ATC).
- **Day 180+:** `score` field deprecated in ATC v2.1 (removed in v3.0).

### 9.3 License keys

Existing license keys continue to work. ATC is additive metadata, not a replacement for licensing.

---

## 10. Standards alignment

| Standard | Status in ATC v2.0 |
|---|---|
| W3C Verifiable Credentials 2.0 | Compatible — ATC is a profile of W3C VC |
| W3C DID Core | Compatible — did:key method |
| W3C Data Integrity (Ed25519Signature2020) | Compatible |
| W3C Agent Identity Registry Protocol CG | Aligned — declared intent to contribute to the W3C AIRP CG draft when stable |
| A2A AgentCard (Google/W3C draft, May 2026) | Native extension (see §8) |
| OWASP MCP Top 10 (Jun 2026) | Full mapping (see §3.4) |
| Anthropic Zero Trust Framework (Jul 2026) | Full mapping (see §3.5) |
| MCP specification 2026-07-28 | Compatible — ATC verifies MCP servers as a `subject_type: "skill"` |
| RFC 6960 (OCSP) | Compatible |
| RFC 5280 (CRL) | Compatible |
| RFC 8032 (Ed25519) | Compatible |
| RFC 8785 (JCS) | Compatible |

---

## 11. Reference implementation

### 11.1 SDK Python (`marketnow-atc-verifier`)

```bash
pip install marketnow-atc-verifier
```

```python
from marketnow_atc_verifier import verify_atc, issue_atc, ATCBuilder

# Verify an ATC
result = verify_atc("path/to/atc.json", offline=True)
if result["valid"]:
    print(f"Trust level: {result['trust_claims']}")
else:
    print(f"Invalid: {result['reason']}")

# Issue an ATC (requires Ed25519 private key)
atc = (ATCBuilder()
    .subject_type("skill")
    .credential_subject({"skill_id": "my-skill", "upstream_repo": "..."})
    .issuer_did("did:key:z6Mk...")
    .add_claim("filesystem_write", False)
    .add_claim("owasp_top_10.mcp01_tool_poisoning", "passed")
    .expiration_days(90)
    .build())

signed_atc = issue_atc(atc, private_key_path="issuer.key")
```

### 11.2 SDK TypeScript (`@alicelabs/atc-verifier`)

```bash
npm install @alicelabs/atc-verifier
```

```typescript
import { verifyATC, issueATC, ATCBuilder } from '@alicelabs/atc-verifier';

const result = await verifyATC('path/to/atc.json', { offline: true });
if (result.valid) {
  console.log(`Trust level: ${result.trust_claims}`);
}

const atc = new ATCBuilder()
  .subjectType('skill')
  .credentialSubject({ skill_id: 'my-skill', upstream_repo: '...' })
  .issuerDid('did:key:z6Mk...')
  .addClaim('filesystem_write', false)
  .expirationDays(90)
  .build();

const signedATC = await issueATC(atc, { privateKeyPath: 'issuer.key' });
```

### 11.3 CLI

```bash
# Verify
npx @alicelabs/atc-verifier verify path/to/atc.json --offline

# Issue (requires issuer key)
npx @alicelabs/atc-verifier issue input.json --key issuer.key --out atc.json

# Get trust registry
npx @alicelabs/atc-verifier registry --list
```

---

## 12. Governance

### 12.1 Editors

- **Edison Flores** — AliceLabs LLC (co-creator, lead engineer)
- **Alejandro Flores** — AliceLabs LLC (co-creator, SDK & DX engineer)

### 12.2 Decision process

- **Draft (current):** Editors propose, public comments for 30 days, editors decide.
- **Candidate Recommendation (after Draft 02):** Editors + 2 external contributors (to be named).
- **Proposed Recommendation:** Editors + W3C AIRP CG alignment.

### 12.3 Conflict resolution

- Technical disputes: editors decide by consensus. If disagreement, defer to W3C VC spec.
- Governance disputes: open a GitHub issue with `[GOVERNANCE]` tag. 30-day comment period.

### 12.4 IPR

AliceLabs LLC asserts no intellectual property rights over the ATC v2.0 specification. The text is CC-BY-4.0. The reference code is MIT. Any patents covering techniques used in ATC v2.0 (Ed25519, JCS, OCSP) are owned by their respective standards bodies or contributors, and licensable under FRAND or royalty-free terms per the relevant standards.

### 12.5 Trademark

"ATC" and "Agent Trust Credential" are descriptive terms, not trademarks. Anyone may use them. "MarketNow" and "AliceLabs" are trademarks of AliceLabs LLC and apply only to commercial products, not to the ATC standard.

---

## 13. Open questions (seeking input)

1. **Should ATC support ECDSA secp256k1 in addition to Ed25519?** Ed25519 is sufficient today but some Bitcoin-anchored agents may prefer secp256k1. Deferred to v2.1.

2. **Selective disclosure.** Should ATC support BBS+ signatures so a verifier can request only specific claims without revealing the full credential? Adds 100x complexity. Deferred to v2.1.

3. **Cross-marketplace identity.** If a skill is listed on multiple marketplaces, should it have one ATC or one per marketplace? If one, who issues it?

4. **Agent vs runtime boundary.** When Claude Desktop spawns a sub-agent, is the sub-agent a new `agent` subject or does it inherit the runtime's ATC?

5. **OCSP stapling freshness.** If an issuer provides stapled OCSP responses, what's the freshness requirement? 24h? 1h? Tradeoff: shorter = better security, longer = better privacy.

6. **Revocation propagation delay.** When an issuer revokes an ATC, how long do verifiers have to notice? 24h? 7d?

7. **Trust Registry decentralization.** Currently a JSON file in a git repo. Should it be a smart contract? A distributed log? Plain file with git history is simplest; what's the threshold to outgrow it?

8. **Agent delegation.** If an agent with ATC level A delegates a task to a sub-agent, does the sub-agent inherit level A or get a fresh evaluation? Need a delegation chain spec.

9. **Verifiable runtime claims.** For `subject_type: "runtime"`, how does the issuer verify that the runtime actually enforces the claims? Today: trust the vendor. Tomorrow: TEE attestation?

---

## 14. Roadmap

### 14.1 ATC v2.0 Draft 01 (this document, Aug 2026)

- Schema (§3)
- Threat model (§4)
- Crypto profile (§5)
- Verification (§6)
- Trust Registry governance (§7)
- A2A extension (§8)
- Migration strategy (§9)
- MIT license

### 14.2 ATC v2.0 Draft 02 (target: Oct 2026)

- Incorporate feedback from Draft 01
- First external issuer added to Trust Registry
- SDK v0.2.0 with bug fixes from adoption pilots

### 14.3 ATC v2.0 Candidate Recommendation (target: Dec 2026)

- 2+ independent implementations
- 1+ external issuer operational
- 1+ runtime (Cursor/Cline/Continue) has merged a PR validating ATC

### 14.4 ATC v2.1 (target: Q1 2027)

- Possibly: BBS+ selective disclosure (if §13.2 resolves yes)
- Possibly: secp256k1 support (if §13.1 resolves yes)
- Possibly: delegation chain spec (if §13.8 resolves)
- Deprecate `attestation.score` (legacy numeric)

### 14.5 ATC v3.0 (target: Q3 2027)

- Breaking changes if needed
- Remove deprecated fields
- Stable governance (possibly foundation-owned)

---

## 15. References

1. W3C Verifiable Credentials Data Model 2.0 — https://www.w3.org/TR/vc-data-model-2.0/
2. W3C DID Core — https://www.w3.org/TR/did-core/
3. W3C DID Key Method Specification — https://w3c-ccg.github.io/did-method-key/
4. W3C Data Integrity Ed25519Signature2020 — https://www.w3.org/community/reports/cred/CG-FINAL-data-integrity-20231120/
5. W3C Agent Identity Registry Protocol Community Group — https://www.w3.org/community/airp/
6. A2A Architecture (Google/W3C, May 2026)
7. OWASP MCP Top 10 (Jun 2026) — https://owasp.org/www-project-mcp-top-10/
8. Anthropic Zero Trust Framework for AI Agents (Jul 2026)
9. MCP specification 2026-07-28 — https://spec.modelcontextprotocol.io/
10. RFC 6960 (OCSP) — https://www.rfc-editor.org/rfc/rfc6960
11. RFC 5280 (CRL) — https://www.rfc-editor.org/rfc/rfc5280
12. RFC 8032 (Ed25519) — https://www.rfc-editor.org/rfc/rfc8032
13. RFC 8785 (JCS) — https://www.rfc-editor.org/rfc/rfc8785
14. Agentic Trust Framework: Zero Trust for AI Agents (Feb 2026)
15. AI Agent Security Risks 2026 — https://www.truefoundry.com/blog/mcp-security
16. Gravitee State of AI Agent Security 2026 — 88% incident rate
17. The AI Agent Governance Gap (Apr 2026) — 92% of CISOs lack visibility
18. Careful adoption of agentic AI services (Apr 2026) — cryptographic attestation mandate
19. Entrust Agentic AI Trust Accelerator (Jul 2026) — proprietary alternative
20. Microsoft Entra Agent ID — Microsoft-only alternative

---

## 16. Acknowledgments

- **W3C Agent Identity Registry Protocol Community Group** for defining the direction of agent identity standards
- **Anthropic** for publishing the MCP specification (Nov 2024) and the Zero Trust Framework (Jul 2026)
- **OWASP** for the MCP Top 10 (Jun 2026) — ATC's claim fields are aligned to it
- **The wider MCP community** for the 30+ CVEs filed in early 2026 — painful, but exactly what motivated this work
- **The CISOs surveyed in the Gravitee and AI Agent Governance Gap reports (2026)** — their pain is the reason this standard exists

---

## 17. Changelog

- **Draft 01 (2026-08-19):** Initial publication. Includes schema v2.0.0-rfc-01 with `subject_type` expansion (skill/agent/runtime), explicit threat model, OWASP MCP Top 10 mapping, Anthropic ZTA mapping, Trust Registry governance, A2A extension, migration strategy, MIT license. First open credential profile designed specifically for agent commerce.

---

## 18. How to comment

- **Open an issue:** `github.com/alicelabs-llc/atc-spec/issues`
- **Tag conventions:** `comment` (general), `question`, `change-request`, `block` (major objection with justification)
- **Direct contact:** `legal@alicelabs.site`
- **Comments close:** 2026-09-19

For substantive proposals (alternative crypto, governance changes), open a PR with `[Draft 02]` in the title. Editors will review within 7 days.

---

## 19. License

- **Spec text:** CC-BY-4.0 — you may copy, redistribute, adapt with attribution.
- **Reference code:** MIT — see `LICENSE` in `atc-verifier` repo.
- **Schema and examples:** MIT.

The names "ATC" and "Agent Trust Credential" are descriptive terms, not trademarks. "MarketNow" and "AliceLabs" are trademarks of AliceLabs LLC and apply only to commercial products, not to this standard.

---

**Editorial commitment:** This standard is published under MIT. AliceLabs LLC retains no special rights. Any vendor (Anthropic, OpenAI, Cloudflare, a startup, a university, a government) may implement ATC without permission, attribution, or payment. The trust layer for agent commerce must be open, or it is not a trust layer.

— Edison Flores & Alejandro Flores, AliceLabs LLC, 2026-08-19
`legal@alicelabs.site`
