#!/usr/bin/env bash
# Build Citta the way F-Droid does, locally, with fdroidserver (issue #116).
# See docs/fdroid-build.md.
#
# Usage:
#   scripts/fdroid-local-build.sh [--ref REF] [--abi ABI] [--workdir DIR] [--install]
#   scripts/fdroid-local-build.sh --emit-metadata [--ref REF] [--abi ABI]
#
# It shallow-clones fdroiddata into the work dir (for its categories and
# srclibs), puts fdroid/metadata/com.hkadekar.citta.yml as committed at REF
# next to them, and runs `fdroid readmeta` and `fdroid lint` on it. It then
# points ABI's newest build entry at REF in this checkout (with the
# versionName of REF's citta/pubspec.yaml and its build number N as
# versionCode N * 10 + the ABI's digit, as Gradle sets it, issue #214) and
# runs `fdroid build -v --no-tarball com.hkadekar.citta:<that code>`. A
# recipe from before #214, with one universal entry, builds that entry with
# versionCode N whatever ABI is. Only committed
# changes are tested: both the source and the recipe come from REF, not the
# working tree (unless REF predates the metadata file).
#
#   --ref REF        commit to build (default HEAD)
#   --abi ABI        which ABI's APK to build: armeabi-v7a, arm64-v8a or
#                    x86_64 (default arm64-v8a, what most phones need)
#   --workdir DIR    where fdroiddata, the Flutter srclib and the build go;
#                    must be outside the repository
#                    (default ${XDG_CACHE_HOME:-~/.cache}/citta-fdroid)
#   --install        sign a copy of the unsigned APK with a throwaway key
#                    (made once in the work dir, never the release key), then
#                    `adb install` and launch it on the one attached device.
#                    Uninstall any other Citta build first: Android refuses
#                    an update signed with a different key.
#   --emit-metadata  print the metadata the build would use, and exit
#
# fdroidserver is run as $FDROID (default `uvx --from fdroidserver fdroid`),
# split on whitespace into a command and its arguments, so a path in it can't
# contain spaces.
# The Android SDK is $ANDROID_HOME (default ~/Android/Sdk). Gradle runs on
# the Java citta/mise.toml pins, resolved through mise.
#
# Exit status: 0 on success, 1 if a step or a required tool fails, 2 on
# usage errors (bad options, a work dir inside the repository, a bad REF).
set -euo pipefail

APP_ID=com.hkadekar.citta
# Overridable only so the script's own tests can run offline.
FDROIDDATA_URL="${CITTA_FDROIDDATA_URL:-https://gitlab.com/fdroid/fdroiddata.git}"

die() { echo "error: $*" >&2; exit 2; }
fail() { echo "error: $*" >&2; exit 1; }
usage() { awk 'NR > 1 && /^#/ { sub(/^# ?/, ""); print; next } NR > 1 { exit }' "$0"; }

