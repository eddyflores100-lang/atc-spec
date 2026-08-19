# Contributing to ATC v2.0

Thank you for your interest. The standard is open, the code is MIT, and contributions are welcome from anyone.

## Two ways to contribute

### 1. To the specification (RFC text)

The spec lives in `drafts/`. To propose changes:

1. **Open an issue** first to discuss the change. Tag it `comment` (general), `question`, or `change-request`. For major objections, tag `block` and justify.
2. After discussion, open a PR with `[Draft 02]` in the title.
3. Editors (Edison Flores, Alejandro Flores) review within 7 days.
4. If consensus is reached, the PR is merged into `drafts/RFC-ATC-v2-Draft-02.md`.

### 2. To the reference code (SDK, schema, examples)

The reference implementation lives in `implementations/`. To contribute:

1. **Fork the repo.**
2. **Create a branch:** `git checkout -b feat/my-feature` or `fix/my-bugfix`.
3. **Write code + tests.** We require tests for any non-trivial change.
4. **Run tests locally:** `pytest` (Python) or `npm test` (TypeScript).
5. **Open a PR** with a clear description.

## What we're looking for (Aug-Nov 2026)

- **SDK implementations in other languages:** Go, Rust, Java, Ruby — port the verifier
- **Test vectors:** more example ATCs (valid, expired, revoked, tampered) to harden verifiers
- **Bug reports:** anything from a typo to a logic error
- **Adoption stories:** if you integrated ATC into your runtime, tell us
- **Translations:** of the RFC into Spanish, Portuguese, Chinese, French

## Code of conduct

Be respectful. Be technical. No personal attacks, no marketing pitches.

## License

By contributing, you agree that your contributions are licensed under the MIT license (for code) or CC-BY-4.0 (for spec text).

## Editors

- **Edison Flores** — AliceLabs LLC (co-creator, lead engineer, architecture, crypto)
- **Alejandro Flores** — AliceLabs LLC (co-creator, SDK & DX engineer, multi-language ports)

Contact: `legal@alicelabs.site`
