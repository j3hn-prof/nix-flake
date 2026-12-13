#!/usr/bin/env bash
set -euo pipefail

root="$(git rev-parse --show-toplevel)"
cd "$root"

pkg_dir="${root}@relDir@"
fake_hash="sha256-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA="
cache_dir="$(mktemp -d)"
log="$(mktemp)"
trap 'rm -rf "$cache_dir" "$log"' EXIT

echo "==> Resolving dependencies in $pkg_dir/package.json"
if ! (
  cd "$pkg_dir"
  npm install --package-lock-only --ignore-scripts --legacy-peer-deps \
    --no-audit --no-fund --cache "$cache_dir"
) >"$log" 2>&1; then
  cat "$log" >&2
  exit 1
fi

echo "==> Checking npmDepsHash"
current_hash="$(sed -nE 's/.*npmDepsHash = "([^"]*)";.*/\1/p' "$pkg_dir/default.nix")"
if [[ -z "$current_hash" ]]; then
  sed -i -E "s|npmDepsHash = \"[^\"]*\";|npmDepsHash = \"$fake_hash\";|" "$pkg_dir/default.nix"
fi
git add "$pkg_dir/package.json" "$pkg_dir/package-lock.json" "$pkg_dir/default.nix"

if nix build .#pi-extensions --no-link >"$log" 2>&1; then
  echo "==> Dependencies unchanged; lockfile is up to date."
  exit 0
fi

new_hash="$(sed -nE 's/.*got:[[:space:]]+(sha256-[A-Za-z0-9+/=]+).*/\1/p' "$log" | head -n1)"
if [[ -z "$new_hash" ]]; then
  echo "error: build failed for an unexpected reason:" >&2
  cat "$log" >&2
  exit 1
fi

sed -i -E "s|npmDepsHash = \"[^\"]*\";|npmDepsHash = \"$new_hash\";|" "$pkg_dir/default.nix"
git add "$pkg_dir/default.nix"

echo "==> Verifying build with $new_hash"
nix build .#pi-extensions --no-link
echo "==> Done. Ready to rebuild and commit the changes in $pkg_dir."
