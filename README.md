<div align="center"><img src="assets/stealthbridge-logo.svg" alt="StealthBridge" width="560" /></div>

# StealthBridge contracts

StealthBridge is open-source financial infrastructure on Stellar for private cross-border stablecoin payments. People and businesses send USDC and EURC without exposing who paid whom or how much on the public ledger, using zero-knowledge proofs and passkey smart accounts.

This repository does not write its own privacy contracts. It pins, verifies and reproduces the upstream contracts StealthBridge depends on:

- **Stellar Private Payments** (Nethermind): the shielded pool, its Groth16 verifiers, association-set (ASP) contracts and public-key registry.
- **OpenZeppelin `stellar-accounts` v0.8.0**: passkey smart accounts for seedless onboarding (Phase 1b).

Status: **Stellar Testnet only, test assets, unaudited upstream.** Mainnet is NO_GO. See [PRIVACY-MODEL.md](PRIVACY-MODEL.md).

## Contents

| Path | What it is |
| --- | --- |
| `integrations/privacy-dependency-lock.v2.json` | Canonical lock: upstream commits, release assets, circuit and WASM hashes, Testnet contract ids, per-network release (`testnet`, `mainnet`), blockers |
| `scripts/verify_privacy_dependency_lock.py` | Validates the lock; `--live` compares Testnet WASM, `--sources` re-hashes upstream blobs, `--live-proof` replays proof evidence against the live verifier (simulation only) |
| `scripts/reproduce_spp_pool.sh` | Rebuilds the pool from upstream source with the pinned toolchain and requires byte-identical WASM |
| `integrations/evidence/` | Recorded evidence: a real proof accepted by the live verifier; an OZ passkey account authorising a pool deposit |
| `integrations/stellar-private-payments/`, `integrations/confidential-tokens/` | Integration notes per rail |
| `deployments/testnet/` | Historical records of earlier StealthBridge Testnet deployments (removed from source) |

## Checks

```bash
python3 -m unittest discover -s scripts -p 'test_*.py'
python3 scripts/verify_privacy_dependency_lock.py            # offline
python3 scripts/verify_privacy_dependency_lock.py --live     # Testnet WASM reads
python3 scripts/verify_privacy_dependency_lock.py --sources  # upstream blob hashes
scripts/reproduce_spp_pool.sh                                 # needs Stellar CLI 30.0.1
```

Toolchain: Rust 1.97.1 (`rust-toolchain.toml`), Stellar CLI 30.0.1, soroban-sdk 28.0.0, matching the pinned deployment.

## Related repositories

[Backend](https://github.com/stealthbridge-labs/stealthbridge-backend) · [SDK](https://github.com/stealthbridge-labs/stealthbridge-sdk) · [Frontend](https://github.com/stealthbridge-labs/stealthbridge-frontend)

[Architecture](ARCHITECTURE.md) · [Privacy model](PRIVACY-MODEL.md) · [Roadmap](ROADMAP.md) · [Security](SECURITY.md) · [Contributing](CONTRIBUTING.md) · MIT [license](LICENSE)
