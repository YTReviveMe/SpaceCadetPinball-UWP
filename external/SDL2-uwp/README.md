# SDL2 UWP placeholder

Place the x64 UWP SDL2 build here before building `SpaceCadetPinballUWP`.

Expected layout:

```text
external/SDL2-uwp/
  include/
    SDL.h
    SDL_main.h
    ...
  lib/x64/
    SDL2.lib
  bin/x64/
    SDL2.dll
```

You can override these paths in Visual Studio or MSBuild by setting:

```text
SDL2UwpRoot
SDL2UwpIncludeDir
SDL2UwpLibDir
SDL2UwpBinDir
```
