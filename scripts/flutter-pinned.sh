#!/usr/bin/env bash
# Runs the Flutter version pinned in citta/mise.toml (issue #153).
#
# Usage: scripts/flutter-pinned.sh <flutter args...>
#   e.g. scripts/flutter-pinned.sh test
#
# Resolves flutter through mise from citta/, so citta/mise.toml's pin wins
# over any global mise config, then refuses to run unless the resolved
# Flutter reports exactly the pinned version. CI's flutter-version values in
# .github/workflows/ci.yml must match the same pin; the test in
# citta/test/platform/flutter_version_pin_test.dart enforces that.
#
# Uses only bash builtins apart from mise, so it runs with a minimal PATH.
# Call it by its real path (not through a symlink): it finds citta/ next to
# its own scripts/ directory.

set -uo pipefail
# A caller's CDPATH would make `cd` below print, or pick another citta/.
unset CDPATH

script_dir="${BASH_SOURCE[0]%/*}"
[[ "$script_dir" == "${BASH_SOURCE[0]}" ]] && script_dir=.
app_dir="$(cd "$script_dir/../citta" && pwd)" || {
  echo "flutter-pinned: cannot find the citta/ app directory" >&2
  exit 1
}
mise_toml="$app_dir/mise.toml"

die() {
  echo "flutter-pinned: $*" >&2
  exit 1
}

# The pin is the `flutter = "<version>"` key of the [tools] table. mise also
# accepts a channel suffix (3.44.5-stable); Flutter reports the bare version.
pin=""
if [[ -f "$mise_toml" ]]; then
  table_re='^[[:space:]]*\[([^]]*)\]'
  pin_re='^[[:space:]]*flutter[[:space:]]*=[[:space:]]*"([^"]+)"'
  table=""
  while IFS= read -r line || [[ -n "$line" ]]; do
    if [[ "$line" =~ $table_re ]]; then
      table="${BASH_REMATCH[1]}"
      table="${table#"${table%%[![:space:]]*}"}"   # trim, as TOML allows [ tools ]
      table="${table%"${table##*[![:space:]]}"}"
    elif [[ "$table" == tools && "$line" =~ $pin_re ]]; then
      pin="${BASH_REMATCH[1]%-stable}"
      break
    fi
  done < "$mise_toml"
fi
[[ -n "$pin" ]] || die "no flutter = \"<version>\" pin in the [tools] table of $mise_toml (use that exact form: a double-quoted x.y.z string)"

command -v mise >/dev/null 2>&1 ||
  die "mise is not installed; it is needed to run the Flutter $pin pinned in $mise_toml (https://mise.jdx.dev)"

# Resolve the binary once, from citta/ so its mise.toml applies, then check
# and run that same binary from the caller's directory (so relative path
# arguments keep working). `mise which` doesn't auto-install, so a missing
# SDK fails fast here instead of downloading silently.
# Only stdout is the path; mise's stderr (warnings, notices) passes through.
if ! flutter_bin="$(cd "$app_dir" && mise which flutter)"; then
  die "mise could not find Flutter $pin; run 'mise install' (and 'mise trust' if asked) from $app_dir"
fi

version_json="$("$flutter_bin" --version --machine)" ||
  die "could not run $flutter_bin --version"

actual=""
version_re='"frameworkVersion"[[:space:]]*:[[:space:]]*"([^"]+)"'
[[ "$version_json" =~ $version_re ]] && actual="${BASH_REMATCH[1]}"

if [[ "$actual" != "$pin" ]]; then
  die "mise resolved Flutter ${actual:-<unknown>} but $mise_toml pins $pin (the version CI uses; the pin must be an exact x.y.z). Run 'mise install' and 'mise trust' from $app_dir; don't fall back to another flutter"
fi

# Apply the rest of citta/mise.toml's environment (java = "17" sets PATH and
# JAVA_HOME for Gradle), still running from the caller's directory.
# Fail loudly if the pinned Java is missing: `mise env` only warns, and
# Gradle would then run on whatever Java happens to be around.
(cd "$app_dir" && mise which java >/dev/null) ||
  die "mise could not find the Java pinned in $mise_toml; run 'mise install' from $app_dir"
mise_env="$(cd "$app_dir" && mise env -s bash)" ||
  die "could not read mise's environment for $app_dir"
eval "$mise_env" || die "could not apply mise's environment for $app_dir"

exec "$flutter_bin" "$@"
