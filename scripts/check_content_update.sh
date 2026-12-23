#!/usr/bin/env zsh

export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"

last_push() {
  cd "$1" || return 1
  gh api "repos/{owner}/{repo}/activity?ref=main&per_page=1" --jq '.[0].timestamp // empty'
}

show_local() {
  local secs=$(date -j -u -f '%Y-%m-%dT%H:%M:%SZ' "$1" +%s)
  date -r $secs '+%Y-%m-%d %H:%M:%S'
}

content_push=$(last_push ~/Projects/production/aaronmoreycom_content) || exit 1
web_push=$(last_push ~/Projects/production/dotcom_astro) || exit 1

if [[ -z $content_push || -z $web_push ]]; then
  echo "No push activity found" >&2
  exit 1
fi

echo "Content push date: $(show_local $content_push)"
echo "Web push date: $(show_local $web_push)"

# UTC timestamps in the same format sort correctly as strings
if [[ $web_push < $content_push ]]; then
  cd ~/Projects/production/dotcom_astro || exit 1
  npm run bump
fi
