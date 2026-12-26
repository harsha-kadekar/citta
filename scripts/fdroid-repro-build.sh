#!/usr/bin/env bash
# Build Citta's release APK the way F-Droid's build server does, at F-Droid's
# own paths, so the result can be compared with F-Droid's build (issue #111).
# See docs/fdroid-build.md.
#
# Usage:
#   scripts/fdroid-repro-build.sh --out APK [--abi ABI] [--ref REF] [--key-properties FILE]
#
# It clones REF of this checkout into $CITTA_BUILD_ROOT/com.hkadekar.citta,
# which must not exist yet, and Flutter into $CITTA_BUILD_ROOT/srclib/flutter
# (kept between runs, like fdroidserver's srclib). It then runs the prebuild
# and build commands of the newest enabled build entry of
# fdroid/metadata/com.hkadekar.citta.yml as committed at REF (with --abi, the
# newest one whose output is app-ABI-release.apk), the way
# fdroidserver does: joined with "; " under `bash -e -u -o pipefail`, in the
# entry's subdir, with $$flutter$$ replaced by the srclib's path and
# SOURCE_DATE_EPOCH set to REF's commit time. Finally it copies the entry's
# output APK to APK. It doesn't run fdroidserver's source scan, so files the
# scan would delete under `scandelete:` paths stay (binaries in packages'
# examples and tools, which the app build doesn't use; docs/fdroid-build.md).
#
#   --out APK              where to copy the built APK
#   --abi ABI              build the entry for this ABI (armeabi-v7a,
#                          arm64-v8a or x86_64: the recipe has one entry per
#                          ABI, issue #214). Required when the newest version
#                          has more than one entry.
#   --ref REF              commit to build (default HEAD)
#   --key-properties FILE  copy FILE to android/key.properties before
#                          building, so the release is signed with that key;
#                          the copy is removed afterwards. Without it the
#                          APK is unsigned.
#
# The APK matches F-Droid's only when the paths match F-Droid's build server:
# the default CITTA_BUILD_ROOT=/home/vagrant/build, and
# ANDROID_HOME=/opt/android-sdk (a symlink to an SDK is enough); at the
# default root any other ANDROID_HOME is refused. Elsewhere the APK matches
# only another build at the same paths. CITTA_FLUTTER_GIT (default
# https://github.com/flutter/flutter.git) is where Flutter is cloned from.
#
# Exit status: 0 on success, 1 if the build or a required tool fails, 2 on
# usage errors (bad options, a bad REF, a build dir that already exists).
set -euo pipefail

APP_ID=com.hkadekar.citta
METADATA=fdroid/metadata/$APP_ID.yml
FDROID_BUILD_ROOT=/home/vagrant/build
FDROID_SDK=/opt/android-sdk

die() { echo "error: $*" >&2; exit 2; }
fail() { echo "error: $*" >&2; exit 1; }
usage() { awk 'NR > 1 && /^#/ { sub(/^# ?/, ""); print; next } NR > 1 { exit }' "$0"; }

