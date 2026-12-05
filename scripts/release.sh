#!/bin/zsh
# Build release assets, publish a GitHub release, and bump the Homebrew cask.
#
# Usage:
#   scripts/release.sh 0.3.0            # build, release, update tkykszk/homebrew-tap
#   scripts/release.sh 0.3.0 --dry-run  # build the zips and print their checksums only
#
# Assets:
#   getfinderpath-<v>.zip         workflows at the zip root (used by the Homebrew cask)
#   getfinderpath-manual-<v>.zip  Install.command + Uninstall.command + dist/ (double-click install)
set -euo pipefail

VERSION="${1:?usage: scripts/release.sh <version> [--dry-run]}"
DRY_RUN="${2:-}"
ROOT="${0:A:h:h}"
REPO="tkykszk/getfinderpath"
TAP_REPO="tkykszk/homebrew-tap"
CASK="Casks/getfinderpath.rb"
OUT="$(mktemp -d)"

if [[ -z "$DRY_RUN" && -n "$(git -C "$ROOT" status --porcelain)" ]]; then
  echo "error: working tree is not clean; commit first" >&2
  exit 1
fi

python "$ROOT/src/build.py"

# Workflows at the zip root. --norsrc/--noextattr keep macOS "._" files out of the zip.
CASK_ZIP="$OUT/getfinderpath-$VERSION.zip"
ditto -c -k --norsrc --noextattr --noqtn "$ROOT/dist" "$CASK_ZIP"

# Manual-install bundle: one folder with the installer scripts and dist/.
STAGE="$OUT/getfinderpath-$VERSION"
mkdir -p "$STAGE"
cp -R "$ROOT/dist" "$ROOT/Install.command" "$ROOT/Uninstall.command" "$ROOT/README.md" "$ROOT/LICENSE" "$STAGE/"
MANUAL_ZIP="$OUT/getfinderpath-manual-$VERSION.zip"
ditto -c -k --norsrc --noextattr --noqtn --keepParent "$STAGE" "$MANUAL_ZIP"

SHA="$(shasum -a 256 "$CASK_ZIP" | cut -d' ' -f1)"
echo "cask zip:   $CASK_ZIP"
echo "manual zip: $MANUAL_ZIP"
echo "sha256:     $SHA"

if [[ -n "$DRY_RUN" ]]; then
  unzip -l "$CASK_ZIP"
  unzip -l "$MANUAL_ZIP"
  exit 0
fi

# Reuse an existing tag only if it points at HEAD; otherwise create it.
if git -C "$ROOT" rev-parse -q --verify "refs/tags/v$VERSION" >/dev/null; then
  if [[ "$(git -C "$ROOT" rev-parse "v$VERSION^{commit}")" != "$(git -C "$ROOT" rev-parse HEAD)" ]]; then
    echo "error: tag v$VERSION exists but does not point at HEAD" >&2
    exit 1
  fi
  echo "using existing tag v$VERSION"
else
  git -C "$ROOT" tag -a "v$VERSION" -m "v$VERSION"
fi
git -C "$ROOT" push origin "v$VERSION"

# Versions with a suffix (1.0.0-alpha, 1.2.0-rc.1) are marked as pre-releases on GitHub.
PRERELEASE=()
[[ "$VERSION" == *-* ]] && PRERELEASE=(--prerelease)

gh release create "v$VERSION" "$CASK_ZIP" "$MANUAL_ZIP" -R "$REPO" --title "v$VERSION" "${PRERELEASE[@]}" \
  --notes "Install: \`brew install --cask tkykszk/tap/getfinderpath\` (or download getfinderpath-manual-$VERSION.zip and double-click Install.command)"

TAP="$OUT/homebrew-tap"
gh repo clone "$TAP_REPO" "$TAP" -- -q
sed -i '' -e "s/^  version \".*\"/  version \"$VERSION\"/" -e "s/^  sha256 \".*\"/  sha256 \"$SHA\"/" "$TAP/$CASK"
brew style "$TAP/$CASK"
git -C "$TAP" commit -qam "getfinderpath $VERSION"
git -C "$TAP" push -q
echo "released v$VERSION; users get it with: brew upgrade --cask getfinderpath"
