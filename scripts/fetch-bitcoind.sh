#!/usr/bin/env bash
# fetch-bitcoind.sh — extract ready-to-run bitcoind + bitcoin-cli from the
# official nightly Docker image `bitcoin/bitcoin:master` (rebuilt ~daily).
#
# The image is nix-built: binaries live in /bin and their shared-library
# closure in /nix/store. Binaries carry absolute RPATHs into /nix/store, so
# we ship the nix closure too — no libevent/zmq/capnp apt-installs needed.
#
# Usage: fetch-bitcoind.sh [IMAGE] [DEST]
#   IMAGE  default: bitcoin/bitcoin:master
#   DEST   default: $PWD/bitcoind-bin   (gets bin/ and nix/)
#
# Outputs (for GitHub Actions $GITHUB_ENV):
#   BITCOIND_EXE=<dest>/bin/bitcoind
#   BITCOIN_CLI_EXE=<dest>/bin/bitcoin-cli
set -euo pipefail

IMAGE="${1:-bitcoin/bitcoin:master}"
DEST="${2:-$PWD/bitcoind-bin}"

command -v docker >/dev/null || { echo "docker required" >&2; exit 1; }

echo ">> pulling $IMAGE"
docker pull --platform linux/amd64 "$IMAGE"

cid=$(docker create "$IMAGE")

echo ">> exporting filesystem"
TAR="$(mktemp /tmp/bitcoind-master.XXXXXX.tar)"
trap 'rm -f "$TAR"; docker rm -f "$cid" >/dev/null 2>&1 || true' EXIT
docker export "$cid" -o "$TAR"

rm -rf "$DEST"
mkdir -p "$DEST"

echo ">> extracting bin/ + nix closure"
tar -xf "$TAR" -C "$DEST" bin nix

# Binaries carry ABSOLUTE INTERP/RPATHs into /nix/store, so the closure must
# exist at the real absolute path /nix — a temp-dir copy is not enough.
echo ">> materializing closure at absolute /nix"
if [ "$(id -u)" = "0" ]; then
  mkdir -p /nix && cp -a "$DEST/nix/." /nix/
else
  sudo mkdir -p /nix && sudo cp -a "$DEST/nix/." /nix/
fi

# NOTE: no LD_LIBRARY_PATH — with the closure at /nix, INTERP and RUNPATH
# cover every lookup; an env lib path would poison the runner's own
# binaries (loader consults it first) and is what killed cleanup in run #3.

# Sanity: report versions (fails the job if binaries are broken)
"$DEST/bin/bitcoind" -version
"$DEST/bin/bitcoin-cli" -version

if [ -n "${GITHUB_ENV:-}" ]; then
  {
    echo "BITCOIND_EXE=$DEST/bin/bitcoind"
    echo "BITCOIN_CLI_EXE=$DEST/bin/bitcoin-cli"
    echo "BITCOIND_BIN_DIR=$DEST/bin"
  } >> "$GITHUB_ENV"
fi
echo ">> bitcoind ready at $DEST/bin"