ref=HEAD
abi=arm64-v8a
workdir="${XDG_CACHE_HOME:-$HOME/.cache}/citta-fdroid"
install=false
emit=false
while [[ $# -gt 0 ]]; do
  case "$1" in
    -h|--help) usage; exit 0 ;;
    --ref) [[ $# -ge 2 ]] || die "--ref needs a value"; ref="$2"; shift 2 ;;
    --abi) [[ $# -ge 2 ]] || die "--abi needs a value"; abi="$2"; shift 2 ;;
    --workdir) [[ $# -ge 2 ]] || die "--workdir needs a value"; workdir="$2"; shift 2 ;;
    --install) install=true; shift ;;
    --emit-metadata) emit=true; shift ;;
    *) die "unknown option: $1 (see --help)" ;;
  esac
done

[[ "$abi" =~ ^[A-Za-z0-9_-]+$ ]] || die "not an ABI name: $abi"

repo_root=$(git -C "$(dirname "$0")" rev-parse --show-toplevel) ||
  fail "not inside a git checkout"
metadata_path="fdroid/metadata/$APP_ID.yml"

commit=$(git -C "$repo_root" rev-parse --verify --quiet "$ref^{commit}") ||
  die "not a commit: $ref"
pubspec=$(git -C "$repo_root" show "$commit:citta/pubspec.yaml" 2>/dev/null) ||
  fail "$ref has no citta/pubspec.yaml"
version=$(printf '%s\n' "$pubspec" |
  sed -n -E 's/^version:[[:space:]]*([^[:space:]]+).*/\1/p' | head -1)
[[ "$version" =~ ^([0-9]+\.[0-9]+\.[0-9]+)\+([0-9]+)$ ]] ||
  fail "citta/pubspec.yaml at $ref has no x.y.z+N version: '$version'"
version_name="${BASH_REMATCH[1]}"
version_code="${BASH_REMATCH[2]}"

# The metadata file as committed at $commit, so the recipe that is tested is
# the one that commit carries, not whatever the working tree holds. A commit
# from before the file existed falls back to the working tree's copy.
if metadata=$(git -C "$repo_root" show "$commit:$metadata_path" 2>/dev/null); then
  metadata_from="$metadata_path at ${commit:0:12}"
else
  [[ -f "$repo_root/$metadata_path" ]] || fail "missing $repo_root/$metadata_path"
  metadata=$(cat "$repo_root/$metadata_path")
  metadata_from="$metadata_path in the working tree ($ref predates it)"
  echo "warning: $ref has no $metadata_path; using the working tree's" >&2
fi

# That metadata, with ABI's build entry of the newest version (enabled ones
# only: an entry with `disable:` is skipped; the one whose output is
# app-ABI-release.apk, or the newest entry when that version has a single
# universal entry; never an older version's) pointed at $commit in this checkout,
# and CurrentVersionCode set to its code, the one `fdroid build` is asked
# for. Only these fields change; other build entries and the recipe itself
# are kept as written. `Binaries:` and every entry's `binary:` are left out
# (issue #111): with them, `fdroid build` downloads that version's GitHub
# release APK and fails unless its own build matches, which a build outside
# F-Droid's paths (or of an unreleased commit) never does.
# scripts/fdroid-repro-build.sh is the reproducibility check.
emit_metadata() {
  # Single-quoted in the YAML, so a path holding " #" or ": " stays whole.
  # Values go through ENVIRON, since `awk -v` would expand backslashes.
  local repo_yaml="'${repo_root//\'/\'\'}'"
  printf '%s\n' "$metadata" | REPO="$repo_yaml" COMMIT="$commit" ABI="$abi" \
      VNAME="$version_name" VCODE="$version_code" awk '
    function close_entry() {
      if (cur && !off) { n++; start[n] = cur; output[n] = out; code[n] = vc; vname_of[n] = vn }
    }
    BEGIN {
      repo = ENVIRON["REPO"]; commit = ENVIRON["COMMIT"]; abi = ENVIRON["ABI"]
      vname = ENVIRON["VNAME"]; vcode = ENVIRON["VCODE"]
    }
    { line[NR] = $0 }
    /^  - versionName:/ {
      close_entry(); cur = NR; off = 0; out = ""; vc = ""
      vn = $0; sub(/^  - versionName:[ \t]*/, "", vn); next
    }
    /^[^ ]/ { close_entry(); cur = 0; next }
    cur && /^    disable:/ { off = 1 }
    cur && /^    output:/ { out = $0 }
    cur && /^    versionCode:/ { vc = $0; sub(/^    versionCode:[ \t]*/, "", vc) }
    END {
      close_entry()
      if (!n) { print "error: the metadata has no enabled build entry" > "/dev/stderr"; exit 1 }
      split_recipe = 0; target = 0
      for (i = 1; i <= n; i++) {
        if (vname_of[i] != vname_of[n]) continue
        if (output[i] ~ /\/app-[A-Za-z0-9_-]+-release\.apk[ \t]*$/) split_recipe = 1
        if (index(output[i], "/app-" abi "-release.apk")) target = i
      }
      if (!split_recipe) { target = n; newcode = vcode }
      else if (!target) {
        print "error: the newest version in the metadata has no enabled build entry for ABI " abi \
          " (no output app-" abi "-release.apk)" > "/dev/stderr"
        exit 2
      }
      else newcode = vcode * 10 + code[target] % 10
      last = start[target]
      for (i = 1; i <= NR; i++) {
        l = line[i]
        if (l ~ /^Binaries:/ || l ~ /^    binary:/) continue
        if (l ~ /^Repo:/) l = "Repo: " repo
        else if (l ~ /^CurrentVersion:/) l = "CurrentVersion: " vname
        else if (l ~ /^CurrentVersionCode:/) l = "CurrentVersionCode: " newcode
        else if (i == last) { l = "  - versionName: " vname; inlast = 1 }
        else if (l ~ /^  - / || l ~ /^[^ ]/) inlast = 0
        if (inlast && l ~ /^    versionCode:/) l = "    versionCode: " newcode
        else if (inlast && l ~ /^    commit:/) l = "    commit: " commit
        print l
      }
    }'
}

if $emit; then
  emit_metadata
  exit 0
fi
# The versionCode fdroid build is asked for; this also stops on a bad --abi
# before anything is cloned or built.
build_code=$(emit_metadata | sed -n 's/^CurrentVersionCode: //p')
[[ "$build_code" =~ ^[0-9]+$ ]] || fail "the metadata has no CurrentVersionCode"

# The absolute, symlink-free form of a path that need not exist yet: the
# nearest existing ancestor resolved with `pwd -P`, plus the rest. (Portable,
# unlike GNU `realpath -m`.)
resolve_path() {
  local path="$1" rest=""
  [[ "$path" == /* ]] || path="$PWD/$path"
  while [[ ! -d "$path" ]]; do
    rest="/${path##*/}$rest"
    path="${path%/*}"
    [[ -n "$path" ]] || path=/
  done
  path=$(cd "$path" && pwd -P)
  # Drop any . and .. left in the part that doesn't exist yet.
  local out="${path%/}" part
  local IFS=/
  set -f
  for part in $rest; do
    case "$part" in
      ""|.) ;;
      ..) out="${out%/*}" ;;
      *) out="$out/$part" ;;
    esac
  done
  set +f
  printf '%s\n' "${out:-/}"
}

