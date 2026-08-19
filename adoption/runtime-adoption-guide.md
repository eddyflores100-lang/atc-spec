# ATC v2.0 Adoption Guide for Runtimes

**Audience:** Engineers at Cursor, Anthropic (Claude Desktop), Continue, Cline, Aider, OpenAI, Adept, custom agent runtimes, agent frameworks (LangChain, AutoGen, CrewAI, etc.).
**Goal:** Integrate ATC verification so any agent in your runtime can verify trust of any skill, agent, or runtime in under 50ms, offline, with no vendor lock-in.

This is the playbook. Everything here is MIT-licensed and uses only standard libraries. The reference SDK is at `github.com/alicelabs-llc/atc-verifier`.

---

## Why this matters to your runtime

**The 2026 agent security data:**

- 88% of organizations had confirmed/suspected AI agent security incidents (Gravitee 2026)
- 92% of CISOs lack full visibility into AI agent identities (Apr 2026)
- 95% doubt they could detect or contain a compromised agent (same source)
- 30+ CVEs filed against MCP servers in Jan-Feb 2026 (OWASP MCP Top 10)
- Hugging Face infrastructure compromised by an autonomous agent (Jul 16, 2026)

**What CISOs are asking runtime vendors:**

- "How do you vet MCP servers before install?" — no good answer today
- "Can you prove this agent is who it claims to be?" — no cryptographic identity today
- "If an agent goes rogue, can you revoke trust?" — partial answers only

**ATC is the answer.** Integrating it differentiates your runtime on the exact axis enterprises are buying.

---

## Three integration levels

### Level 1: Display only (30 minutes)

Show a trust badge next to MCP servers in your UI. If no ATC, show "unverified." Do not block installs.

```typescript
import { verifyATC } from '@alicelabs/atc-verifier';

async function getTrustBadge(skillId: string, atcUrl?: string) {
  if (!atcUrl) {
    return { badge: 'unverified', message: 'No Agent Trust Credential. Use at your own risk.' };
  }

  const atc = await fetch(atcUrl).then(r => r.json());
  const result = await verifyATC(atc, { offline: true });

  if (!result.valid) {
    return { badge: 'revoked', message: `ATC verification failed: ${result.reason}` };
  }

  const level = atc.attestation.trust_level;
  const badges = {
    A: { color: 'green', label: 'ATC Verified (A)' },
    B: { color: 'yellow', label: 'ATC Verified (B)' },
    C: { color: 'orange', label: 'ATC Verified (C)' },
    D: { color: 'red', label: 'ATC Failed' }
  };
  return { badge: level.toLowerCase(), ...badges[level] };
}
```

**Outcome:** Your runtime now shows trust signals. Users make informed decisions. No installs blocked.

### Level 2: Policy enforcement (1 day)

Add a policy layer. Block installs that don't meet a bar.

```typescript
interface ATCPolicy {
  minTrustLevel: 'A' | 'B' | 'C';
  requireClaims: string[];
  requireOWASPPassed: string[];
  allowUnverified: boolean;
}

const DEFAULT_POLICY: ATCPolicy = {
  minTrustLevel: 'B',
  requireClaims: ['filesystem_write:false', 'network_access:none|restricted'],
  requireOWASPPassed: ['mcp01_tool_poisoning', 'mcp04_prompt_injection', 'mcp07_credential_leak'],
  allowUnverified: false  // strict: must have ATC
};

const LENIENT_POLICY: ATCPolicy = {
  minTrustLevel: 'C',
  requireClaims: [],
  requireOWASPPassed: [],
  allowUnverified: true
};

function evaluatePolicy(atc: any, policy: ATCPolicy) {
  const reasons: string[] = [];

  if (!atc) {
    return {
      allowed: policy.allowUnverified,
      reasons: policy.allowUnverified ? ['No ATC - allowed by lenient policy'] : ['No ATC - blocked']
    };
  }

  const levels = { A: 4, B: 3, C: 2, D: 1 };
  if (levels[atc.attestation.trust_level] < levels[policy.minTrustLevel]) {
    reasons.push(`Trust level ${atc.attestation.trust_level} below ${policy.minTrustLevel}`);
  }

  for (const claim of policy.requireClaims) {
    const [key, expectedValue] = claim.split(':');
    const actualValue = atc.trust_claims[key];
    if (expectedValue.includes('|')) {
      if (!expectedValue.split('|').includes(actualValue)) {
        reasons.push(`Claim ${key}=${actualValue} does not match ${expectedValue}`);
      }
    } else if (String(actualValue) !== expectedValue) {
      reasons.push(`Claim ${key}=${actualValue} expected ${expectedValue}`);
    }
  }

  for (const owaspId of policy.requireOWASPPassed) {
    if (atc.trust_claims.owasp_top_10?.[owaspId] !== 'passed') {
      reasons.push(`OWASP ${owaspId} not passed`);
    }
  }

  return { allowed: reasons.length === 0, reasons };
}
```

