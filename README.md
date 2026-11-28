# Weirdwood Survivors — Godot 4 project

Native 2D game project built for Godot 4.x. This replaces the browser prototype as the new development base.

## Open the project

1. Install **Godot Engine 4.x Standard** from https://godotengine.org/download/windows/.
2. Extract this folder somewhere writable, for example `C:\Games\WeirdwoodSurvivors`.
3. Open Godot Project Manager → **Import** → select `project.godot` in this folder.
4. Let Godot import the SVG art, then press **F6** or **F5**.

## Controls

- WASD / Arrow keys — move.
- Attacks are automatic.
- Collect glowing pages for experience and coins.
- Survive until the night ends and clear the remaining creatures to enter the Mystery Shack.
- Buy weapon upgrades and permanent run upgrades between nights.

## Current systems

- Native Godot 4 scene and GDScript architecture.
- Animated 4-direction player sprite set (16 supplied frames).
- Five individually illustrated enemy types (SVG sprite art).
- Enemy waves, health, contact damage, XP pages, coins, and night progression.
- Auto-targeted journal projectile; target selection biases the direction of movement.
- Explosive impact, chain lightning, fire patches, knockback and contact thorns.
- Mystery Shack intermission shop.
- Area Radius upgrade affects blast radius, fire radius, knockback distance, chain jump range and XP magnet radius.
- Level-up choices for damage, area radius and movement speed.

## Export a Windows application

In Godot: **Project → Export**. Add a **Windows Desktop** preset. If Godot asks for export templates, choose **Manage Export Templates → Download and Install**. Export as `WeirdwoodSurvivors.exe`.

The `.exe` must be exported from Godot on a machine with the matching Godot export templates. This archive contains the complete editable project, not a precompiled Windows executable.

## Art direction

The project uses original mystery-cartoon artwork and a strange pine-forest / field-journal / roadside-curiosity-shop atmosphere. It is inspired by the broad mood of spooky animated adventure stories, not a copy of protected Gravity Falls characters, logos, or show assets.

## Development note

This is the first native Godot foundation, not a claim that all production art and animation is finished. The player sprite frames and enemy illustrations are integrated; additional character-specific animation sets, creature attack/death animations, environmental props, sound, balancing and full in-engine QA remain production tasks.


## Сборка Windows EXE

В проект добавлен профиль экспорта Windows Desktop и файл `СОБРАТЬ_EXE.bat`.

1. Установи Godot 4.3 Standard для Windows.
2. Открой `project.godot` в Godot.
3. Установи Windows Export Templates через **Editor → Manage Export Templates → Download and Install**.
4. Если `godot.exe` добавлен в PATH, запусти `СОБРАТЬ_EXE.bat`. Иначе открой **Project → Export → Windows Desktop → Export Project**.
5. Готовый файл появится в `build/WeirdwoodSurvivors.exe`.

Этот архив — исходный проект с готовым профилем экспорта, а не уже собранный `.exe`. Для генерации Windows-приложения нужны экспортные шаблоны Godot на Windows.


### Windows build helper (fixed)
Run `BUILD_EXE.bat`. This batch file contains ASCII-only commands and Windows CRLF line endings to avoid CMD code-page parsing problems. Godot 4.3 Standard and matching Windows Export Templates must be installed first.
