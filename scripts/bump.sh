#!/usr/bin/env bash
# Pin another whisper.cpp release in scripts/env.sh and README.md.
# Usage: scripts/bump.sh v1.9.6
set -euo pipefail

. "$(dirname "$0")/env.sh"

tag="${1:-}"
[[ "$tag" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "usage: scripts/bump.sh vX.Y.Z" >&2; exit 1; }
# An annotated tag has a second line, ^{}, with the commit it names.
commit="$(git ls-remote https://github.com/ggml-org/whisper.cpp.git "refs/tags/$tag" "refs/tags/$tag^{}" | tail -1 | cut -f1)"
[[ -n "$commit" ]] || { echo "whisper.cpp has no tag $tag" >&2; exit 1; }

perl -pi -e "s/^WHISPER_CPP_TAG=.*/WHISPER_CPP_TAG=\"$tag\"/; s/^WHISPER_CPP_COMMIT=.*/WHISPER_CPP_COMMIT=\"$commit\"/" "$ROOT/scripts/env.sh"
perl -pi -e "s/^(\| whisper\.cpp, with ggml \| )\S+/\${1}${tag#v}/" "$ROOT/README.md"
grep -qF "| whisper.cpp, with ggml | ${tag#v} |" "$ROOT/README.md" || { echo "README.md has no whisper.cpp row to update" >&2; exit 1; }
