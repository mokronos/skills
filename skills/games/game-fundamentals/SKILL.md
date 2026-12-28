---
name: game-fundamentals
description: Checklist of the basics every game must get right, such as startup feedback, menus and saves. Use when planning or building a game, adding a feature to one, or before calling a game or a new build ready to play.
---

# Game Fundamentals

Go through every item before calling a game ready to play. Each one is either seen working in the exported build, or reported to the user as missing or not applicable, with the reason.

## Startup

- [ ] The game always tells the player what is happening. From the first second there is a picture, and any wait (compiling shaders, loading, generating a world) shows a loading screen that names the step and shows real progress.
- [ ] A cold start works: start the build once with empty shader caches, both the engine's and the graphics driver's, as on a player's first launch. A slower computer can take minutes where yours takes seconds.

## Menus and screen

- [ ] Main menu with continue, new game, settings and quit.
- [ ] Pause menu, reachable at any moment, with settings and a way back to the main menu.
- [ ] A settings menu split into categories like a AAA game, however small the game is. Usually at least General, Video and Audio, plus Controls or others where they fit.
- [ ] The settings cover at least master, music and effects volume, graphics quality, fullscreen and, where the mouse steers the view, its sensitivity. They survive a restart.
- [ ] Ranges such as volume, sensitivity and camera shake are draggable sliders with the percentage next to them, never a value that clicking steps through.
- [ ] Master volume starts at 20 %, so the first launch is never loud.
- [ ] The controls can be looked up in the game.
- [ ] Keys the user has remapped system-wide work remapped in the game too, such as swapped Esc and Caps Lock. Read such keys as the system reports them (`keycode` in Godot), not by their physical position (`physical_keycode`).
- [ ] A version number sits in a corner of the screen, in the menus and during play, as small grey text that is barely visible. Every build handed to the user gets a new number.

## Saves

- [ ] At least 3 save slots, if the game has progress worth keeping. Each slot shows enough to recognise it, such as progress, play time and date.
- [ ] Autosave, so that quitting or a crash costs minutes at most.
- [ ] A save from an older version still loads, or stays listed with the reason it can't.
