# Security policy

## Scope

This repository holds the canonical privacy lock, its verifier and the reproduction script. Upstream contracts (Stellar Private Payments, OpenZeppelin) are reported to their maintainers; tell us too if StealthBridge is affected. StealthBridge runs on **Stellar Testnet with test assets only**. The shielded pool it uses is unaudited and has a single-party trusted setup; see the [privacy model](https://github.com/stealthbridge-labs/stealthbridge-contracts/blob/main/PRIVACY-MODEL.md). Never use real funds, mainnet keys, real customer data or production secrets with it.

## Reporting a vulnerability

Do not open a public issue. Use GitHub private vulnerability reporting (**Security → Report a vulnerability**) on this repository, or contact the maintainers privately. Include the affected component, reproduction steps or a test vector, the expected and observed security property, and the impact. Do not include private keys, customer data or exploits against live networks.

## Commitments

- No StealthBridge-authored circuits, verifiers or trusted setups for anything that carries value.
- Deploying, upgrading, extending or any admin call on a Stellar contract needs explicit owner approval. Simulation and RPC reads are fine.
- Keep the lock the single source of truth; a lock change needs a matching evidence or script change.
- Mainnet and real-money movement stay off until an audited pool, a multi-party trusted setup, an independent audit and an explicit owner decision.
