# Weirdwood Survivors

A native 2D survival game made with Godot 4.7.2.

## Play on Windows

The easiest way to get the game is to download the latest **WeirdwoodSurvivors-Windows** build from the repository's GitHub Actions artifacts:

1. Open the repository's **Actions** tab.
2. Select the latest successful **Build Windows EXE** run.
3. In **Artifacts**, download **WeirdwoodSurvivors-Windows**.
4. Extract the ZIP file.
5. Double-click `WeirdwoodSurvivors.exe`.

The Windows export embeds the game data in the executable, so no separate PCK file or Godot editor is needed. Windows may show its normal first-run security prompt for an unsigned application.

## Build the EXE yourself on Windows

1. Install **Godot 4.7.2 Standard** (not the .NET version) from https://godotengine.org/download/windows/.
2. Open the project once in Godot and install the matching export templates when prompted. You can also use **Editor → Manage Export Templates**.
3. Run `BUILD_EXE.bat` from this project folder.
4. Find the executable at `build\WeirdwoodSurvivors.exe`.

The Windows Desktop export preset is already configured to embed game data in the EXE.

## Controls

- WASD / Arrow keys — move.
- Attacks are automatic.
- Collect glowing pages for experience and coins.
- Survive until the night ends and clear the remaining creatures to enter the Mystery Shack.
- Buy weapon upgrades and permanent run upgrades between nights.

## Game systems

- Animated four-direction player sprite set.
- Five enemy types and enemy waves.
- Health, contact damage, XP pages, coins and night progression.
- Auto-targeted journal projectiles.
- Explosive impact, chain lightning, damage-over-time fire, freezing, stun and knockback.
- Mystery Shack intermission shop.
- Level-up choices for damage, area radius and movement speed.

## Project structure

- `Main.tscn` — main scene.
- `scripts/game.gd` — gameplay and UI.
- `assets/` — original game artwork.
- `export_presets.cfg` — Windows Desktop export configuration.
- `.github/workflows/windows-build.yml` — automatic Windows EXE build.

## Art direction

The project uses original mystery-cartoon artwork and a strange pine-forest / field-journal / roadside-curiosity-shop atmosphere.
