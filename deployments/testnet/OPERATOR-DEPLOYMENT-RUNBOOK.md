# Testnet governance-contract deployment ceremony (operator approval required)

> **Release update, 17 October 2026:** This original prospective ceremony
> has been completed for the three public governance contracts with
> `operator_local` as both Testnet signer and administrator. See the
> [on-chain verification and transaction receipts](VERIFIED-GOVERNANCE-RELEASE-2026-10-17.md).
> The older `not-deployed` statements below are a historical runbook baseline,
> not a claim about the live Testnet ledger. Further upgrades or Mainnet
> activity require separate reviews and authorization.

**Status: not deployed.** This is a reviewed sequence for a future, explicit
operator-approved Testnet deployment. The scripts here do **not** perform
uploads, contract deployment, key generation, account funding, signing, or
financial operations. Current manifests and public APIs must remain
`not-deployed` until independent on-chain attestation succeeds.

## Before using a wallet

Use a dedicated, funded **Stellar Testnet** administration account, with
separate organizational custody approvals. The public account must be a
checksum-valid classic `G...` address. **Never supply or commit** a Stellar
secret (`S...`), seed phrase, key export, Freighter recovery phrase or
hardware-wallet credential to the repository, any API endpoint, CI, Vercel
environment, or chat. Do not confuse website **Connect Freighter** with
authorization to deploy contracts: the frontend is intentionally read-only.

If an approved external signer will be used, configure its identity in the
operator's own Stellar CLI or use [Stellar Lab](https://lab.stellar.org/)
with explicit transaction approval. Signing belongs on the operator's device.

## Step 1: reproduce and verify the artifacts

Check out the *exact* reviewed source commit whose CI artifact was approved.
Use the pinned Rust 1.91.0, Soroban SDK 27.0.6 and Stellar CLI 27.1.0
toolchain recorded in the repository CI. Do not silently upgrade the protocol
toolchain immediately before an irreversible deployment.

```sh
python3 scripts/artifacts.py
python3 scripts/verify_artifacts.py
python3 scripts/validate_manifest.py
python3 scripts/preflight_testnet.py
```

The artifact verifier expects three WASM files and their three extracted
interfaces, complete SHA-256 checksums and clean-tree provenance. A valid local
hash is **not** proof of an on-chain deployment. Preserve the CI artifact
archive before funding or signing anything.

## Step 2: check the actual Testnet (read-only)

Set `STELLAR_RPC_URL` securely as an environment variable. Use a newly
rotated provider credential; avoid placing secret-bearing RPC URLs in shell
history or command arguments. For an operator whose public address is stored
in `TESTNET_ADMIN_PUBLIC`, verify:

```sh
python3 scripts/preflight_testnet.py \
  --operator "$TESTNET_ADMIN_PUBLIC" \
  --rpc-url-env STELLAR_RPC_URL
```

This checks RPC `getNetwork`, `getLatestLedger`, the exact Stellar
Testnet network passphrase, minimum contract protocol, ledger hash and
maximum age. It performs **no wallet request** and does not establish
account funding or contract authenticity.

## Step 3: explicit signing/deployment (not automated here)

Only after written operator approval and security review, deploy in this
dependency order with a locally controlled signer and **review each
transaction envelope before approval**:

1. `corridor-registry` — constructor `admin` set to the reviewed
   Testnet administrator G-address; record the returned contract C-address
   and transaction hash from the actual network
2. `policy-registry` — constructor `admin` set to the reviewed
   administrator; record real chain evidence
3. `governance-gate` — constructor `admin`, `corridor_registry`,
   `policy_registry`; both references must exactly match the *already
   attested* deployed registry instances

The official Stellar CLI supports `stellar contract deploy --wasm ...`,
`--source-account <locally-configured-signer>`, `--network testnet`,
and `-- <constructor-args>`. Check the exact pinned CLI
`stellar contract deploy --help` before executing. A connected webpage
Freighter account is **not** passed as an authorized source.

**Deploying an immutable-address gate with the wrong dependency address
requires a new gate deployment.** Do not use test-only C-addresses in
the constructor.

