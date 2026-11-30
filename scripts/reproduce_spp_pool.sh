#!/usr/bin/env bash
# Rebuild the pinned Stellar Private Payments pool contracts from upstream
# source with the pinned toolchain (Stellar CLI 30.0.1, Rust from upstream's
# rust-toolchain.toml) and require byte-identical WASM to the Testnet code
# recorded in the canonical privacy lock. Read-only: fetches public source,
# builds locally, never signs or deploys.
#
#   scripts/reproduce_spp_pool.sh [work-dir]
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
LOCK="$ROOT/integrations/privacy-dependency-lock.v2.json"
WORK="${1:-$(mktemp -d)}"
mkdir -p "$WORK"
read -r COMMIT CLI <<<"$(python3 -I - "$LOCK" <<'PY'
import json, sys
rail = json.load(open(sys.argv[1]))["rails"]["personal-shielded-pool"]
print(rail["upstream"]["deploymentCommit"], rail["toolchain"]["stellarCli"].split("#")[0])
PY
)"
have="$(stellar --version | head -1)"
case "$have" in "stellar $CLI "*) ;; *) echo "need Stellar CLI $CLI, have: $have" >&2; exit 1;; esac

if [ ! -d "$WORK/.git" ]; then
  git -C "$WORK" init -q
  git -C "$WORK" remote add origin https://github.com/NethermindEth/stellar-private-payments.git
fi
git -C "$WORK" fetch -q --depth 1 origin "$COMMIT"
git -C "$WORK" checkout -q --detach FETCH_HEAD
test "$(git -C "$WORK" rev-parse HEAD)" = "$COMMIT"

OUT="$WORK/target/sb-reproduce"
mkdir -p "$OUT"
for package in pool pool-gvk; do
  (cd "$WORK" && stellar contract build --manifest-path Cargo.toml --out-dir "$OUT" --optimize --package "$package" >/dev/null)
done

python3 -I - "$LOCK" "$OUT" <<'PY'
import hashlib, json, sys
from pathlib import Path
lock, out = json.load(open(sys.argv[1])), Path(sys.argv[2])
pools = [c for c in lock["rails"]["personal-shielded-pool"]["testnetDeployment"]["contracts"] if c["role"] == "pool"]
expected = {"pool.wasm": {c["wasmSha256"] for c in pools if c["gvk"] == "off"},
            "pool_gvk.wasm": {c["wasmSha256"] for c in pools if c["gvk"] != "off"}}
failed = False
for name, want in expected.items():
    assert len(want) == 1, f"lock has {len(want)} code hashes for {name}"
    got = hashlib.sha256((out / name).read_bytes()).hexdigest()
    ok = got in want
    failed |= not ok
    print(f"{'OK ' if ok else 'BAD'} {name} {got} (lock {next(iter(want))})")
sys.exit(1 if failed else 0)
PY
echo "SPP pool reproduced byte-for-byte at $COMMIT"
