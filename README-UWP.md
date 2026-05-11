# Space Cadet Pinball UWP

This branch contains the UWP port of Space Cadet Pinball for Xbox Developer Mode. It supports fullscreen rendering, controller input, sound effects, MIDI music, persistent settings and highscores, and the Xbox on-screen keyboard.

The original game data is not included. You must provide your own `*.DAT`, `*.WAV`, and `*.MID` files.

## Requirements

- Visual Studio 2022 with Universal Windows Platform C++ tools
- Windows SDK 10.0.19041.0
- An Xbox configured for Developer Mode
- Original Space Cadet Pinball game data

The UWP build uses SDL2, SDL2_mixer, and FreePats for Timidity MIDI playback.

## Prepare dependencies

Run the dependency script from PowerShell:

```powershell
.\Build-UwpDeps.ps1
```

The script downloads and builds the x64 UWP versions of SDL2 and SDL2_mixer, then stages the required files under `external/`. It also downloads the FreePats instrument data used for MIDI playback.

To build release dependencies instead:

```powershell
.\Build-UwpDeps.ps1 -Configuration Release
```

## Build

1. Open `SpaceCadetPinball-UWP.sln` in Visual Studio 2022.
2. Set `SpaceCadetPinballUWP` as the startup project.
3. Select `x64` and either `Debug` or `Release`.
4. Build the solution.

Generated packages are written to:

```text
SpaceCadetPinballUWP\AppPackages\SpaceCadetPinballUWP\
```

## Deploy to Xbox

Use these Visual Studio debugging settings:

- Debugger to launch: `Remote Machine`
- Machine name: the Xbox IP address
- Authentication type: `Universal (Unencrypted Protocol)`

The Xbox Device Portal address normally includes port `11443`, but the Visual Studio machine name should contain only the console's IP address.

## Install game data

Copy the original `*.DAT`, `*.WAV`, and `*.MID` files directly into either supported location.

External storage:

```text
E:\Pinball3D\
```

Internal app storage:

```text
Q:\Users\UserMgr0\AppData\Local\Packages\Revive.SpaceCadetPinballUWP_52ywkb2d5ycg6\LocalState\SpaceCadetPinball\
```

No additional `SpaceCadetPinball` subfolder is required. If the files are missing, the app displays the locations it searched.

## Default controls

- Left trigger: left flipper
- Right trigger: right flipper
- `A`: launch ball
- `Y`: new game
- `Start`: pause
- `View`: show or hide the menu bar

The Xbox back request is handled by the app so pressing `B` does not return to Dev Home.

## Saved data

Settings, control mappings, and highscores are stored in `imgui_pb.ini` under the app's LocalState directory. Music is enabled by default, and the default UI scale is `1.85`.

## Port-specific changes

- UWP application project and SDL bootstrap
- Xbox-compatible texture uploads with padded row pitch
- LocalState and external-drive game-data lookup
- trigger input and Xbox controller defaults
- Timidity configuration and packaged FreePats instruments
- immediate settings and highscore persistence
- on-screen keyboard support for highscore entry
- UWP back-button handling

The desktop build remains available through the upstream project files.
