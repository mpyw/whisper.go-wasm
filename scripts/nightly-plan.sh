#!/usr/bin/env bash
# Decide what the nightly workflow does, as key=value lines for
# $GITHUB_OUTPUT. It changes nothing.
#
#   whisper  the whisper.cpp tag to release with, such as v1.9.6
#   bump     true if scripts/env.sh does not pin that tag yet
#   version  the module version to release, or empty if there is none to do
set -euo pipefail

. "$(dirname "$0")/env.sh"

newest() { sort -V | tail -1; }

# GitHub's latest release is never a prerelease, such as whisper.cpp's b1234.
latest="$(gh api repos/ggml-org/whisper.cpp/releases/latest --jq .tag_name)"
[[ "$latest" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "whisper.cpp's latest release is $latest, not a version such as v1.9.6" >&2; exit 1; }

released="$(git -C "$ROOT" ls-remote --tags --refs origin 'v*' | sed 's|.*refs/tags/||' | grep -E '^v[0-9]+\.[0-9]+\.[0-9]+$' | newest)"
[[ -n "$released" ]] || { echo "origin has no release tag" >&2; exit 1; }
git -C "$ROOT" fetch -q --depth 1 origin "refs/tags/$released"
inside="v$(git -C "$ROOT" show FETCH_HEAD:version.go | sed -n 's/^const WhisperVersion = "\(.*\)"$/\1/p')"

# Never back to an older whisper.cpp than main pins.
whisper="$(printf '%s\n' "$latest" "$WHISPER_CPP_TAG" | newest)"
bump=false
[[ "$whisper" == "$WHISPER_CPP_TAG" ]] || bump=true
version=
[[ "$whisper" == "$inside" ]] || version="${released%.*}.$((${released##*.} + 1))"

echo "whisper=$whisper"
echo "bump=$bump"
echo "version=$version"
echo "whisper.cpp: latest $latest, main $WHISPER_CPP_TAG, $released has $inside" >&2