ref=HEAD
out=""
abi=""
key_props=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    -h|--help) usage; exit 0 ;;
    --out) [[ $# -ge 2 ]] || die "--out needs a value"; out="$2"; shift 2 ;;
    --ref) [[ $# -ge 2 ]] || die "--ref needs a value"; ref="$2"; shift 2 ;;
    --abi) [[ $# -ge 2 ]] || die "--abi needs a value"; abi="$2"; shift 2 ;;
    --key-properties)
      [[ $# -ge 2 ]] || die "--key-properties needs a value"
      key_props="$2"; shift 2 ;;
    *) die "unknown option: $1 (see --help)" ;;
  esac
done
[[ -n "$out" ]] || die "--out is required (see --help)"
[[ -z "$key_props" || -f "$key_props" ]] || die "not a file: $key_props"
[[ -z "$abi" || "$abi" =~ ^[A-Za-z0-9_-]+$ ]] || die "not an ABI name: $abi"

root="${CITTA_BUILD_ROOT:-$FDROID_BUILD_ROOT}"
[[ "$root" == /* ]] || die "CITTA_BUILD_ROOT must be an absolute path: $root"
# The recipe uses $$flutter$$ unquoted, as fdroiddata recipes do, so the path
# must not hold spaces or shell metacharacters.
[[ "$root" =~ ^[A-Za-z0-9_./+-]+$ ]] ||
  die "CITTA_BUILD_ROOT may hold only letters, digits and _ . / + -: $root"
root="${root%/}"
app_dir="$root/$APP_ID"
flutter_dir="$root/srclib/flutter"
flutter_git="${CITTA_FLUTTER_GIT:-https://github.com/flutter/flutter.git}"

repo_root=$(git -C "$(dirname "$0")" rev-parse --show-toplevel) ||
  fail "not inside a git checkout"
commit=$(git -C "$repo_root" rev-parse --verify --quiet "$ref^{commit}") ||
  die "not a commit: $ref"
metadata=$(git -C "$repo_root" show "$commit:$METADATA" 2>/dev/null) ||
  fail "$ref has no $METADATA"

# The newest enabled build entry (an entry with `disable:` is skipped), or
# with --abi the newest version's enabled entry whose output is
# app-ABI-release.apk; an older version's entry never stands in for it. The
# newest version has one entry per ABI (issue #214), so without --abi it
# prints "#several" when that version has more than one.
entry=$(printf '%s\n' "$metadata" | ABI="$abi" awk '
  function close_entry() { if (cur != "" && !off) { n++; ent[n] = cur; name[n] = vn } }
  /^  - versionName:/ {
    close_entry(); cur = $0 "\n"; off = 0
    vn = $0; sub(/^  - versionName:[[:space:]]*/, "", vn); next
  }
  /^[^ ]/ { close_entry(); cur = ""; next }
  cur != "" { if ($0 ~ /^    disable:/) off = 1; cur = cur $0 "\n" }
  END {
    close_entry()
    abi = ENVIRON["ABI"]
    if (abi != "") {
      for (i = n; i >= 1 && name[i] == name[n]; i--)
        if (match(ent[i], "\n    output:[ \t]*[^\n]*/app-" abi "-release\\.apk[ \t]*\n")) {
          printf "%s", ent[i]; exit
        }
      exit
    }
    if (n == 0) exit
    same = 0
    for (i = 1; i <= n; i++) if (name[i] == name[n]) same++
    if (same > 1) { print "#several"; exit }
    printf "%s", ent[n]
  }')
if [[ "$entry" == "#several" ]]; then
  die "the newest version in $METADATA at $ref has one build entry per ABI;" \
    "pass --abi (armeabi-v7a, arm64-v8a or x86_64)"
fi
if [[ -z "$entry" && -n "$abi" ]]; then
  die "the newest version in $METADATA at $ref has no enabled build entry" \
    "for ABI $abi (no output app-$abi-release.apk)"
fi
[[ -n "$entry" ]] || fail "$METADATA at $ref has no enabled build entry"

# The scalar `key:` of the entry.
scalar() {
  printf '%s\n' "$entry" |
    sed -n -E "s/^    $1:[[:space:]]*(.*[^[:space:]])[[:space:]]*\$/\\1/p" | head -1
}
# The items of the entry's `key:` list, one per line. Items are one-line plain
# scalars, the form the recipe keeps (docs/fdroid-build.md).
list() {
  printf '%s\n' "$entry" | awk -v key="$1" '
    $0 ~ "^    " key ":[[:space:]]*$" { on = 1; next }
    on && /^      - / { sub(/^      - /, ""); print; next }
    on && /^[[:space:]]*$/ { next }
    on { exit }'
}
# The commands of the entry's `key:` list joined as fdroidserver joins them,
# with $$flutter$$ filled in. Fails on any other $$...$$ placeholder, which
# fdroidserver would fill in and this script doesn't.
commands() {
  local cmd="" line
  while IFS= read -r line; do
    cmd+="${cmd:+; }$line"
  done < <(list "$1")
  # shellcheck disable=SC2016 # the literal placeholder, not an expansion
  # Quoted, so an & in the path isn't read as the matched text (bash 5.2+).
  cmd="${cmd//'$$flutter$$'/"$flutter_dir"}"
  if [[ "$cmd" =~ (\$\$[A-Za-z0-9_]+\$\$) ]]; then
    fail "the $1 commands use ${BASH_REMATCH[1]}, which this script doesn't fill in"
  fi
  printf '%s' "$cmd"
}

subdir=$(scalar subdir)
output=$(scalar output)
[[ -n "$output" ]] || fail "the build entry has no output:"
srclibs=$(list srclibs)
[[ "$srclibs" =~ ^flutter@[^[:space:]]+$ ]] ||
  fail "only a single flutter srclib is supported, the build entry has: ${srclibs:-none}"
prebuild=$(commands prebuild)
build=$(commands build)
[[ -n "$build" ]] || fail "the build entry has no build commands"
src_dir="$app_dir${subdir:+/$subdir}"

# At F-Droid's build root the point is to match F-Droid's APK, which a
# different SDK path can't (it changes libdartjni.so).
if [[ "$root" == "$FDROID_BUILD_ROOT" && "${ANDROID_HOME:-}" != "$FDROID_SDK" ]]; then
  die "ANDROID_HOME is '${ANDROID_HOME:-}', not $FDROID_SDK as on F-Droid's build" \
    "server, so the APK could not match F-Droid's. Point $FDROID_SDK at an SDK" \
    "(a symlink is enough), or set CITTA_BUILD_ROOT to build elsewhere."
fi
[[ ! -e "$app_dir" ]] ||
  die "$app_dir already exists; remove it, so the build starts clean"
mkdir -p "$(dirname "$out")"
out="$(cd "$(dirname "$out")" && pwd -P)/$(basename "$out")"

echo "==> Cloning $commit into $app_dir"
mkdir -p "$root"
git init -q "$app_dir"
git -C "$app_dir" fetch -q "$repo_root" "$commit"
git -C "$app_dir" checkout -q --detach FETCH_HEAD

if [[ -d "$flutter_dir/.git" ]]; then
  echo "==> Reusing the Flutter srclib in $flutter_dir"
  git -C "$flutter_dir" remote set-url origin "$flutter_git"
  git -C "$flutter_dir" fetch -q --tags origin ||
    echo "warning: could not fetch Flutter's tags; using the ones already in $flutter_dir" >&2
  # As fdroidserver does with a srclib: drop what earlier builds left there.
  git -C "$flutter_dir" reset -q --hard
  git -C "$flutter_dir" clean -q -dffx
else
  echo "==> Cloning Flutter into $flutter_dir"
  mkdir -p "$(dirname "$flutter_dir")"
  git clone -q "$flutter_git" "$flutter_dir"
fi

key_copy="$src_dir/android/key.properties"
if [[ -n "$key_props" ]]; then
  [[ -d "$src_dir/android" ]] || fail "no $src_dir/android to put key.properties in"
  trap 'rm -f "$key_copy"' EXIT
  install -m 600 "$key_props" "$key_copy"
fi

# The build server's environment: none of the caller's Flutter or Pub
# settings, no NDK path of the caller's (a GitHub runner sets several; the
# recipe names no NDK, so Gradle picks Flutter's under ANDROID_HOME), one SDK
# path under every name fdroidserver sets, and its locale and
# SOURCE_DATE_EPOCH rules.
unset PUB_CACHE FLUTTER_ROOT CITTA_ALLOW_UNSIGNED
unset ANDROID_NDK_HOME ANDROID_NDK_ROOT ANDROID_NDK_LATEST_HOME ANDROID_NDK NDK
if [[ -n "${ANDROID_HOME:-}" ]]; then
  export ANDROID_SDK_ROOT="$ANDROID_HOME" ANDROID_SDK="$ANDROID_HOME"
fi
if [[ -z "${LC_ALL:-}" && ( -z "${LANG:-}" || "$LANG" == C ) ]]; then
  export LANG=en_US.UTF-8
fi
SOURCE_DATE_EPOCH=$(git -C "$app_dir" log -1 --pretty=%ct)
export SOURCE_DATE_EPOCH

if [[ -n "$prebuild" ]]; then
  echo "==> prebuild in $src_dir"
  (cd "$src_dir" && bash -e -u -o pipefail -x -c -- "$prebuild") ||
    fail "a prebuild command failed"
fi
echo "==> build in $src_dir"
(cd "$src_dir" && bash -e -u -o pipefail -x -c -- "$build") ||
  fail "a build command failed"

[[ -f "$src_dir/$output" ]] || fail "the build left no $src_dir/$output"
cp "$src_dir/$output" "$out"
echo "==> Built $out"
if command -v sha256sum >/dev/null 2>&1; then
  sha256sum "$out"
fi
