# Contributing to StealthBridge contracts

Thank you for helping maintain the Soroban integration layer for StealthBridge, an open-source Stellar platform for private cross-border stablecoin payments.

This repository has a deliberately narrow role: integrate, pin and verify upstream contracts and their exact artifacts. Read these documents before changing contract or deployment material:

- [README](README.md) — current upstream dependencies, verification commands and repository layout;
- [Architecture](ARCHITECTURE.md) — contract and dependency boundaries;
- [Privacy model](PRIVACY-MODEL.md) — the canonical disclosure model and release restrictions;
- [Roadmap](ROADMAP.md) — the contracts delivery plan;
- [Privacy dependency lock](integrations/privacy-dependency-lock.v2.json) — canonical pinned versions, assets, deployments, hashes and release gates.

## Toolchain and local setup

Use the versions declared by the repository toolchain files and the privacy lock. The current pinned environment uses Rust 1.97.1, Stellar CLI 30.0.1 and Python 3.11 or newer for verification scripts.

```bash
git clone https://github.com/stealthbridge-labs/stealthbridge-contracts
cd stealthbridge-contracts

python3 -m unittest discover -s scripts -p 'test_*.py'
python3 scripts/verify_privacy_dependency_lock.py
python3 scripts/verify_privacy_dependency_lock.py --sources
scripts/reproduce_spp_pool.sh
```

For a local-only end-to-end flow, start a local Stellar quickstart and use:

```bash
scripts/spp_e2e.sh local
```

This command deploys to the local development network using disposable local identities; it is not a Testnet or Mainnet deployment. Read the script and README before running it.

## Required validation

For changes to the lock, upstream pins, verification scripts or contract integration, run the relevant checks:

```bash
python3 -m unittest discover -s scripts -p 'test_*.py'
python3 scripts/verify_privacy_dependency_lock.py
python3 scripts/verify_privacy_dependency_lock.py --sources
python3 scripts/verify_privacy_dependency_lock.py --live
scripts/reproduce_spp_pool.sh
```

`--live` performs read-only verification against Stellar Testnet. Do not run a Testnet E2E or any state-changing operation merely because a check is listed here. For the SPP Testnet user flow, use only disposable test keys and test assets, and follow the repository's current owner-approved operational rules. Never use deployer, operator or relayer keys as customer test identities.

## Contract and privacy rules

- Do not introduce StealthBridge-authored circuits, verifiers or trusted setups for anything that carries value.
- Prefer the pinned upstream SPP implementation for the Personal privacy rail. Do not fork or patch cryptographic behavior without an explicitly reviewed upstream/security rationale.
- Treat OpenZeppelin `stellar-accounts` as an authorization/onboarding component, not as a privacy layer.
- Keep any Confidential Token work separate from the SPP relationship-privacy model; confidential amounts do not hide counterparties.
- Keep `integrations/privacy-dependency-lock.v2.json` as the single source of truth. A lock update must include the corresponding source, artifact, hash, verification and consumer compatibility updates.
- Distinguish local reproduction, Testnet verification, audit and Mainnet readiness. None implies the others.
- Do not publish secrets, private keys, shielded keys, notes, witnesses, proofs or real customer data.

## On-chain operation approval

Deploying, upgrading, extending TTL, changing an administrator, restoring, invoking an administrative method or otherwise changing persistent contract state requires explicit owner approval for that exact operation. A general request to improve documentation, tests or contracts is not permission to perform an on-chain operation.

RPC reads, source inspection, offline builds, local-network deployments and read-only simulations are allowed within the documented test environment. Mainnet and real-value operations are out of scope.

## Cross-repository compatibility

A change to a contract interface, authorization tree, WASM hash, pool identifier or privacy capability can affect all other StealthBridge repositories. Coordinate updates to:

- backend contract/chain verification and capability responses;
- SDK types, pins, address/interface validation and privacy lock checks;
- frontend capability presentation and customer disclosures.

Add compatibility tests and update the canonical privacy lock before consumers claim a changed capability. Never update a customer-facing capability based solely on source code or a manifest.

## Security and release discipline

Report vulnerabilities privately through [SECURITY.md](SECURITY.md), not a public issue with exploit details. Public test evidence must use disposable identities and test assets only.

External contributors should work in a fork or topic branch and submit a focused pull request for maintainer review. Do not push directly to the organization's `main`. Maintainers must review security/privacy impact, run relevant checks and inspect any proposed state-changing operation separately. Never force-push or rewrite shared history.

Use Conventional Commits where practical (`feat(contracts):`, `fix(contracts):`, `security(contracts):`, `docs(contracts):`). Keep changes focused and include reproducible commands and expected evidence.

## Licensing

StealthBridge is licensed under the **Apache License, Version 2.0**. The repository root `LICENSE` contains the complete Apache-2.0 text. New contributions to this repository are submitted under Apache-2.0. Preserve copyright notices and all third-party `LICENSE` and `NOTICE` files; this project license change does not alter the licenses of upstream dependencies.