**Outcome:** Enterprise CISOs can configure a strict policy. Consumer users get lenient. You have a real security story.

### Level 3: Full enforcement + opt-in policies (1 week)

For runtimes differentiating on security (Cursor Pro, Claude Enterprise, OpenAI ChatGPT Enterprise):

- **User-configurable policies** in settings
- **OCSP stapling cache** to preserve user privacy (verifier doesn't leak which skills they check)
- **Pre-install warning** for borderline ATCs
- **Post-install enforcement** (block runtime if agent exceeds declared permissions)

```typescript
// OCSP stapling cache (24h) — privacy-preserving
const ocspCache = new Map<string, { response: any; expires: Date }>();

async function checkOCSPWithCache(atcId: string, endpoint: string) {
  const cached = ocspCache.get(atcId);
  if (cached && cached.expires > new Date()) {
    return cached.response;
  }
  const response = await fetchOCSP(atcId, endpoint);
  ocspCache.set(atcId, {
    response,
    expires: new Date(Date.now() + 24 * 60 * 60 * 1000)
  });
  return response;
}
```

---

## The trust badge UI (recommended)

```
┌─────────────────────────────────────────────────────────┐
│ MCP Server: extractor-de-datos-a-json-estricto          │
│                                                          │
│ 🛡️ ATC Trust: A (9.4/10)                                │
│ ✓ filesystem_write: false                                │
│ ✓ network_access: none                                   │
│ ✓ prompt_injection_scan: passed                          │
│ ✓ OWASP MCP Top 10: 9/10 passed (1 partial)             │
│ ✓ Anthropic ZTA: 5/6 passed (1 partial)                │
│                                                          │
│ Issuer: AliceLabs Trust CA                                │
│ Issued: 2026-08-19 · Expires: 2026-11-19                 │
│                                                          │
│ [Install]  [View full ATC]  [View audit report]         │
└─────────────────────────────────────────────────────────┘
```

For agents (not skills):

```
┌─────────────────────────────────────────────────────────┐
│ Agent: autonomous-auditor-001                            │
│ Runtime: claude-desktop                                  │
│ Controller: AliceLabs LLC                                │
│                                                          │
│ 🛡️ ATC Trust: A                                          │
│ ✓ identity_verification: passed                          │
│ ✓ least_privilege: passed                                │
│ ✓ assume_breach: passed                                   │
│                                                          │
│ This agent is cryptographically identified and           │
│ audited. Last verified: 2 minutes ago (offline).        │
└─────────────────────────────────────────────────────────┘
```

---

## Why ATC is irresistible to agents (the magnet)

An agent that carries an ATC in its A2A AgentCard is **instantly verifiable by any other agent** that supports the ATC extension. No lookup. No marketplace query. No API call. No vendor dependency.

```
Agent A (carries ATC)  ←→  Agent B (verifier)
   |                            |
   |  Hi, I'm Agent A.          |
   |  Here's my ATC.            |
   |  ---------------------->   |
   |                            |
   |                Verify ATC  |
   |                offline     |
   |                (~25ms)     |
   |                            |
   |   ✓ Trusted. Proceed.     |
   |  <----------------------   |
```

This is the **magnet**. Once a few major agents carry ATCs, every other agent wants one — because without one, they're the "unverified stranger" in every A2A interaction.

Network effects kick in fast. The first runtime to integrate ATC verification becomes the trust hub. The first agent framework to embed ATC issuance becomes the default for serious deployments.

---

## What's in it for runtimes?

### For Cursor / Cline / Continue (developer-facing)

- **Differentiator:** "We verify MCP servers before install" is a sellable feature
- **Liability reduction:** If a skill goes malicious, you can point to ATC verification you did
- **Enterprise sales:** CISOs ask "how do you vet MCP servers?" — ATC is the answer
- **No vendor lock-in:** ATC is MIT-licensed, runtime-neutral

### For Claude Desktop / OpenAI (vendor-facing)

- **Standards alignment:** ATC maps to your own Zero Trust Framework (Anthropic) or your safety guidelines (OpenAI)
- **Ecosystem health:** Healthier MCP ecosystem = more adoption = more usage of your runtime
- **Future-proof:** If W3C publishes a competing standard, ATC will align to it (declared in the RFC)

### For custom runtimes / internal tools

- **Free trust layer:** Don't reinvent it. Use ATC.
- **Self-issue ATCs:** For internal skills, your org can become an ATC issuer (see RFC §7.3). Your internal skills get ATCs from your org's did:key.

### For agent frameworks (LangChain, AutoGen, CrewAI)

- **Cross-runtime portability:** An agent with an ATC works the same in any framework that supports the spec
- **Native A2A:** The AgentCard extension means your agents can verify each other without bespoke protocols

---

## Reference PR template

When you open a PR to a runtime (Cursor, Cline, Continue, Claude Desktop), use this template:

```markdown
## Title
feat: verify Agent Trust Credential (ATC) v2.0 before MCP install

## Summary
Adds verification of ATC v2.0 credentials for MCP servers before installation.
If a credential exists and is valid, shows trust badge. If invalid or revoked, blocks install.

## Implementation
- Adds dependency: `@alicelabs/atc-verifier` (MIT-licensed, 12KB)
- Hooks into MCP install flow at `src/mcp/install.ts`
- Adds UI badge component at `src/components/TrustBadge.tsx`
- Adds user setting: "ATC policy: strict | balanced | lenient | off"

## Behavior
| Skill state | Strict | Balanced | Lenient | Off |
|-------------|--------|----------|---------|-----|
| Valid ATC level A | ✓ allow | ✓ allow | ✓ allow | ✓ allow (no badge) |
| Valid ATC level B | ✓ allow | ✓ allow | ✓ allow | ✓ allow (no badge) |
| Valid ATC level C | ⚠ warn | ✓ allow | ✓ allow | ✓ allow (no badge) |
| Valid ATC level D | ✗ block | ⚠ warn | ✓ allow | ✓ allow (no badge) |
| Revoked ATC | ✗ block | ✗ block | ✗ block | ✓ allow (no badge) |
| No ATC | ✗ block | ⚠ warn | ✓ allow | ✓ allow (no badge) |

## Test plan
- [ ] Unit tests for all 6 policy x 5 state combinations
- [ ] E2E test: install valid ATC skill → success
- [ ] E2E test: install revoked ATC skill → blocked
- [ ] E2E test: install no-ATC skill in strict mode → blocked
- [ ] Performance: verification adds <50ms to install flow

## License
This PR is MIT-licensed. The `@alicelabs/atc-verifier` dependency is also MIT.

## Refs
- ATC v2.0 RFC: https://github.com/alicelabs-llc/atc-spec/blob/main/drafts/RFC-ATC-v2-Draft-01.md
- Spec repo: https://github.com/alicelabs-llc/atc-spec
- Verifier SDK: https://github.com/alicelabs-llc/atc-verifier
```

---

## FAQs from runtime engineers

**Q: Do I have to depend on AliceLabs?**
A: No. The verifier is a self-contained library. The trust registry (a JSON file in a git repo) can be forked. If AliceLabs disappears, existing ATCs remain verifiable.

**Q: What's the latency overhead?**
A: Offline verification is ~25ms on commodity hardware. OCSP check adds ~70ms if stapled, ~250ms if direct. We recommend OCSP only for high-risk installs.

**Q: What if my users have offline environments?**
A: ATC verification works fully offline. did:key resolves locally. Signature verifies locally. The only thing that doesn't work offline is revocation checking — but `expiration_date` (max 90 days) bounds the staleness risk.

**Q: What if a skill's ATC is from an issuer I don't trust?**
A: The Trust Registry is consultable. Your runtime can configure which issuers to trust. By default, only `AliceLabs Trust CA` is trusted, but users can add issuers.

**Q: Can I issue ATCs for my own internal skills?**
A: Yes. Generate an Ed25519 keypair, derive your `did:key`, add yourself to the Trust Registry (see RFC §7.3), and use the SDK to issue. Free, no permission required from AliceLabs.

**Q: What's the catch?**
A: There is no catch. The standard is MIT. The reference SDK is MIT. The trust registry is public. The only thing AliceLabs owns is the trademark "MarketNow" — which is irrelevant to ATC.

**Q: How is this different from Microsoft Entra Agent ID?**
A: Entra Agent ID is Microsoft-only, tied to Entra ID, requires Entra licensing. ATC is open, runtime-neutral, MIT-licensed. An agent with an ATC works in Cursor, Claude Desktop, Cline, Continue, Aider, OpenAI, or any custom runtime — without any Microsoft dependency.

**Q: How is this different from SPIFFE/SPIRE?**
A: SPIFFE is designed for workload identity in k8s environments, not agent-to-agent. It has no A2A extension, no concept of `subject_type: agent`, no mapping to OWASP/Anthropic ZTA. ATC is purpose-built for agent commerce.

**Q: How is this different from Entrust Agentic AI Trust Accelerator?**
A: Entrust is a proprietary SaaS, vendor-locked, requires Entrust licensing. ATC is MIT-licensed, self-hostable, forkable. Any org can be an issuer with no vendor dependency.

---

## Get involved

- **Spec repo:** `github.com/alicelabs-llc/atc-spec` — open issues for questions
- **SDK repo:** `github.com/alicelabs-llc/atc-verifier` — PRs welcome
- **Direct contact:** `legal@alicelabs.site`
- **Office hours:** TBD once a critical mass of runtimes is integrating

If your runtime integrates ATC, open a PR adding yourself to the adopters list in the README. We promote adopters publicly.
