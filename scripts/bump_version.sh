#!/usr/bin/env zsh

if [[ $1 != --yes ]]; then
  if ! read -q "REPLY?This will commit all added files and push to origin. Are you sure? "; then
    echo
    echo "Aborted" >&2
    exit 1
  fi
  echo
fi

npm version patch --no-git-tag-version
git add "package.json" "package-lock.json"
new_version=`npm pkg get version`
git commit -m "Bumping package version - ${new_version}"
git push
