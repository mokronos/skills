---
name: game-sync
description: Sends a game and its trailer to the user's PC so they can play the newest version and see at a glance what the game is like now. Use whenever you finish an update to a game or build a new version of one, without waiting to be asked, and before you tell the user it is done.
metadata:
  internal: true
---

# Game Sync

A game update is done when the new version is on the user's PC. The script sends only what changed since the last sync, so sync the finished build folder rather than an archive of it.

1. Give the build a new version number, the same one the game shows on screen. Build it, and check that build.
2. Run the script, in the background if your shell has a time limit: a first sync or many new assets can take many minutes.

   ```bash
   "$HOME/.agents/skills/game-sync/scripts/game-sync.sh" NAME VERSION PATH...
   # a build folder:   game-sync.sh coffee-valley 0.4.1 build/coffee-valley
   # a single binary:  game-sync.sh key-game 1.3 build/key-game.x86_64
   ```

   `NAME` is the game's folder on the user's PC, `~/Games/NAME`. Keep the name and the name of the program inside it the same in every version, because menu entries point at them. `PATH` is only what a player needs: no sources, trailers or logs.
3. Wait for its last line and act on it:
   - `installed`: tell the user the version, and the start command it prints.
   - `waiting`: the user has the game open. The new version is already there and replaces the old one when they close it. Tell them that.
   - `error`: fix what it names and run it again; it continues where it stopped. If the user's PC can't be reached, tell the user the version is built but not synced.
4. Decide on the trailer. The last line of step 3 names the version the current trailer shows; compare that version with this one.
   - The trailer would now mislead someone about what the game is like (new core gameplay, a new look, large new content), or there is none: cut a new one from this build, then send it:

     ```bash
     "$HOME/.agents/skills/game-sync/scripts/game-sync.sh" --trailer NAME VERSION trailer.mp4
     ```

   - Anything smaller, such as fixes, balancing and polish: keep the trailer. Most releases end here, since filming takes far longer than a build.

   Tell the user which version the trailer shows, and why you did or didn't cut a new one.

The trailer is `~/Games/NAME/trailer-VERSION.mp4`, where VERSION is the build it was filmed from. Build syncs leave it in place.

Saves live outside `~/Games` and stay untouched. The version before is kept in `~/Games/.previous/NAME`.

To set up a new pair of computers, read `scripts/setup-receiver.sh`.
