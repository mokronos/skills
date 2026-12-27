#!/usr/bin/env bash
# Runs on the user's PC for every connection to the game-sync receiver, whatever the sender asked for.
# Allows prepare NAME, install NAME VERSION, the same two for trailers, and rsync into ~/Games/.incoming.
# Nothing can be read or run.
set -euo pipefail
games=$HOME/Games incoming=$HOME/Games/.incoming previous=$HOME/Games/.previous
export XDG_RUNTIME_DIR=/run/user/$UID DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/$UID/bus
mkdir -p "$incoming/.trailers" "$previous"

playing() { # is a program from this game's folder running?
  local exe
  for exe in /proc/[0-9]*/exe; do [[ $(readlink "$exe" 2>/dev/null) == "$games/$1/"* ]] && return 0; done
  return 1
}
trailer_note() { # which version does the trailer in this folder show?
  local file; file=$(find "$1" -maxdepth 1 -name 'trailer-*.mp4' -printf '%f\n' | head -1); file=${file#trailer-}
  if [ -n "$file" ]; then echo "its trailer shows ${file%.mp4}"; else echo "it has no trailer yet"; fi
}
swap() { # new version in, old one to .previous
  rm -rf "${previous:?}/$1"
  [ ! -e "$games/$1" ] || mv "$games/$1" "$previous/$1"
  mv "$incoming/$1" "$games/$1"
  notify-send -a "Game Sync" "$1 $(cat "$games/$1/VERSION")" "The new version is ready to play." 2>/dev/null || true
}

if [ "${1:-}" = --when-closed ]; then # started by install below, never by the sender
  while playing "$2"; do sleep 3; done
  swap "$2"; exit
fi

read -r verb name version rest <<< "${SSH_ORIGINAL_COMMAND:-}"
if [ "$verb" = rsync ]; then exec rrsync -wo -no-lock -munge "$incoming"; fi
[[ $name =~ ^[a-z0-9][a-z0-9-]{0,60}$ && $version =~ ^([0-9A-Za-z][0-9A-Za-z.+-]{0,40})?$ && -z $rest ]] || { echo "error: not allowed"; exit 1; }
case $verb in
  prepare) # start from the installed version, so that only differences are sent
    systemctl --user stop "game-sync-$name.service" 2>/dev/null || true
    [ -e "$incoming/$name" ] || [ ! -e "$games/$name" ] || cp -a --reflink=auto "$games/$name" "$incoming/$name";;
  install)
    [ -d "$incoming/$name" ] && [ "$(cat "$incoming/$name/VERSION")" = "$version" ] || { echo "error: $name $version is not here"; exit 1; }
    if playing "$name"; then
      systemd-run --user --quiet --collect --unit="game-sync-$name" "$(realpath "$0")" --when-closed "$name"
      echo "waiting: $name $version is on the user's PC and replaces the open one when they close it; $(trailer_note "$incoming/$name")"
    else
      swap "$name"
      program=$(find "$games/$name" -maxdepth 1 -type f -perm -u+x ! -name '*.so*' ! -name '*.sh' -printf '%f\n' | head -1)
      echo "installed $name $version, start it with: ~/Games/$name/$program; $(trailer_note "$games/$name")"
    fi;;
  prepare-trailer)
    [ -d "$games/$name" ] || { echo "error: send the game before its trailer"; exit 1; };;
  trailer) # also into a version that still waits for the game to be closed
    new=$incoming/.trailers/$name.mp4
    [ -f "$new" ] && [ -n "$version" ] && [ -d "$games/$name" ] || { echo "error: the trailer of $name is not here"; exit 1; }
    for dir in "$incoming/$name" "$games/$name"; do
      [ -d "$dir" ] || continue
      rm -f "$dir"/trailer-*.mp4; cp --reflink=auto -p "$new" "$dir/trailer-$version.mp4"
    done
    rm -f "$new"
    echo "installed the trailer: ~/Games/$name/trailer-$version.mp4";;
  *) echo "error: not allowed"; exit 1;;
esac
