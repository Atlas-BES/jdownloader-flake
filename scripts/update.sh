#!/usr/bin/env bash
# Refresh sources.nix from the upstream JDownloader 2 launcher jar.
#
# Usage: ./scripts/update.sh
#
# JDownloader has no versioned releases: installer.jdownloader.org/JDownloader.jar
# is overwritten in place. We therefore use the jar's build date (newest zip
# entry timestamp) as the version, and a content hash to detect changes.
set -euo pipefail

cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."

SOURCES=sources.nix
URL=https://installer.jdownloader.org/JDownloader.jar

for cmd in curl unzip nix sed; do
  command -v "$cmd" >/dev/null 2>&1 || {
    echo "update.sh: missing dependency: $cmd" >&2
    exit 1
  }
done

tmpdir=$(mktemp -d)
trap 'rm -rf "$tmpdir"' EXIT

echo "Downloading $URL ..." >&2
curl --fail --silent --show-error --location \
  --retry 3 --retry-delay 2 --retry-all-errors \
  --connect-timeout 20 --output "$tmpdir/JDownloader.jar" "$URL"

# Build date: the newest timestamp among the jar's zip entries. Use zipinfo's
# sortable "-T" format (YYYYMMDD.HHMMSS): `unzip -l` is not portable because
# Debian/Ubuntu patch it to print ISO dates while upstream Info-ZIP uses
# MM-DD-YYYY.
version=$(
  LC_ALL=C unzip -Z -T "$tmpdir/JDownloader.jar" |
    awk '{
           for (i = 1; i <= NF; i++)
             if ($i ~ /^[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]\.[0-9][0-9][0-9][0-9][0-9][0-9]$/) {
               print substr($i, 1, 4) "-" substr($i, 5, 2) "-" substr($i, 7, 2)
               break
             }
         }' |
    sort |
    tail -n 1
)
[[ -n $version ]] || {
  echo "update.sh: could not determine the jar's build date" >&2
  exit 1
}

hash=$(nix hash file --sri "$tmpdir/JDownloader.jar")

current_version=$(sed -n 's/^  version = "\(.*\)";$/\1/p' "$SOURCES")
current_hash=$(sed -n 's/^  hash = "\(.*\)";$/\1/p' "$SOURCES")

if [[ $version == "$current_version" && $hash == "$current_hash" ]]; then
  echo "Already up to date ($version, $hash)" >&2
  exit 0
fi

echo "Updating: $current_version -> $version" >&2
echo "  old hash: $current_hash" >&2
echo "  new hash: $hash" >&2

sed -i \
  -e "s|^  version = \".*\";|  version = \"$version\";|" \
  -e "s|^  hash = \".*\";|  hash = \"$hash\";|" \
  "$SOURCES"

if ! grep -qF "version = \"$version\"" "$SOURCES" ||
  ! grep -qF "hash = \"$hash\"" "$SOURCES"; then
  echo "update.sh: failed to rewrite $SOURCES" >&2
  exit 1
fi

echo "Updated $SOURCES to $version" >&2