# Keep fdroiddata, the Flutter srclib and the build out of the repository.
abs_workdir=$(resolve_path "$workdir")
# From a linked worktree, the main checkout counts as the repository too.
common_dir=$(git -C "$repo_root" rev-parse --path-format=absolute --git-common-dir)
main_root=$(dirname "$common_dir")
for root in "$repo_root" "$main_root"; do
  case "$abs_workdir/" in
    "$root"/*) die "--workdir must be outside the repository: $abs_workdir" ;;
  esac
done

# fdroidserver reuses its clone of this checkout and fetches only branches
# and tags into it, so a commit no local branch or tag contains (one only a
# remote-tracking branch or the stash holds) can't be checked out there.
[[ -n "$(git -C "$repo_root" for-each-ref --contains "$commit" --count=1 refs/heads refs/tags)" ]] ||
  die "$ref ($commit) is on no branch or tag; fdroidserver can't fetch it"


export ANDROID_HOME="${ANDROID_HOME:-$HOME/Android/Sdk}"
[[ -d "$ANDROID_HOME/build-tools" ]] ||
  fail "no Android SDK build-tools under ANDROID_HOME=$ANDROID_HOME"
# The newest build-tools version (x.y.z), without GNU-only `sort -V`.
build_tools=""
for dir in "$ANDROID_HOME"/build-tools/*/; do
  [[ -x "${dir}apksigner" && -x "${dir}aapt2" && -x "${dir}zipalign" ]] &&
    build_tools+="$dir"$'\n'
done
[[ -n "$build_tools" ]] ||
  fail "no build-tools with apksigner, aapt2 and zipalign under ANDROID_HOME=$ANDROID_HOME"
build_tools=$(printf '%s' "$build_tools" |
  awk -F/ '{ n = split($(NF - 1), v, "."); printf "%09d%09d%09d %s\n", v[1], v[2], v[3], $0 }' |
  sort | tail -1 | cut -d' ' -f2-)
# fdroidserver looks for apksigner on PATH.
export PATH="${build_tools%/}:$PATH"
# Gradle runs on the Java the working tree's citta/mise.toml pins (17), as
# local and CI builds do, whatever REF is: it stands in for the build
# server's JDK, which no ref controls. A newer default JDK (e.g. 25) is too new for the Gradle Flutter uses.
if command -v mise >/dev/null 2>&1; then
  java_home=$(cd "$repo_root/citta" && mise where java) ||
    fail "mise could not find the Java pinned in citta/mise.toml (see mise's message above); run 'mise trust' and 'mise install' from citta/"
  export JAVA_HOME="$java_home"
  export PATH="$JAVA_HOME/bin:$PATH"
else
  echo "warning: mise not found; building with the Java on PATH" >&2
fi
read -r -a fdroid <<< "${FDROID:-uvx --from fdroidserver fdroid}"
# Check what --install needs now, not after a long build.
if $install; then
  command -v adb >/dev/null 2>&1 || fail "--install needs adb on PATH"
  command -v keytool >/dev/null 2>&1 || fail "--install needs keytool on PATH"
