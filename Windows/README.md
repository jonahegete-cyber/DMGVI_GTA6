# EXEVI_GTA6 – Windows launcher

## Installation
1. Extract the release ZIP.
2. Start `EXEVI_GTA6.exe`. The app opens its own graphical window.
3. In HOME, choose the game folder containing `MicrosoftGame.config`.
4. Choose the separately built OpenScarlett folder. It must contain `tools\\xsl-run` and the required built compatibility-layer files.
5. Python 3 must be installed and available on PATH.
6. Press **LAUNCH GAME** in the top-right corner.

## Launcher features
- Native WPF window with CLOSE on the left and LAUNCH GAME on the right.
- HOME page for selecting and checking the game and OpenScarlett folders.
- GRAPHICS SETTINGS page with DEFAULT, LOW, MEDIUM, HIGH and ULTRA presets.
- Individual saved preferences for textures, lighting, shadows, reflections, effects, view distance, anti-aliasing and resolution scale.
- Remembers selected folders and graphics preferences in the current Windows user's LocalAppData folder.
- Starts OpenScarlett without opening an extra console window, keeps the launcher responsive, and writes runner output to LocalAppData/EXEVI_GTA6/Logs.
- Does not directly execute `game_scarlett_master.exe`; it passes the selected game folder to OpenScarlett's `xsl-run` through Python 3.

## Important graphics limitation
The graphics presets and individual values are currently launcher preferences only. The launcher saves them locally but does not edit the game, inject settings, or force graphics quality. Actual in-game changes require a verified game-specific settings interface supported by the game and compatibility layer. Do not assume these options improve performance until that integration exists.

## Compatibility limitations
- This is a launcher interface, not an Xbox-to-Windows converter.
- OpenScarlett is separate and is not included in this ZIP.
- GTA VI has not been verified with OpenScarlett. The launcher cannot guarantee that the game will start.
- An Xbox game executable cannot be made into a normal Windows game simply by wrapping it in a launcher.
- Use only game files you are authorized to use.

## Project
Source code: https://github.com/jonahegete-cyber/DMGVI_GTA6
OpenScarlett documentation: https://github.com/OpenCommunityEdition/OpenScarlett
