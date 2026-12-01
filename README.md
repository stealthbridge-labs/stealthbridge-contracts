<div align="center">

<img src="assets/stealthbridge-logo.svg" alt="StealthBridge" width="520" />

# StealthBridge contracts

**We do not write our own privacy contracts. This repository pins, rebuilds and verifies the upstream ones that StealthBridge's private payments run on.**

[Privacy model](PRIVACY-MODEL.md) · [Privacy lock](integrations/privacy-dependency-lock.v2.json) · [Architecture](ARCHITECTURE.md) · [Roadmap](ROADMAP.md)

![Network: Stellar Testnet](https://img.shields.io/badge/network-Stellar%20Testnet-0d7867)
![Mainnet: NO_GO](https://img.shields.io/badge/mainnet-NO__GO-b42820)
![Toolchain: Rust 1.97.1 · CLI 30.0.1](https://img.shields.io/badge/toolchain-Rust%201.97.1%20·%20Stellar%20CLI%2030.0.1-0f1c24)
![License: MIT](https://img.shields.io/badge/license-MIT-0f1c24)

</div>

---

## Contents

- [What this is](#what-this-is)
- [Why no contracts of our own](#why-no-contracts-of-our-own)
- [Status](#status)
- [The contracts StealthBridge uses (Testnet)](#the-contracts-stealthbridge-uses-testnet)
- [The privacy lock](#the-privacy-lock)
- [Verification you can run](#verification-you-can-run)
- [Recorded evidence](#recorded-evidence)
- [What a private payment reveals](#what-a-private-payment-reveals)
- [Running the pool locally](#running-the-pool-locally)
- [Repository layout](#repository-layout)
- [Toolchain](#toolchain)
- [Rules for changes](#rules-for-changes)
- [Roadmap](#roadmap)
- [Contributing, security, license](#contributing-security-license)

---

## What this is

StealthBridge is open-source financial infrastructure on Stellar for private cross-border stablecoin payments. Individuals and businesses send USDC and EURC without exposing who paid whom or how much on the public ledger, using zero-knowledge proofs and passkey smart accounts.

The on-chain privacy comes from upstream contracts:

- **[Stellar Private Payments](https://github.com/NethermindEth/stellar-private-payments)** (Nethermind):
  - a shielded pool where deposits become note commitments;
  - in-pool transfers are proven with Groth16 zero-knowledge proofs, so who received what is hidden;
  - association-set (ASP) contracts for compliance screening;
  - a public-key registry so senders can pay a Stellar address.
- **[OpenZeppelin `stellar-accounts`](https://github.com/OpenZeppelin/stellar-contracts)** v0.8.0: audited passkey smart accounts, used for seedless onboarding (Phase 1b).
- **OpenZeppelin Confidential Token** v0.8.0: a later, optional rail that hides amounts but not counterparties. Not built.

This repository records exactly which versions StealthBridge uses, proves the deployed code is that version, and states what each rail hides and reveals.

## Why no contracts of our own

Custom circuits, verifiers or trusted setups are the riskiest code a payment system can carry. StealthBridge uses reviewed upstream primitives and keeps its own work to integration and verification.

Contracts that StealthBridge deployed earlier were removed in the confidential-payments reset (2026-11-30):
- governance registries;
- a custom WebAuthn smart account and factory;
- a settlement adapter and fee vault;
- a Groth16 verifier with a forgeable key.

Their source is preserved under the tag `archive/pre-confidential-reset`; their Testnet records stay in `deployments/testnet/` as history.

## Status

| Rail | Upstream | Testnet | Mainnet |
| --- | --- | --- | --- |
| Personal shielded pool (default) | Stellar Private Payments `25f64658` | **Enabled with test assets** | **NO_GO** |
| Business confidential token | OpenZeppelin `stellar-confidential` v0.8.0 | Not built | **NO_GO** |

NO_GO means no mainnet and no real value. It does not mean no Testnet.

Mainnet blockers recorded in the lock:
- a single-party (`local`) trusted setup for every circuit;
- unaudited upstream code;
- pools, admin and association sets operated by a third party;
- the npm client not yet tied to a source commit;
- no durable event archive beyond the ~7-day RPC window yet;
- upstream client deposit-flow tests failing at the pin.

## The contracts StealthBridge uses (Testnet)

Deployed and administered by Nethermind (deployment ledger 5,936,728). StealthBridge does not deploy or administer them.

| Role | Contract id | Code (sha256) |
| --- | --- | --- |
| Pool, EURC, no view key (**default**) | [`CBQNV6RSE42CUKGWYCPPWKALTKCQJFDJKGAFYCICZJ7DO6JMCUCZRYWX`](https://stellar.expert/explorer/testnet/contract/CBQNV6RSE42CUKGWYCPPWKALTKCQJFDJKGAFYCICZJ7DO6JMCUCZRYWX) | `830977a5…41fb` |
| Pool, XLM, no view key | [`CCW3LL6DAYESXPLCI5XVHYAM2I6XOW7PUAZLXDH4UAVETQN332B5XIHL`](https://stellar.expert/explorer/testnet/contract/CCW3LL6DAYESXPLCI5XVHYAM2I6XOW7PUAZLXDH4UAVETQN332B5XIHL) | `830977a5…41fb` |
| Pool, XLM, `traceable` view key | [`CAJAMQMMM5CMRY6OOHFAZSDN2UXX5ACXGF2VANERZLXWTUMCDICYW6TO`](https://stellar.expert/explorer/testnet/contract/CAJAMQMMM5CMRY6OOHFAZSDN2UXX5ACXGF2VANERZLXWTUMCDICYW6TO) | `0b034947…1165` |
| Pool, XLM, `viewOnly` view key | [`CAP74XRK6XWUYL2BTVWHUBUPOB5UHXFDRNK6LAFP42RRC7EWYORFSFZH`](https://stellar.expert/explorer/testnet/contract/CAP74XRK6XWUYL2BTVWHUBUPOB5UHXFDRNK6LAFP42RRC7EWYORFSFZH) | `0b034947…1165` |
| Groth16 verifier, policy B | [`CCGCOFDOT5BLUK75IJM7WDTJZNWEATYY2Z7ZWVPWCC4BUFT6WYH26DNJ`](https://stellar.expert/explorer/testnet/contract/CCGCOFDOT5BLUK75IJM7WDTJZNWEATYY2Z7ZWVPWCC4BUFT6WYH26DNJ) | `2a65dacf…730f` |
| Groth16 verifier, policy B + traceable key | [`CAGY64AXMW54ZI2RE6MUEYCTFJ5XVMRZQNOBXW7JN3OZIEIDLJCTYKYX`](https://stellar.expert/explorer/testnet/contract/CAGY64AXMW54ZI2RE6MUEYCTFJ5XVMRZQNOBXW7JN3OZIEIDLJCTYKYX) | `5ac40902…84c4` |
| Groth16 verifier, policy B + view-only key | [`CDAT6XQV2W4PJQUEQ5VGHV4ORZQ6N3VYMJUETQ5ALYKOBJMZ2A5BYCMB`](https://stellar.expert/explorer/testnet/contract/CDAT6XQV2W4PJQUEQ5VGHV4ORZQ6N3VYMJUETQ5ALYKOBJMZ2A5BYCMB) | `4a338693…1f71` |
| ASP membership (allowlist tree) | [`CA6LPZEAKZJD4F5R2GRVI4KNZBJMK7II3GXKDIWD7ZCKPJAHTLCTGQ7M`](https://stellar.expert/explorer/testnet/contract/CA6LPZEAKZJD4F5R2GRVI4KNZBJMK7II3GXKDIWD7ZCKPJAHTLCTGQ7M) | `3fe2e169…1aec` |
| ASP non-membership (blocklist tree) | [`CBDFZZZENBZTC4R2PEHTTBJR7SJLAW2UL3PBK7TO5TU2R4SVW67VVZJP`](https://stellar.expert/explorer/testnet/contract/CBDFZZZENBZTC4R2PEHTTBJR7SJLAW2UL3PBK7TO5TU2R4SVW67VVZJP) | `0c2db3f5…ba2e` |
| Public-key registry | [`CDWAK76PYFEJDBLJGKPYNZAUP7CPVM5BEALB5S2KLV35RNXVAXWVRQ3V`](https://stellar.expert/explorer/testnet/contract/CDWAK76PYFEJDBLJGKPYNZAUP7CPVM5BEALB5S2KLV35RNXVAXWVRQ3V) | `69536f7c…919b` |
| Public-key registry verifier | [`CCZUEBGVJ6VYX6Y5KLGVHCJQVZRRGRORWVYBCTJWXRF554QSNR7JD2IL`](https://stellar.expert/explorer/testnet/contract/CCZUEBGVJ6VYX6Y5KLGVHCJQVZRRGRORWVYBCTJWXRF554QSNR7JD2IL) | `3f8d6905…95f3` |

All pools use the `blocklist` policy: a transaction must prove its note key is not in the non-membership tree. StealthBridge defaults to pools **without** a global view key; the `traceable` and `viewOnly` pools let a view-key authority see more.

## The privacy lock

[`integrations/privacy-dependency-lock.v2.json`](integrations/privacy-dependency-lock.v2.json) is the single source of truth. The SDK, backend and app mirror it, and their CI fails on drift. It records, per rail:

| Field | Contents |
| --- | --- |
| `upstream` | Repository, license, deployment commit, CLI release `cli-v0.4.0` (commit and asset sha256), circuits release `circuits-v0.7`, npm client `stellar-private-payments@0.4.0` with integrity, git blob hashes of key source files |
| `toolchain` | Rust 1.97.1, soroban-sdk 28.0.0, Stellar CLI 30.0.1, read from the deployed WASM's metadata |
| `cryptography` | Groth16 on BN254, Poseidon2, live circuit `policy_tx_2_2_B`, its R1CS / graph / proving-key hashes, trusted setup `local` |
| `testnetDeployment` | Every contract above, with id, role, asset, policy, view-key mode, WASM sha256 and size |
| `reproduction` | Byte-identical rebuild, proof accepted by the live verifier, upstream test-suite results, integration rules |
| `release` | `{ testnet, mainnet }`. The verifier refuses a bare verdict, a Testnet-enabled rail without a locked deployment, and mainnet `GO` while blockers, a single-party setup or unaudited code remain |
| `blockers` | What stands between this rail and mainnet |

## Verification you can run

```bash
python3 -m unittest discover -s scripts -p 'test_*.py'          # lock rules (11 tests)
python3 scripts/verify_privacy_dependency_lock.py              # offline: structure, hashes, StrKey checksums, release rules
python3 scripts/verify_privacy_dependency_lock.py --live       # fetch each Testnet WASM and compare sha256 (read-only)
python3 scripts/verify_privacy_dependency_lock.py --sources    # re-hash pinned upstream source blobs on GitHub
python3 scripts/verify_privacy_dependency_lock.py --live-proof # replay recorded proofs against the live verifier (simulation)
scripts/reproduce_spp_pool.sh [work-dir]                       # rebuild pool + pool-gvk from upstream, require byte-identical WASM
```

None of these sign, submit or deploy anything. `--live-proof` uses a read-only simulation.

`reproduce_spp_pool.sh`:
1. Fetches upstream at the lock's `deploymentCommit`.
2. Checks for Stellar CLI 30.0.1; Rust comes from upstream's own `rust-toolchain.toml`.
3. Runs `stellar contract build --optimize` for `pool` and `pool-gvk`.
4. Compares sha256 with the locked Testnet code.

CI runs it on every push, installing the CLI from the digest-pinned release asset. Result at `25f64658`: `pool.wasm` `830977a5…` and `pool_gvk.wasm` `0b034947…`, byte-identical.

## Recorded evidence

| File | Shows |
| --- | --- |
| [`integrations/evidence/nethermind-policy-b-testnet-verifier.v1.json`](integrations/evidence/nethermind-policy-b-testnet-verifier.v1.json) | A Groth16 proof from the released proving key is **accepted by the live Testnet verifier**; tampered input, tampered proof, missing input and the wrong verifier key are rejected. Integration rule: the verifier alone accepts a non-canonical public input that the pool rejects, so never call a verifier directly. |
| [`integrations/evidence/oz-passkey-pool-authorization.v1.json`](integrations/evidence/oz-passkey-pool-authorization.v1.json) | An **OpenZeppelin passkey account authorises a real pool deposit** (exact Testnet WASM, real SAC, real proof, no auth mocking). It also records the exact authorisation tree the backend relay allows, and the refusals: no nested transfer, a corrupted signature, ext_data changed after signing. |

Upstream's own end-to-end suite at the pin, run with the released Testnet keys: 44 passed, including every adversarial contract test. 10 client deposit-flow tests fail, as they do in upstream CI.

## What a private payment reveals

| Step | Public on the ledger | Hidden |
| --- | --- | --- |
| Shield (deposit) | Depositing account, amount, time, pool | Which note was created for whom |
| Private send | That the submitting account made a pool transaction, time, fee payer | **Recipient and amount** |
| Withdraw | Receiving account, amount, time | Which deposit paid for it |

Also public or linkable:
- registration in the public-key registry (permanent, opt-in);
- RPC request metadata;
- timing and amount correlation in a small anonymity set.

Full statement: [PRIVACY-MODEL.md](PRIVACY-MODEL.md).

## Running the pool locally

A local Stellar network is the place to develop against the pool before touching Testnet.

```bash
docker run -d --rm --name sb-local-stellar -p 8000:8000 docker.io/stellar/quickstart:latest --local --enable rpc
# upstream deploy script, building from the pinned source
git clone https://github.com/NethermindEth/stellar-private-payments && cd stellar-private-payments
git checkout 25f64658e5c26e0f7aac4b35e68f0fed1507cb83
deployments/scripts/deploy.sh local --help
```

On 2026-11-30 the pinned pool, verifier, ASP contracts and key registry were deployed to a local quickstart (code hashes identical to Testnet). The upstream CLI then ran register, deposit, private transfer, scan and withdraw end to end, about 75 s per step, using the released circuit bundle. The transfer's on-chain envelope names the payer and no recipient. A reproducible script for this (`scripts/spp_local_e2e.sh`) is Phase 1's first task.

## Repository layout

```text
integrations/
  privacy-dependency-lock.v2.json   canonical lock
  evidence/                         recorded proofs and the passkey-deposit test
  stellar-private-payments/         Personal rail notes
  confidential-tokens/              Business rail notes (later)
scripts/
  verify_privacy_dependency_lock.py (+ tests)
  reproduce_spp_pool.sh
deployments/testnet/                historical records of removed StealthBridge deployments
PRIVACY-MODEL.md                    canonical privacy model for all repositories
```

## Toolchain

| Tool | Version | Why |
| --- | --- | --- |
| Rust | 1.97.1 (`rust-toolchain.toml`, with `wasm32v1-none`) | What the pinned pool was built with |
| soroban-sdk | 28.0.0 | Pool dependency at the pin |
| Stellar CLI | 30.0.1 (release asset sha256 `48c70074…`) | Builds and deploys the pinned release |
| Python | 3.11+ | Lock verifier |

## Rules for changes

- No StealthBridge-authored circuits, verifiers or trusted setups for anything that carries value.
- Deploying, upgrading, extending, restoring or calling an admin function on any Stellar contract needs an explicit owner decision for that exact operation. Simulation and RPC reads are fine.
- Testnet user operations (deposit, private transfer, withdraw) use disposable test keys and test assets only, and every transaction hash is recorded.
- A lock change comes with matching evidence or script changes, and passes `--live` and `--sources`.
- Never touch mainnet.

## Roadmap

See [ROADMAP.md](ROADMAP.md):
- **Phase 1:** a scripted local end-to-end run, then the same flow on the Testnet EURC pool with disposable keys.
- **Phase 1b:** lock the OpenZeppelin passkey-account artifacts.
- **Phase 5:** a USDC pool or production partner, a multi-party trusted setup and an independent audit before any mainnet discussion.

## Contributing, security, license

- [CONTRIBUTING.md](CONTRIBUTING.md): checks and rules.
- [SECURITY.md](SECURITY.md): report vulnerabilities privately through GitHub security advisories. Upstream issues go to their maintainers too.
- [Code of Conduct](CODE_OF_CONDUCT.md).
- MIT [license](LICENSE). Upstream: Stellar Private Payments (Apache-2.0; circomlib LGPL-3.0; circuit tooling GPL-3.0 notices), OpenZeppelin Stellar Contracts (MIT).

Related: [Frontend](https://github.com/stealthbridge-labs/stealthbridge-frontend) · [SDK](https://github.com/stealthbridge-labs/stealthbridge-sdk) · [Backend](https://github.com/stealthbridge-labs/stealthbridge-backend) · [Organisation](https://github.com/stealthbridge-labs)
