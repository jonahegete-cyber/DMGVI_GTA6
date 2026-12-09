# EXEVI_GTA6 – Windows launcher

## Installation
1. Extract the EXEVI_GTA6 ZIP directly into the game's main folder.
2. Keep your own game files in that folder.
3. Put a **built** OpenScarlett folder named `OpenScarlett` next to `launcher.cmd`.
   The OpenScarlett folder must contain `tools\xsl-run` and its built layer files.
4. Install Python 3 if it is not already installed.
5. Double-click `launcher.cmd` and choose **LAUNCH THROUGH OPENSCARLETT**.

You can also set the Windows environment variable `OPENSCARLETT_DIR` to the full path of your OpenScarlett folder instead of placing it beside the launcher.

## What changed
The launcher no longer tries to start the Xbox executable directly with Windows `start`.
It calls OpenScarlett's documented launcher:
```bat
py -3 "OpenScarlett\tools\xsl-run" "D:\path\to\game-folder"
```
OpenScarlett reads the unpacked game folder and its `MicrosoftGame.config` to select the executable and set up its compatibility layer.

## Important limitations
- OpenScarlett is a separate open-source compatibility project. This ZIP does **not** contain OpenScarlett, its built DLLs, the Xbox GDK, or any game files.
- OpenScarlett's documented tested titles do not include GTA VI. Its public test table lists Minecraft Preview and The Matrix Awakens, among other development samples. GTA VI compatibility is unknown.
- OpenScarlett's documented Windows build requires its own build outputs, Python 3, and GDK edition data collected from a licensed GDK installation. Follow the project's own instructions.
- The project does not decrypt games or bypass protections. Use only a game copy and files you are authorized to use.
- Your GTX 960 is much older than the RTX 5090 used for the published Matrix Awakens test. Performance and compatibility on the GTX 960 are not established; it may fail to start.
- The game folder must contain `MicrosoftGame.config` and the executable referenced by that configuration. An EXE by itself is not enough.
- **LOW SETTINGS** only opens common configuration folders. It does not modify unknown game settings.

## Project documentation
OpenScarlett: https://github.com/OpenCommunityEdition/OpenScarlett
Getting games running and Windows launch command: https://github.com/OpenCommunityEdition/OpenScarlett#-getting-games-running
