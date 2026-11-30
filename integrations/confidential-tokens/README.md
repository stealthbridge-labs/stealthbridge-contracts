# OpenZeppelin Confidential Token (Business rail, later)

Upstream: OpenZeppelin `stellar-contracts` v0.8.0, crate `stellar-confidential`, pinned in [`../privacy-dependency-lock.v2.json`](../privacy-dependency-lock.v2.json) (`business-confidential-token`).

Hides amounts and balances; counterparties stay public; registered auditors can decrypt amounts. Noir + UltraHonk, no trusted setup.

Status: **not built.** There is no official client implementation (a specification with conformance vectors only) and no known Testnet deployment. Per the workspace plan it is an optional rail for businesses whose counterparties may be known, built only after the Personal rail works end to end. Mainnet NO_GO.
