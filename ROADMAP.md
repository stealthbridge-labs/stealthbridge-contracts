# StealthBridge contracts roadmap

## Product purpose

StealthBridge is open-source financial infrastructure on Stellar for privacy-preserving cross-border stablecoin payments. This repository owns the integration, dependency pinning and reproducible verification of the Soroban components used by that product. It is not a general-purpose collection of custom payment contracts.

The primary Personal payment rail uses the upstream [Stellar Private Payments](https://github.com/NethermindEth/stellar-private-payments) implementation. OpenZeppelin's Stellar account components support a later seedless-onboarding path. An optional confidential-token rail may be evaluated for business use only after the Personal payment journey is proven.

The shared project plan is in the [organization roadmap](https://github.com/stealthbridge-labs/.github/blob/main/ROADMAP.md). This file describes the contracts repository's contribution.

## Principles and current boundaries

- Prefer maintained upstream, reviewed primitives to StealthBridge-authored cryptography or value-bearing contracts.
- Pin exact upstream commits, releases, artifacts, toolchains and hashes in `integrations/privacy-dependency-lock.v2.json`.
- Reproduce the upstream WASM from source and compare it byte-for-byte with the pinned deployment where the upstream release permits it.
- Treat the chain as authoritative for deployed code and contract state; a source manifest alone is not deployment evidence.
- Keep the lock as the canonical input for the SDK/backend/frontend capability checks. Do not create competing privacy configuration files.
- Do not assume a smart account provides transaction confidentiality. It is an authorization/onboarding mechanism; the shielded pool supplies the privacy properties.
- Keep Mainnet and real-value use disabled until the release prerequisites in the privacy model are independently met and the owner explicitly approves release.

The current Personal rail is an upstream developer preview on Stellar Testnet with test assets. It is unaudited and relies on a single-party trusted setup. Testnet availability is not a production-safety claim.

## Delivery roadmap

### Phase 0 — Remove obsolete contract architecture and establish the upstream integration

- Keep the repository focused on upstream privacy integration, the canonical lock, reproducible builds and verification evidence.
- Retire StealthBridge-authored custom circuits, verifiers, trusted setups and custom smart-account contracts for value-bearing operations.
- Keep historical deployment records clearly marked as historical; do not present removed governance, settlement, fee-vault or custom smart-account deployments as part of the current payment path.
- Pin the current SPP release, deployment references, WASM hashes, circuits and CLI/toolchain versions in the privacy lock.
- Make the lock's Testnet and Mainnet decisions independent: Testnet test-asset development may be enabled while Mainnet remains `NO_GO`.

### Phase 1 — Reproducible Personal private-payment flow

- Rebuild the pinned SPP contracts from the exact upstream commit with the pinned toolchain.
- Run the full flow on a local Stellar network: register where required, deposit/shield, private transfer, scan/receive and withdraw.
- Run the same flow against the pinned Testnet pool using disposable test identities and test assets; record transaction hashes and the exact pool/asset used.
- Verify that the privacy lock matches the intended deployment and that the on-chain WASM matches the pinned artifact.
- Keep verification scripts read-only unless a specific test script is explicitly documented as a local deployment or approved Testnet user-flow script.
- Investigate upstream incompatibilities and report evidence rather than patching cryptographic behavior locally.

### Phase 1b — Seedless onboarding support

- Pin and verify the OpenZeppelin `stellar-accounts` version and artifacts used by the SDK and narrowly scoped backend relay.
- Verify the exact authorization tree required for allowed pool interactions.
- Ensure the account contract is used for authorization/onboarding, not represented as a privacy primitive.
- Do not add custom account contracts or admin powers where upstream functionality is sufficient.

### Phase 2 — Business payments

- Reuse the Personal SPP rail for business transfers where the same confidentiality model is appropriate.
- Support contract-side integration only where the reviewed upstream interface requires it.
- Evaluate optional Confidential Token functionality separately: it hides amounts/balances but does not hide counterparties, so it is not a substitute for the SPP relationship-privacy model.
- Do not build a second business privacy rail until product requirements, threat model, upstream maturity and security review justify it.

### Phase 3 — Provider and SDK integration

- Keep contract interfaces, authorization data and capability declarations versioned and machine-checkable for SDK/API consumers.
- Add compatibility tests when an upstream contract interface, authorization tree, deployment or artifact changes.
- Provide reproducible test evidence for the same operations consumed by the app and provider SDK.

### Phase 4 — Cash-out

- Support an anchor or off-ramp only where a specific integration requires contract-level behavior.
- Keep on-chain withdrawal distinct from the anchor's subsequent fiat payout. Contract evidence cannot prove that a local-currency payout completed.

### Phase 5 — Mainnet-readiness review

Before any Mainnet or real-value release, require at least:

- a suitable audited upstream pool or production-grade pool partner;
- an acceptable multi-party trusted setup and reviewed circuit/proving artifacts;
- independent security assessment and remediation evidence;
- verified asset/issuer and deployment arrangements;
- operational, upgrade/admin and incident-response ownership;
- documented compliance and disclosure policy;
- explicit owner approval for the exact release.

Do not interpret completion of a local or Testnet E2E as satisfying these requirements.

## Repository ownership boundaries

This repository owns the canonical privacy dependency lock, pinned contract/toolchain inputs, reproducible source builds, deployment verification, ABI/interface compatibility checks and evidence for contract-level behavior.

It does not own customer UI, user profiles, transaction orchestration, off-chain account state, custody, shielded-key storage, note decryption or provider webhooks. Those responsibilities belong to the frontend, backend and SDK as described in their roadmaps.

## Definition of done

A contracts change is complete when its purpose is in scope, its exact upstream/source and toolchain inputs are pinned, the lock and dependent repositories remain consistent, reproducible verification passes, and tests cover the relevant success and adversarial/failure cases. Any on-chain state-changing operation must follow the approval requirements in `CONTRIBUTING.md`; a passing test is not permission to deploy or administer a contract.