## Step 4: independently attest each deployment

Use a separate reviewer, RPC source and/or Stellar Lab contract explorer to
verify the Testnet network passphrase, successful deployment transactions,
contract StrKey checksum, actual WASM bytes/hash, extracted interfaces,
constructor-bound dependency addresses, administrator state, and TTL. Compare
the three WASM and ABI hashes with `artifacts/provenance.json`.

For a signed, already-deployed Testnet installation, create a **local** JSON
file containing the actual three contract addresses under keys
`corridor-registry`, `policy-registry`, and `governance-gate`, then run:

```sh
python3 scripts/verify_onchain_wasm.py --contracts-file YOUR_LOCAL_CONTRACT_IDS.json
```

This command uses read-only `stellar contract fetch --network testnet`
invocations and checks byte-for-byte WASM equality against the pinned
artifacts. It never requests a signer. Confirm your local Stellar CLI
`testnet` network configuration independently before trusting the fetch.
Bytecode equality alone **does not verify** successful deploy transactions,
admin state, or governance-gate constructor bindings; those require separate
independent on-chain reads and reviewed evidence.
The current older `deployments/testnet/manifest.json` validator supports
local consistency checks and does not certify three on-chain deployments.
**Do not** mark it `deployed` until an updated, independently reviewed
three-contract attestation schema is present and verified in contracts,
backend, SDK, and frontend. A successful contract deploy must not
automatically enable corridor flags or payment capabilities.

## Step 5: gated read-only rollout

After independent on-chain verification, update the canonical manifest and
its pin in backend/SDK, then add RPC-backed contract inspection to backend
and frontend. Verify real `get_admin`, `is_paused`,
`is_enabled`, `get_rule`, and `public_flags_allow` results.

Keep `payment_execution_enabled=false` and fiat payout disabled until
separate audit, privacy proof, issuer/asset, signing authorization,
organization permissions, quote and settlement reviews are complete.

