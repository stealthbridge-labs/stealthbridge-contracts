# Stellar Private Payments (Personal rail)

Upstream: [NethermindEth/stellar-private-payments](https://github.com/NethermindEth/stellar-private-payments), pinned in [`../privacy-dependency-lock.v2.json`](../privacy-dependency-lock.v2.json) (`personal-shielded-pool`).

- **Pin:** deployment commit `25f64658`, CLI release `cli-v0.4.0`, circuits `circuits-v0.7`, npm client `stellar-private-payments@0.4.0` (integrity recorded; not yet tied to a source commit upstream).
- **Testnet:** pools for XLM and EURC, three Groth16 verifiers, ASP membership and non-membership trees, a public-key registry. Operated by Nethermind.
- **Release:** Testnet with test assets enabled; mainnet NO_GO.
- **Evidence:** a proof from the released proving key is accepted by the live verifier (simulation), and tampered inputs are refused ([`../evidence/nethermind-policy-b-testnet-verifier.v1.json`](../evidence/nethermind-policy-b-testnet-verifier.v1.json)); an OpenZeppelin passkey account can authorise a deposit ([`../evidence/oz-passkey-pool-authorization.v1.json`](../evidence/oz-passkey-pool-authorization.v1.json)); the pool code rebuilds byte-for-byte (`../../scripts/reproduce_spp_pool.sh`).
- **Integration rule:** never call a verifier directly; it accepts non-canonical public inputs that the pool rejects before verifying.
- **Known upstream gaps:** client deposit-flow tests (`pool_execute`) fail at the pin, upstream CI included; RPC events expire after about seven days, so a durable event archive (the upstream bootnode) is needed.

What the rail hides and reveals: [PRIVACY-MODEL.md](../../PRIVACY-MODEL.md).
