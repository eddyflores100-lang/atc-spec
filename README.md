# ATC v2.0 — Agent Trust Credential

**⚠️ This repo is the original v2.0 spec draft (Aug 2026). For the latest ATC spec + reference implementation, see:**

## 👉 [alicelabs-llc/universal-trust-adapter](https://github.com/alicelabs-llc/universal-trust-adapter)

---

## Where the spec lives now

| Component | Location |
|---|---|
| **ATC/1.0 spec (current public)** | [`marketnow/docs/atc-spec/SPEC.md`](https://github.com/alicelabs-llc/universal-trust-adapter/blob/main/marketnow/docs/atc-spec/SPEC.md) |
| **ATC v3.0 RFC Draft 00** (multi-sig) | [`marketnow/docs/atc-spec/RFC-ATC-v3-Draft-00.md`](https://github.com/alicelabs-llc/universal-trust-adapter/blob/main/marketnow/docs/atc-spec/RFC-ATC-v3-Draft-00.md) |
| **Reference SDK** | `agent-trust-card@1.1.2` on NPM — https://www.npmjs.com/package/agent-trust-card |
| **Test vectors** | [`marketnow/docs/atc-spec/test-vectors/`](https://github.com/alicelabs-llc/universal-trust-adapter/tree/main/marketnow/docs/atc-spec/test-vectors) and [`test-vectors-v3/`](https://github.com/alicelabs-llc/universal-trust-adapter/tree/main/marketnow/docs/atc-spec/test-vectors-v3) |
| **Conformance suite** | 23/23 tests pass |

## Why this repo exists

This `eddyflores100-lang/atc-spec` repo was the original v2.0 spec draft from August 2026. The spec has evolved:

1. **ATC v2.0** (this repo, Aug 2026) — Ed25519Signature2020 + JCS
2. **ATC/1.0** (Sep 2026) — simplified public spec, single-sig Ed25519, 8 verification controls. SDK at `agent-trust-card@1.1.2`.
3. **ATC v3.0** (current, RFC Draft 00) — multi-format multi-sig (Ed25519 + EAT-CWT + W3C VC) with TEE attestation support.

ATC v3.0 supersedes v2.0 — backward compatible. A v2.0 ATC remains valid; v3.0 verifiers accept v2.0 credentials and treat them as having a single signature.

## Where to discuss

- **GitHub Discussions:** https://github.com/alicelabs-llc/universal-trust-adapter/discussions
- **Issues:** https://github.com/alicelabs-llc/universal-trust-adapter/issues
- **Email:** info@alicelabs.site
- **Dev.to:** 96 articles documenting the spec evolution at https://dev.to/edison_flores_6d2cd381b13

## Install

```bash
# ATC SDK (issue, verify, inspect Agent Trust Cards)
npm install agent-trust-card

# Or run the MCP server with 13 trust tools
npx -y marketnow-mcp

# Multi-source installer (tries 5 channels)
curl -fsSL https://marketnow.site/install.sh | bash
```

---

**Contact:** info@alicelabs.site
**Website:** https://marketnow.site
**License:** AL-1.0 (AliceLabs Source-Available License v1.0)

— Edison Flores, AliceLabs LLC
