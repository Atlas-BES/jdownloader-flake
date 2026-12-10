#!/usr/bin/env bash
# JDownloader 2 wrapper.
#
# JDownloader is self-updating: the launcher jar must live in a writable
# directory because the updater replaces Core.jar and unpacks native libraries
# next to it. The copy in the Nix store is only the seed.
set -euo pipefail

data_home="${XDG_DATA_HOME:-${HOME:-/tmp}/.local/share}"
state_dir="${JDOWNLOADER_HOME:-$data_home/jdownloader}"
jar="$state_dir/JDownloader.jar"

# (Re)seed the launcher if it is missing or corrupt (e.g. an interrupted
# self-update left a truncated jar behind).
if ! @unzip@/bin/unzip -tqq "$jar" >/dev/null 2>&1; then
  rm -rf "$jar" "$state_dir/Core.jar" "$state_dir/update" "$state_dir/tmp"
  mkdir -p "$state_dir"
  cp '@sourceJar@' "$jar"
  chmod u+w "$jar"
fi

export JAVA_HOME='@jre@'
export PATH='@runtimePath@'${PATH:+:"$PATH"}

# shellcheck disable=SC2086 # JDOWNLOADER_JVM_OPTS is intentionally split.
exec '@jre@/bin/java' @headless@ ${JDOWNLOADER_JVM_OPTS:-} -jar "$jar" "$@"