# Stellar Private Payments (Personal rail)

Upstream: [NethermindEth/stellar-private-payments](https://github.com/NethermindEth/stellar-private-payments), pinned in [`../privacy-dependency-lock.v2.json`](../privacy-dependency-lock.v2.json) (`personal-shielded-pool`).

- **Pin:** `95f1e45`, tagged both `cli-v0.5.0` and `circuits-v0.8`; npm client `stellar-private-payments@0.5.0` (integrity recorded; npm SLSA provenance binds it to the same commit). Re-pinned on 2026-12-01 from `25f64658`, whose released client (0.4.0) predates the post-quantum note keys its registry requires.
- **Testnet:** pools for XLM and EURC, three Groth16 verifiers, ASP membership and non-membership trees, a public-key registry. Operated by Nethermind.
- **Release:** Testnet with test assets enabled; mainnet NO_GO.
- **Evidence:** a proof from the released proving key is accepted by the live verifier (simulation), and tampered inputs are refused ([`../evidence/nethermind-policy-b-testnet-verifier.v1.json`](../evidence/nethermind-policy-b-testnet-verifier.v1.json)); an OpenZeppelin passkey account can authorise a deposit ([`../evidence/oz-passkey-pool-authorization.v1.json`](../evidence/oz-passkey-pool-authorization.v1.json)); the pool code rebuilds byte-for-byte (`../../scripts/reproduce_spp_pool.sh`); register, shield, private send, scan and withdraw run end to end (`../../scripts/spp_e2e.sh`). The proof evidence file predates the new pin.
- **Integration rule:** never call a verifier directly; it accepts non-canonical public inputs that the pool rejects before verifying.
- **Known upstream gaps:** RPC events expire after about seven days, so a durable event archive (the upstream bootnode) is needed; there is no USDC pool on Testnet.

What the rail hides and reveals: [PRIVACY-MODEL.md](../../PRIVACY-MODEL.md).
