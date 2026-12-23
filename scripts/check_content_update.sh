#!/usr/bin/env zsh


export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"

log=/Users/aaronmorey/tmp/check_content_update.log
tmp=$(mktemp) || exit 1
exec > "$tmp" 2>&1

echo "\n=== check_content_update.sh ===" >> $log
echo "`date -u '+%Y-%m-%dT%H:%M:%SZ'` - Starting" >> $log

trap 'code=$?
  if (( code != 0 )); then
    { echo "=== $(date) | exit $code ==="; cat "$tmp"; } >> "$log"
  fi
  rm -f "$tmp"' EXIT

last_push() {
  cd "$1" || return 1

  {
    echo "dir: $PWD"
    git remote -v
    gh auth status
    gh repo view --json nameWithOwner --jq .nameWithOwner
    echo "GH_TOKEN set: ${+GH_TOKEN}  GH_REPO: ${GH_REPO:-unset}"
  } >&2

  gh api "repos/{owner}/{repo}/activity?ref=main&per_page=1" --jq '.[0].timestamp // empty'
}

show_local() {
  local secs=$(date -j -u -f '%Y-%m-%dT%H:%M:%SZ' "$1" +%s)
  date -r $secs '+%Y-%m-%d %H:%M:%S'
}
export GH_TOKEN=$(<~/.ssh/gh-push-check-token)
content_push=$(last_push ~/Projects/production/aaronmoreycom_content) || exit 1
web_push=$(last_push ~/Projects/production/dotcom_astro) || exit 1

if [[ -z $content_push || -z $web_push ]]; then
  echo "No push activity found" >&2
  exit 1
fi

echo "Content push date: $(show_local $content_push)" >> $log
echo "Web push date: $(show_local $web_push)" >> $log

# UTC timestamps in the same format sort correctly as strings
if [[ $web_push < $content_push ]]; then
  cd ~/Projects/production/dotcom_astro || exit 1
  ./scripts/bump_version.sh --yes
else 
  echo "`date -u '+%Y-%m-%dT%H:%M:%SZ'` Nothing to push" >> $log
fi
