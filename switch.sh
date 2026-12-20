#!/bin/sh
# Switch the surprise page between the video and the audio-only version:   ./switch.sh audio    or    ./switch.sh video
# Edits the MODE line, commits with the GitHub no-reply address, pushes, and waits until GitHub Pages has published it.
set -e
case "$1" in audio|video) ;; *) echo "usage: $0 audio|video"; exit 1;; esac
cd "$(dirname "$0")"
F=92869e21ff6fbe30/index.html
sed -i '' "s|var MODE = \"[a-z]*\";|var MODE = \"$1\";|" "$F"
grep -q "var MODE = \"$1\";" "$F"
E=123484371+Myki124816@users.noreply.github.com
git -c user.email=$E -c user.name=Myki124816 commit -q -am "Show the $1 version" || { echo "already $1"; exit 0; }
git push -q origin main
C=$(git rev-parse --short=7 HEAD)
for i in $(seq 1 30); do
  S=$(gh api repos/Myki124816/go/pages/builds/latest --jq '.status+" "+.commit[0:7]')
  case "$S" in "built $C") echo "LIVE: $1 version"; exit 0;; errored*) echo "Pages build failed"; exit 1;; esac
  sleep 5
done
echo "pushed; GitHub is still publishing"
