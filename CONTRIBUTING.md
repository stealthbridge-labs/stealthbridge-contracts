# Contributing

Thanks for helping. Read the [roadmap](ROADMAP.md) and the [privacy model](https://github.com/stealthbridge-labs/stealthbridge-contracts/blob/main/PRIVACY-MODEL.md) first: StealthBridge is private stablecoin payments on Stellar, and work that does not move a private payment forward is not a priority.

## Checks

Run the full gate before you push; `main` deploys automatically.

```bash
python3 -m unittest discover -s scripts -p 'test_*.py'
python3 scripts/verify_privacy_dependency_lock.py
python3 scripts/verify_privacy_dependency_lock.py --sources
scripts/reproduce_spp_pool.sh   # Stellar CLI 30.0.1
```

## Rules

- No StealthBridge-authored circuits, verifiers or trusted setups for anything that carries value.
- Deploying, upgrading, extending or any admin call on a Stellar contract needs explicit owner approval. Simulation and RPC reads are fine.
- Keep the lock the single source of truth; a lock change needs a matching evidence or script change.
- One concern per commit, with real tests. A fix for a finding comes with a regression test that fails on the old code where practical.
- Conventional Commits (`feat(scope):`, `fix(scope):`, `security(scope):`), explaining why.
- Never commit secrets, `.env` files, keys, notes, witnesses or customer data.
- Keep error codes stable: append new variants, never renumber.

See also the [Code of Conduct](CODE_OF_CONDUCT.md).
