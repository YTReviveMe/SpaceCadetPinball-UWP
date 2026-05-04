# SDL2_mixer UWP placeholder

Place the x64 UWP SDL2_mixer build here before building `SpaceCadetPinballUWP`.

Expected layout:

```text
external/SDL2_mixer-uwp/
  include/
    SDL_mixer.h
  lib/x64/
    SDL2_mixer.lib
  bin/x64/
    SDL2_mixer.dll
```

Add any codec DLLs required by your SDL2_mixer build to `bin/x64/` and include them in the UWP project before packaging.

You can override these paths in Visual Studio or MSBuild by setting:

```text
SDL2MixerUwpRoot
SDL2MixerUwpIncludeDir
SDL2MixerUwpLibDir
SDL2MixerUwpBinDir
```
