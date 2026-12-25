#!/usr/bin/env bash
# Verify that a keystore, APK or app bundle carries Citta's release signing certificate.
# See docs/android-signing-key.md (issue #105).
#
# Usage:
#   scripts/verify-release-key.sh <keystore|apk|aab>
#
# Keystores (.jks, .keystore, .p12, .pfx): the entry checked is $KEY_ALIAS
# (default "citta", the alias Gradle signs with). The store password is read
# from $KEYSTORE_PASSWORD; when it's unset, keytool prompts only if stdin is a
# terminal.
# APKs: apksigner is looked up on PATH, then under $ANDROID_HOME (default
# ~/Android/Sdk) build-tools. The APK must have exactly one signer (one key,
# even when it signs under several schemes).
# App bundles (.aab): checked with `keytool -printcert -jarfile`.
#
# Exit status: 0 on match, 1 on mismatch, 2 on usage or tool errors.
set -euo pipefail

# SHA-256 of the release signing certificate (lowercase hex, no colons).
RELEASE_CERT_SHA256="cee3a0e0f1f4b435be8541364111270dc283f8b4742d8ca138e407336dcb6716"
# Override only for testing the script itself and for a release dry run,
# which signs with a throwaway key (.github/workflows/release-pipeline.yml,
# issue #178). Empty or unset means the release key above.
expected="${CITTA_EXPECTED_CERT_SHA256:-$RELEASE_CERT_SHA256}"

die() { echo "error: $*" >&2; exit 2; }

[[ $# -eq 1 ]] || { echo "Usage: $0 <keystore|apk|aab>" >&2; exit 2; }
file="$1"
[[ -f "$file" ]] || die "file not found: $file"

normalize() { tr -d ':[:space:]' | tr '[:upper:]' '[:lower:]'; }
# Like normalize, but keeps one value per line.
normalize_lines() { tr -d ':[:blank:]' | tr '[:upper:]' '[:lower:]'; }

find_apksigner() {
  if command -v apksigner >/dev/null 2>&1; then
    command -v apksigner
    return
  fi
  local sdk="${ANDROID_HOME:-$HOME/Android/Sdk}" latest
  latest=$(ls -d "$sdk"/build-tools/*/ 2>/dev/null | sort -V | tail -1)
  [[ -n "$latest" && -x "${latest}apksigner" ]] || return 1
  echo "${latest}apksigner"
}

require_keytool() {
  command -v keytool >/dev/null 2>&1 || die "keytool not found (install a JDK)"
}

ext=$(tr '[:upper:]' '[:lower:]' <<<"${file##*.}")
case "$ext" in
  apk)
    apksigner=$(find_apksigner) || die "apksigner not found (install Android build-tools)"
    # Keep stderr apart: a warning written mid-line could split a signer line
    # in a merged stream and hide that signer from the parser below.
    errfile=$(mktemp)
    trap 'rm -f "$errfile"' EXIT
    out=$("$apksigner" verify --print-certs "$file" 2>"$errfile") \
      || die "apksigner could not verify $file:"$'\n'"$out"$'\n'"$(cat "$errfile")"
    # apksigner up to build-tools 36 prints "Signer #1 certificate SHA-256
    # digest: <hex>"; 0.9 (build-tools 37) prints one block per signature
    # scheme, "V2 Signer: certificate SHA-256 digest: <hex>", or
    # "V2 Signer #1: ..." for several signers (issue #210). Each line becomes
    # "<scheme>|<digest>" (an empty scheme for the old format), so the
    # scheme is kept apart from the digest.
    signers=$(sed -nE 's/^(V[0-9.]+ )?Signer( #[0-9]+)?:? certificate SHA-256 digest: /\1|/p' <<<"$out")
    # Fail closed on any digest line in a format not read above, so an unknown
    # format can't hide a second signer. The source stamp isn't an APK signer,
    # and a signer's public key digest (printed with -v) isn't a second key.
    unknown=$(grep -iE 'SHA-?256.*digest' <<<"$out" \
      | grep -vE '^(V[0-9.]+ )?Signer( #[0-9]+)?:? certificate SHA-256 digest: ' \
      | grep -vE '^(V[0-9.]+ )?Signer( #[0-9]+)?:? public key SHA-256 digest: ' \
      | grep -v '^Source Stamp Signer' || true)
    [[ -z "$unknown" ]] \
      || die "unrecognised signer line from $apksigner:"$'\n'"$unknown"
    # Count keys, not lines: one key listed under several schemes, or several
    # times in one scheme, is one signer. A key-rotated APK (old key under
    # V1-V3, new under V3.1) has two and is refused; see "If the key is lost or
    # compromised" in docs/android-signing-key.md.
    digests=$(cut -d'|' -f2- <<<"$signers" | normalize_lines | sort -u)
    count=$(grep -c . <<<"$digests" || true)
    if [[ "$count" -ne 1 ]]; then
      echo "apksigner: $apksigner ($("$apksigner" --version 2>&1 || true))" >&2
      echo "apksigner output:" >&2
      echo "$out" >&2
      cat "$errfile" >&2
      die "expected exactly one signer in $file, found $count"
    fi
    actual=$(normalize <<<"$digests")
    ;;
  aab)
    require_keytool
    out=$(keytool -printcert -jarfile "$file") \
      || die "keytool could not read the signature of $file"
    count=$(grep -c '^Signer #' <<<"$out" || true)
    [[ "$count" -eq 1 ]] || die "expected exactly one signer in $file, found $count"
    actual=$(sed -n 's/^[[:space:]]*SHA256:[[:space:]]*//p' <<<"$out" | head -1 | normalize)
    ;;
  jks|keystore|p12|pfx)
    require_keytool
    alias="${KEY_ALIAS:-citta}"
    pass_args=()
    if [[ -n "${KEYSTORE_PASSWORD:-}" ]]; then
      pass_args=(-storepass:env KEYSTORE_PASSWORD)
    elif [[ ! -t 0 ]]; then
      die "set KEYSTORE_PASSWORD (stdin is not a terminal, so keytool can't prompt)"
    fi
    out=$(keytool -list -v -keystore "$file" -alias "$alias" ${pass_args[@]+"${pass_args[@]}"}) \
      || die "keytool could not read alias '$alias' from $file (wrong password or alias?)"
    actual=$(sed -n 's/^[[:space:]]*SHA256:[[:space:]]*//p' <<<"$out" | head -1 | normalize)
    ;;
  *)
    die "unsupported file type: $file (expected .jks, .keystore, .p12, .pfx, .apk or .aab)"
    ;;
esac

[[ -n "$actual" ]] || die "no certificate SHA-256 found in $file"

if [[ "$actual" == "$expected" && "$expected" != "$RELEASE_CERT_SHA256" ]]; then
  echo "OK: $file is signed with the key in CITTA_EXPECTED_CERT_SHA256, NOT the Citta release key ($actual)"
elif [[ "$actual" == "$expected" ]]; then
  echo "OK: $file is signed with the Citta release key ($actual)"
else
  echo "MISMATCH: $file has certificate SHA-256 $actual"
  echo "          expected                     $expected"
  exit 1
fi
