#!/bin/sh
# Switch the surprise page:  ./switch.sh audio   or   ./switch.sh video
# Writes 92869e21ff6fbe30/mode.txt straight through GitHub's API (no rebuild wait). Pages opened from then on read it live.
set -e
case "$1" in audio|video) ;; *) echo "usage: $0 audio|video"; exit 1;; esac
cd "$(dirname "$0")"
P=repos/Myki124816/go/contents/92869e21ff6fbe30/mode.txt
SHA=$(gh api "$P?ref=main" --jq .sha)
B=$(printf '%s' "$1" | base64)
printf '{"message":"Show the %s version","content":"%s","sha":"%s","branch":"main","committer":{"name":"Myki124816","email":"123484371+Myki124816@users.noreply.github.com"}}' "$1" "$B" "$SHA" \
  | gh api -X PUT "$P" --input - --jq .commit.sha >/dev/null
NOW=$(gh api "$P?ref=main&t=$(date +%s)" --jq .content | base64 -d)
[ "$NOW" = "$1" ] && echo "LIVE: $1" || { echo "check failed: reads '$NOW'"; exit 1; }
git pull -q --ff-only 2>/dev/null || true
