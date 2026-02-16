#!/usr/bin/env bash
set -euo pipefail
current_tag="$(git describe --tags --exact-match HEAD 2>/dev/null || true)"
if [[ -n "${current_tag}" ]]; then
    previous_tag="$(
        git tag --sort=-creatordate \
            | grep -Fvx "${current_tag}" \
            | head -n 1 \
            || true
    )"
else
    previous_tag="$(git tag --sort=-creatordate | head -n 1 || true)"
fi

if [[ -n "${previous_tag}" ]]; then
    git shortlog "${previous_tag}..HEAD" | sed 's/^./    &/'
else
    git shortlog HEAD | sed 's/^./    &/'
fi
