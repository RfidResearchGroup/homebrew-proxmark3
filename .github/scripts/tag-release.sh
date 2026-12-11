#!/bin/bash
set -euo pipefail

if [[ "$(git rev-parse HEAD)" != "$RELEASE_SHA" ]]; then
  echo "Checkout does not match the requested release SHA" >&2
  exit 1
fi
state=$(python3 .github/scripts/release_guard.py check-plan .)
if [[ "$state" == published ]]; then
  echo "$VERSION_TAG already identifies the published commit"
  exit 0
fi

git merge-base --is-ancestor "$GITHUB_SHA" "$RELEASE_SHA"
git tag -a "$VERSION_TAG" "$RELEASE_SHA" -m "Proxmark3 $VERSION_TAG bottles"

# Make the downloads available before the tap starts pointing at them.
gh release edit "$BOTTLE_RELEASE_TAG" --repo "$GITHUB_REPOSITORY" --draft=false --latest=false
branch_ref="refs/heads/$DEFAULT_BRANCH"
git push --atomic --force-with-lease="$branch_ref:$GITHUB_SHA" \
  origin "$RELEASE_SHA:$branch_ref" "refs/tags/$VERSION_TAG"