References: [Stellar CLI deployment](https://developers.stellar.org/docs/tools/cli/cookbook/upload-deploy)
and [Stellar Lab contract explorer](https://developers.stellar.org/docs/tools/lab/smart-contracts/contract-explorer).

## Troubleshooting and read-only verification (Stellar CLI v27.1.0)

These commands are **read-only**. They do not sign, submit, deploy, or mutate
state. Use them to inspect a deployed Testnet contract and compare it with the
pinned release artifacts. Replace contract IDs, output paths, and artifact paths
with values for the release you are verifying.

### Reproducible `stellar contract fetch` (WASM byte verification)

Fetch deployed WASM bytes from Testnet and compare the SHA-256 digest to the
pinned artifact:

```sh
# Example: CorridorRegistry from VERIFIED-GOVERNANCE-RELEASE-2026-10-17.md
stellar contract fetch \
  --id CDS6HBE6YJSZTRG3VR2HLCNHWJZMKB43BLFFEHEH3Z76WXAF46LW7JOB \
  --network testnet \
  --out-file /tmp/corridor-registry.testnet.wasm

sha256sum /tmp/corridor-registry.testnet.wasm
# Expected for 130c577e release artifact:
# 588d17f99850272f2f18e6ee407d94329b4f8ae415c2f6b71993cf59f4139099
```

Repeat for each contract in the release record. A byte-for-byte/sha256 match
confirms the deployed WASM bytes match the pinned artifact; it does **not** by
itself prove deployment transaction success, admin state, constructor bindings,
or live TTL.

### Reproducible `stellar contract invoke` (read-only state checks)

Use `--send=no` to simulate read-only contract calls without submitting a
transaction. Configure the Testnet network in Stellar CLI. `--source-account`
accepts a **public** `G...` address for a simulation: Stellar CLI v27.1.0 builds
and simulates the transaction without signing, so **no secret key and no local
signing identity are required** for these calls. The examples below use the
public administrator address from `TESTNET_ADMIN_PUBLIC`; substitute any funded
public Testnet address if you do not hold that one.

```sh
# CorridorRegistry admin (read-only simulation)
stellar contract invoke \
  --id CDS6HBE6YJSZTRG3VR2HLCNHWJZMKB43BLFFEHEH3Z76WXAF46LW7JOB \
  --network testnet \
  --source-account "$TESTNET_ADMIN_PUBLIC" \
  --send=no \
  -- \
  get_admin

# CorridorRegistry pause state
stellar contract invoke \
  --id CDS6HBE6YJSZTRG3VR2HLCNHWJZMKB43BLFFEHEH3Z76WXAF46LW7JOB \
  --network testnet \
  --source-account "$TESTNET_ADMIN_PUBLIC" \
  --send=no \
  -- \
  is_paused

# GovernanceGate constructor-bound dependencies
stellar contract invoke \
  --id CD2KIMDRYJMKGO5SMIBOQP6ADPW5I4THNZFGXWYLIPGSXAI5NRXVAPKV \
  --network testnet \
  --source-account "$TESTNET_ADMIN_PUBLIC" \
  --send=no \
  -- \
  corridor_registry

stellar contract invoke \
  --id CD2KIMDRYJMKGO5SMIBOQP6ADPW5I4THNZFGXWYLIPGSXAI5NRXVAPKV \
  --network testnet \
  --source-account "$TESTNET_ADMIN_PUBLIC" \
  --send=no \
  -- \
  policy_registry
```

Confirm the flag shape against the pinned CLI before relying on it:
`stellar contract invoke --help` on v27.1.0 lists `--source-account`, and a
simulation with a public address returns values without a wallet prompt.

Compare returned values with the reviewed release record (for example,
`deployments/testnet/VERIFIED-GOVERNANCE-RELEASE-2026-10-17.md` and the
machine-readable evidence JSON). If the CLI reports a different function name,
check the contract interface in the pinned artifacts for that release.

### Common errors and interpretations

| Symptom | Likely cause | What to do |
| --- | --- | --- |
| `stellar contract fetch` fails with contract/code not found, missing ledger entry, or archive-related errors | Contract instance/code TTL expired or entry is not available from the configured RPC/archive | Confirm contract ID and `--network testnet`; check RPC/provider archive retention; restore/extend TTL through an authorized, reviewed operation only if appropriate. Do not treat missing entries as proof the contract was never deployed. |
| `stellar contract invoke` simulation fails with missing/archived storage or TTL errors | Contract instance or relevant storage entries expired | Inspect the entry and its TTL through the configured **Soroban RPC**, not Horizon: Horizon serves transaction and ledger history and does not expose contract instance/storage ledger entries or their live-until ledgers. Query `getLedgerEntries` against `STELLAR_RPC_URL` with the contract instance and storage keys and compare each entry's `liveUntilLedgerSeq` with `getLatestLedger`; that distinguishes an expired entry from an RPC or archive problem. Horizon cannot answer this question. Read-only simulation cannot extend TTL. |
| Horizon and RPC show different ledgers, tx states, or missing results | Horizon/RPC provider mismatch, lag, different network, or stale endpoint | Confirm both endpoints target Stellar Testnet passphrase `Test SDF Network ; September 2015`; compare latest ledger/tx hash on multiple trusted sources; retry after sync. Do not mix Mainnet and Testnet endpoints. Use Horizon/explorers for transaction and contract-ID checks, and the Soroban RPC for contract entry state and TTL. |
| Fetched WASM SHA-256 does not match pinned artifact | Wrong contract ID, wrong network, wrong artifact/release, or unexpected deployed code | Recheck contract ID from the release record; confirm `--network testnet`; verify you are comparing against the exact pinned artifact for that source commit. Treat mismatches as a release-verification failure until explained. |
| `invoke` returns unexpected admin/registry address | Wrong contract ID, wrong release, stale local record, or unreviewed contract state | Compare against the reviewed release evidence and constructor bindings; independently verify with explorer/RPC reads before trusting the deployment. |
| CLI cannot find network or identity | Local Stellar CLI config missing/incorrect | Inspect local CLI config (`stellar network ls`, `stellar keys ls`) and use the pinned CLI version when reproducing a historical release. Never place secret keys in repo files or commands committed to shell history. |
