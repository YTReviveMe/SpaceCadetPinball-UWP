# Space Cadet Pinball UWP Port

This repository contains a UWP port of the SDL-based Space Cadet Pinball project for Xbox Dev Mode and other UWP targets.

The port is currently in a working state:

- the game boots and runs on Xbox UWP
- rendering works correctly in fullscreen
- sound effects work
- MIDI music works through SDL_mixer + Timidity/FreePats
- controller input works, including trigger flippers
- highscores and settings persist across relaunches
- the on-screen keyboard appears for highscore name entry

The original game data is **not** included in this repository.

## Repository layout

Important UWP-related files and folders:

- `SpaceCadetPinball-UWP.sln`
- `SpaceCadetPinballUWP/`
- `Build-UwpDeps.ps1`
- `external/SDL2-uwp/`
- `external/SDL2_mixer-uwp/`
- `external/freepats/`

The UWP project builds the real game sources by default.

## Dependencies

The UWP project depends on:

- SDL2 UWP x64
- SDL2_mixer UWP x64
- FreePats data for Timidity MIDI playback

The helper script:

```powershell
.\Build-UwpDeps.ps1
```

is used to stage SDL2 and SDL2_mixer UWP dependencies into the expected `external/` layout.

Expected dependency layout:

```text
external/
  SDL2-uwp/
    include/
    lib/x64/SDL2.lib
    bin/x64/SDL2.dll
  SDL2_mixer-uwp/
    include/
    lib/x64/SDL2_mixer.lib
    bin/x64/SDL2_mixer.dll
  freepats/
    freepats.cfg
    Drum_000/
    Tone_000/
```

## Building

Visual Studio 2022 is the intended build environment.

1. Open `SpaceCadetPinball-UWP.sln`
2. Set `SpaceCadetPinballUWP` as the startup project
3. Select `x64`
4. Build either:
   - `Debug`
   - `Release`

The UWP package output is written under:

```text
SpaceCadetPinballUWP/AppPackages/SpaceCadetPinballUWP/
```

## Deploying to Xbox Dev Mode

Recommended Visual Studio settings:

- Configuration: `Debug` or `Release`
- Platform: `x64`
- Debug target: `Remote Machine`
- Authentication: `Universal (Unencrypted Protocol)`
- Machine name: Xbox IP address

The Xbox Device Portal URL is separate from the Visual Studio machine name field. For example:

- Device Portal: `https://192.xxx.x.x:11443`
- Visual Studio machine name: `192.xxx.x.x`

## Game data

This project does **not** package the original pinball data files.

Users must provide their own:

- `*.DAT`
- `*.WAV`
- `*.MID`

The UWP build looks for those files in this order:

1. `E:\Pinball3D\`
2. `SDL_GetPrefPath("", "SpaceCadetPinball")`

On Xbox, that writable pref path resolves to the app's LocalState folder, typically:

```text
Q:\Users\UserMgr0\AppData\Local\Packages\Revive.SpaceCadetPinballUWP_52ywkb2d5ycg6\LocalState\SpaceCadetPinball\
```

In practice, users can drop the game files into either:

- `E:\Pinball3D\`
- `LocalState\SpaceCadetPinball\`

If the files are missing, the app shows a startup error that points to those locations.

## Music playback

Music playback on UWP uses:

- SDL_mixer
- Timidity MIDI backend
- packaged FreePats data under `Assets/Timidity`

The original game's `.MID` files still come from the user-supplied game data. FreePats only provides the instrument set used to synthesize them.

## Input defaults

Current default Xbox controller behavior:

- Left trigger: left flipper
- Right trigger: right flipper
- `A`: plunger / launch ball
- `Y`: new game
- `Start`: pause
- `View/Back`: toggle top menu

The app also installs a UWP back-request handler so the `B` button does not immediately kick the title back to the Xbox Dev Home screen.

## Persistence

Settings and highscores are stored in the app's LocalState folder through the ImGui settings file:

```text
imgui_pb.ini
```

This file holds:

- graphics/UI settings
- audio settings
- control remaps
- highscores

## Notable port-specific changes

The current working port includes a few targeted changes from upstream behavior:

- UWP bootstrap project and solution files
- real UWP build path instead of the old smoke-test-only setup
- padded SDL texture pitch handling for Xbox/UWP rendering
- UWP-safe asset search paths
- UWP controller defaults and trigger support
- explicit persistence saves for settings/highscores
- Timidity config setup for packaged MIDI playback
- UWP back-request handling to prevent unwanted app dismissal

## Current status

This port is currently suitable for Xbox Dev Mode testing and local package deployment.

Known constraints:

- the original game data must be supplied by the user
- this README describes the UWP/Xbox path, not the desktop build path
- support has been validated against the current UWP port state in this repository, not every possible Xbox/UWP hardware combination
