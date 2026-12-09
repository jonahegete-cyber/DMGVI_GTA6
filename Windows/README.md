# EXEVI_GTA6 – Windows graphical launcher

## Installation
1. Extract `EXEVI_GTA6-Windows.zip` into the game folder.
2. Start `EXEVI_GTA6.exe`.
3. The app checks for `MicrosoftGame.config` in the same folder.
4. To enable the START GAME button, place your separately built OpenScarlett folder beside the launcher in a folder named `OpenScarlett`. It must contain `tools\\xsl-run` and the required built layer files.
5. Python 3 must be installed and available on PATH.

You can instead set the `OPENSCARLETT_DIR` environment variable to the OpenScarlett folder.

## What the launcher does
- Opens a graphical WPF window instead of a CMD menu.
- Checks for the game folder configuration and the OpenScarlett runner.
- Does **not** directly start `game_scarlett_master.exe`.
- When START GAME is clicked, it passes the game folder to OpenScarlett's `xsl-run` using Python 3.
- Shows basic installation and compatibility-runner status.

## Important limitations
- This is a launcher interface, not an Xbox-to-Windows converter.
- OpenScarlett is separate and is not included in this ZIP.
- GTA VI has not been verified with OpenScarlett. The launcher cannot guarantee that the game will start.
- An Xbox game executable cannot be made into a normal Windows game simply by wrapping it in a launcher.
- The old LOW SETTINGS option has been removed because the game's actual graphics configuration format has not been verified. This app does not modify game files or settings.
- Use only game files you are authorized to use.

## Project
Source code: https://github.com/jonahegete-cyber/DMGVI_GTA6
OpenScarlett documentation: https://github.com/OpenCommunityEdition/OpenScarlett
