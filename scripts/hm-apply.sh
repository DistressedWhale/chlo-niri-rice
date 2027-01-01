# Applies home.nix, then commits and pushes it.
# Usage: hm-apply "commit message"

usage() {
  echo "usage: hm-apply \"commit message\"" >&2
  exit 2
}

[[ $# -eq 1 ]] || usage
msg="$1"
[[ -n "${msg// /}" ]] || usage

# Resolve the managed link so repository moves remain safe.
repo="$(readlink -f "$HOME/.config/home-manager" 2>/dev/null || true)"
if [[ -z "$repo" || ! -d "$repo" ]]; then
  echo "hm-apply: cannot resolve ~/.config/home-manager" >&2
  exit 1
fi

cd "$repo"

if ! git rev-parse --git-dir >/dev/null 2>&1; then
  echo "hm-apply: $repo is not a git repository" >&2
  exit 1
fi

if ! branch="$(git symbolic-ref --quiet --short HEAD)"; then
  echo "hm-apply: HEAD is detached. Check out a branch first." >&2
  exit 1
fi

if [[ -z "$(git status --porcelain)" ]]; then
  echo "hm-apply: nothing to do, tree is clean and matches the last switch."
  exit 0
fi

git add -A

echo "==> home-manager switch"
hm_nix_config="${NIX_CONFIG:-}"$'\nwarn-dirty = false'
if ! NIX_CONFIG="$hm_nix_config" home-manager switch; then
  echo "hm-apply: switch failed. Nothing was committed." >&2
  exit 1
fi

echo "==> committing"
git add -A
if [[ -z "$(git status --porcelain)" ]]; then
  echo "hm-apply: switch succeeded but there is nothing to commit."
  exit 0
fi
git commit --quiet -m "$msg"

if git rev-parse --abbrev-ref --symbolic-full-name '@{u}' >/dev/null 2>&1; then
  echo "==> pushing"
  if ! git push --quiet; then
    echo "hm-apply: switch and commit succeeded, push failed." >&2
    echo "hm-apply: retry with: git -C $repo push" >&2
    exit 1
  fi
else
  echo "hm-apply: $branch has no upstream, skipping push."
  echo "hm-apply: set one with: git -C $repo push -u origin $branch"
fi

if [[ -n "$(git status --porcelain)" ]]; then
  echo "hm-apply: done, but the tree is still dirty:" >&2
  git status --short >&2
  exit 1
fi

echo "==> tree is clean, $(git log --oneline -1)"
