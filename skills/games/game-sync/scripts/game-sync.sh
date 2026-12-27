#!/usr/bin/env bash
# Sends a new version of a game, or its trailer, to the user's PC. See --help.
set -euo pipefail

usage() { cat <<'H'
Usage: game-sync.sh NAME VERSION PATH...
       game-sync.sh --trailer NAME VERSION FILE.mp4

Sends a game to ~/Games/NAME on the user's PC. Only changed parts are sent.
The trailer there stays until --trailer replaces it.

  NAME     folder name of the game: small letters, digits, dashes
  VERSION  the version the game shows on screen, such as 0.4.1
  PATH     the build folder (its contents are sent), or the files of the build

With --trailer, VERSION is the version the trailer shows. It becomes
~/Games/NAME/trailer-VERSION.mp4 and the older trailer is removed.

Last line of the output: "installed ..." with the version its trailer shows, "waiting ..." (the user has the game
open; it is replaced when they close it) or "error: ...".
Exit codes: 0 installed or waiting, 1 failed, 2 wrong use, 3 PC not reachable.

Reads ~/.config/game-sync/target, which scripts/setup-receiver.sh describes.
H
}
fail() { echo "error: $2"; exit "$1"; }

trailer=
case "${1:-}" in -h|--help) usage; exit 0;; --trailer) trailer=yes; shift;; esac
[ $# -ge 3 ] || { usage; fail 2 "expected NAME VERSION PATH..."; }
name=$1 version=$2; shift 2
[[ $name =~ ^[a-z0-9][a-z0-9-]{0,60}$ ]] || fail 2 "NAME must be small letters, digits and dashes, got '$name'"
[[ $version =~ ^[0-9A-Za-z][0-9A-Za-z.+-]{0,40}$ ]] || fail 2 "VERSION must look like 0.4.1, got '$version'"

conf=$HOME/.config/game-sync
[ -s "$conf/target" ] || fail 1 "$conf/target is missing: this computer isn't set up to send games"
target=$(<"$conf/target") # user@host

ssh=(ssh -F none -p 8722 -i "$conf/key" -o IdentitiesOnly=yes -o BatchMode=yes -o ConnectTimeout=10
     -o ServerAliveInterval=15 -o StrictHostKeyChecking=yes -o "UserKnownHostsFile=$conf/known_hosts")
unreachable="can't reach the user's PC ($target). It may be off, asleep or not logged in"

if [ -n "$trailer" ]; then
  [ $# = 1 ] && [ -f "$1" ] && [[ $1 == *.mp4 ]] || fail 2 "--trailer takes one .mp4 file"
  "${ssh[@]}" "$target" "prepare-trailer $name" || fail 3 "the PC has no $name yet, or can't be reached ($target)"
  for try in 1 2 3; do
    rsync -tp --chmod=F644 --partial-dir=.rsync-partial --timeout=60 -e "${ssh[*]}" "$1" "$target:.trailers/$name.mp4" && break
    [ $try = 3 ] && fail 3 "the connection broke off 3 times. Run it again to continue"
    sleep 5
  done
  "${ssh[@]}" "$target" "trailer $name $version" || fail 1 "the trailer arrived but could not be installed"
  exit
fi

# Collect the build in one folder, as hard links where possible.
stage=$HOME/.cache/game-sync/$name
rm -rf "$stage"; mkdir -p "$stage"
trap 'rm -rf "$stage"' EXIT
add() { cp -al "$@" "$stage/" 2>/dev/null || cp -a "$@" "$stage/"; }
for path in "$@"; do
  [ -e "$path" ] || fail 2 "$path does not exist"
  if [ -d "$path" ]; then add "$path/."; else add "$path"; fi
done
rm -f "$stage/VERSION"; echo "$version" > "$stage/VERSION"
[ -n "$(find "$stage" -type f -perm -u+x -size +100k -print -quit)" ] || fail 2 "no program in $*: expected the exported Linux build"

"${ssh[@]}" "$target" "prepare $name" || fail 3 "$unreachable"

echo "sending $name $version ($(du -shL "$stage" | cut -f1)) ..."
start=$SECONDS
for try in 1 2 3; do
  rsync -rlptz --delete --filter='protect /trailer-*.mp4' --partial-dir=.rsync-partial --timeout=60 --stats -e "${ssh[*]}" "$stage/" "$target:$name/" > "$stage.log" && break
  [ $try = 3 ] && fail 3 "the connection broke off 3 times. Run it again to continue"
  sleep 5
done
awk -F'[: ]+' '/^Total bytes sent/ {gsub(",","",$4); printf "sent %.1f MB", $4/1e6}' "$stage.log"; echo " in $((SECONDS - start)) s"
rm -f "$stage.log"
"${ssh[@]}" "$target" "install $name $version" || fail 1 "the files arrived but could not be installed"