fi

if [[ -n "$(git -C "$repo_root" status --porcelain)" ]]; then
  echo "warning: the working tree has uncommitted changes; they are not built" >&2
  echo "         (the recipe used is $metadata_from)" >&2
fi

mkdir -p "$abs_workdir"
data="$abs_workdir/fdroiddata"
if [[ -d "$data/.git" ]]; then
  echo "==> Updating fdroiddata in $data"
  git -C "$data" fetch --depth 1 origin HEAD
  git -C "$data" reset --hard FETCH_HEAD
else
  echo "==> Cloning fdroiddata into $data"
  git clone --depth 1 "$FDROIDDATA_URL" "$data"
fi
# fdroidserver runs in its own directory holding only Citta's metadata plus
# fdroiddata's config/ (categories) and srclibs/, so a problem in some other
# app's metadata can't fail `fdroid readmeta`.
env_dir="$abs_workdir/env"
mkdir -p "$env_dir/metadata" "$env_dir/srclibs"
rm -rf "$env_dir/config"
cp -R "$data/config" "$env_dir/config"
cp "$data"/srclibs/*.yml "$env_dir/srclibs/"
: > "$env_dir/config.yml"
chmod 600 "$env_dir/config.yml"
cd "$env_dir"

echo "==> fdroid readmeta / lint on $metadata_from"
printf '%s\n' "$metadata" > "metadata/$APP_ID.yml"
"${fdroid[@]}" readmeta
"${fdroid[@]}" lint "$APP_ID"

echo "==> fdroid build of $commit ($version_name, $abi, versionCode $build_code)"
emit_metadata > "metadata/$APP_ID.yml"
# fdroidserver skips a version whose APK is already in unsigned/, so an
# earlier run's APK would pass for this one. Remove it first.
apk="$env_dir/unsigned/${APP_ID}_${build_code}.apk"
rm -f "$apk"
# Before the source is cloned, fdroidserver takes SOURCE_DATE_EPOCH from the
# metadata file's last commit in the data repo, as in fdroiddata.
# The user's commit signing and hooks are kept out of this throwaway repo.
[[ -d .git ]] || git init -q
git add "metadata/$APP_ID.yml"
GIT_AUTHOR_NAME=citta-fdroid-local GIT_AUTHOR_EMAIL=citta@localhost \
GIT_COMMITTER_NAME=citta-fdroid-local GIT_COMMITTER_EMAIL=citta@localhost \
  git -c commit.gpgsign=false -c core.hooksPath=/dev/null \
  commit -q --no-verify --allow-empty -m "Build $APP_ID at $commit"
"${fdroid[@]}" build -v --no-tarball "$APP_ID:$build_code"

[[ -f "$apk" ]] || fail "fdroid build left no $apk"
echo "==> Built $apk"
"${build_tools}aapt2" dump badging "$apk" | sed -n '1p'

if $install; then
  # A throwaway key, made once in the work dir and reused, so a later run's
  # build installs over an earlier one. It is never the release key.
  key_dir="$abs_workdir/throwaway-key"
  keystore="$key_dir/throwaway.jks"
  if [[ ! -f "$keystore" ]]; then
    echo "==> Making a throwaway signing key in $key_dir"
    mkdir -p "$key_dir"
    keytool -genkeypair -keystore "$keystore" -alias throwaway \
      -keyalg RSA -keysize 2048 -validity 10000 -storepass throwaway \
      -dname "CN=Citta F-Droid local test" >/dev/null ||
      fail "keytool could not make the throwaway key"
  fi
  tmp=$(mktemp -d)
  trap 'rm -rf "$tmp"' EXIT
  echo "==> Signing a copy with the throwaway key"
  "${build_tools}zipalign" -p -f 4 "$apk" "$tmp/aligned.apk"
  "${build_tools}apksigner" sign --ks "$keystore" \
    --ks-pass pass:throwaway --out "$tmp/citta-fdroid-test.apk" "$tmp/aligned.apk"
  echo "==> adb install"
  # -r replaces an earlier throwaway build; -d allows an older ref's build.
  adb install -r -d "$tmp/citta-fdroid-test.apk"
  adb shell monkey -p "$APP_ID" -c android.intent.category.LAUNCHER 1 >/dev/null
  echo "==> Installed and launched $APP_ID; check that it runs."
fi
