# Space Cadet Pinball UWP Port

This repository now has a working native UWP/Xbox Dev Mode skeleton for the SDL2 port, plus a real UWP build of the Space Cadet game sources.

## What is included

- `SpaceCadetPinball-UWP.sln`
- `SpaceCadetPinballUWP/SpaceCadetPinballUWP.vcxproj`
- `SpaceCadetPinballUWP/sdl_smoke_test.cpp`
- `SpaceCadetPinballUWP/pinball_uwp_main.cpp`
- `SpaceCadetPinballUWP/Package.appxmanifest`
- `Build-UwpDeps.ps1`
- `external/SDL2-uwp/`
- `external/SDL2_mixer-uwp/`
- `SpaceCadetPinballUWP/Assets/Pinball/`

## Dependency bootstrap

Run:

```powershell
.\Build-UwpDeps.ps1
```

This will:

- clone or update `external/uwp-dep`
- clone or update `external/SDL_mixer-src`
- build `SDL2_mixer` UWP x64
- stage the resulting `SDL2_mixer` files into `external/SDL2_mixer-uwp`

## Dependency layout

Put x64 UWP SDL2 and SDL2_mixer builds under:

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
```

The project automatically uses `external/uwp-dep/x64` for SDL2 when that repository is present.

If your dependency layout differs, edit `SpaceCadetPinballUWP/SDLUWP.props` or override the MSBuild properties there.

## First build target

1. Open `SpaceCadetPinball-UWP.sln` in Visual Studio.
2. Select `x64`.
3. Build `Debug`.
4. Deploy to `Local Machine`.

The expected smoke-test result is a dark SDL window with a green rectangle. Any key or controller button exits the smoke test.

## Real game build

Set the MSBuild property `UsePinballSource=true` to compile the real game sources through `pinball_uwp_main.cpp`.

For example:

```powershell
msbuild SpaceCadetPinball-UWP.sln /p:Configuration=Debug /p:Platform=x64 /p:UsePinballSource=true
```

Package the original game data under:

```text
SpaceCadetPinballUWP/Assets/Pinball/
```

The project automatically includes the files in `SpaceCadetPinballUWP/Assets/Pinball/` in the AppX/MSIX package.

The game data itself is not included in this repository.

## Xbox Dev Mode debugging

For Xbox-side debugging, use Visual Studio deployment instead of manually installing the local MSIX:

1. Open `SpaceCadetPinball-UWP.sln` in Visual Studio 2022.
2. Set `SpaceCadetPinballUWP` as the startup project.
3. Select `Debug | x64`.
4. In the debug target dropdown, choose `Remote Machine`.
5. Open the project properties for `SpaceCadetPinballUWP`, then go to `Configuration Properties -> Debugging`.
6. Set:
   - `Debugger to launch`: `Remote Machine`
   - `Machine Name`: your Xbox IP address only, for example `192.168.1.204`
   - `Authentication Type`: `Universal (Unencrypted Protocol)`
7. Press `F5` to deploy and debug, or `Ctrl + F5` to deploy without the debugger attached.

Useful notes:

- On Xbox, use the IP address rather than the console name if device discovery is flaky.
- `https://192.168.1.204:11443` is the Xbox Device Portal URL, not the value to paste into Visual Studio's `Machine Name` field.
- Visual Studio can install the remote debugger for Xbox automatically during the first debug session.
- The app writes debugger-visible startup messages with `OutputDebugString`, so early UWP/SDL progress should appear in the Visual Studio `Output` window once attached.
- A local log file is also attempted at:
  `LocalState\\spacecadet-uwp.log`

If deployment succeeds but the debugger does not attach, you can also try:

- `Debug -> Other Debug Targets -> Debug Installed App Package`
- Connection type: `Remote Machine`
- Address: Xbox IP
- Authentication: `Universal (Unencrypted Protocol)`
- Package: `Revive.SpaceCadetPinballUWP`

## Current status

- SDL UWP smoke build works with `external/uwp-dep/x64`.
- The real game source compiles into `SpaceCadetPinballUWP.exe` when `UsePinballSource=true`.
- SDL2_mixer was built from `external/SDL_mixer-src/VisualC-WinRT` and staged into `external/SDL2_mixer-uwp`.
- The app package now includes the added game assets from `SpaceCadetPinballUWP/Assets/Pinball`.
- Local Windows launch is still crashing inside `SDL2.dll` very early, so the next debugging pass should happen on Xbox Dev Mode with Visual Studio attached.
