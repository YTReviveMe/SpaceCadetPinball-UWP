param(
    [string]$Configuration = "Debug",
    [string]$Platform = "x64"
)

$ErrorActionPreference = "Stop"

if ($Platform -ne "x64") {
    throw "Only x64 is currently scripted for the UWP dependency bootstrap."
}

$repoRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$externalRoot = Join-Path $repoRoot "external"
$uwpDepRoot = Join-Path $externalRoot "uwp-dep"
$sdl2SrcRoot = Join-Path $externalRoot "SDL2-src"
$sdl2StageRoot = Join-Path $externalRoot "SDL2-uwp"
$sdlMixerSrcRoot = Join-Path $externalRoot "SDL_mixer-src"
$sdlMixerStageRoot = Join-Path $externalRoot "SDL2_mixer-uwp"
$freePatsRoot = Join-Path $externalRoot "freepats"
$msbuild = "C:\Program Files\Microsoft Visual Studio\2022\Community\MSBuild\Current\Bin\MSBuild.exe"

if (!(Test-Path $msbuild)) {
    throw "MSBuild was not found at '$msbuild'. Update Build-UwpDeps.ps1 if Visual Studio is installed elsewhere."
}

function Ensure-GitRepo {
    param(
        [string]$Path,
        [string]$Url,
        [string]$Branch = ""
    )

    if (!(Test-Path $Path)) {
        if ($Branch) {
            git clone --depth 1 --branch $Branch $Url $Path
        }
        else {
            git clone --depth 1 $Url $Path
        }
        return
    }

    if ($Branch) {
        git -C $Path fetch --depth 1 origin $Branch
        git -C $Path checkout $Branch
        git -C $Path pull --ff-only origin $Branch
    }
    else {
        git -C $Path pull --ff-only
    }
}

function Copy-ItemSafe {
    param(
        [string]$Source,
        [string]$Destination
    )

    if (!(Test-Path $Source)) {
        throw "Expected file not found: $Source"
    }

    $destinationDir = Split-Path -Parent $Destination
    if (!(Test-Path $destinationDir)) {
        New-Item -ItemType Directory -Force -Path $destinationDir | Out-Null
    }

    Copy-Item -Force $Source $Destination
}

function Update-TextFile {
    param(
        [string]$Path,
        [scriptblock]$Transform
    )

    $original = Get-Content $Path -Raw
    $updated = & $Transform $original
    if ($updated -ne $original) {
        Set-Content -Path $Path -Value $updated -NoNewline
    }
}

Ensure-GitRepo -Path $uwpDepRoot -Url "https://github.com/worleydl/uwp-dep.git"
Ensure-GitRepo -Path $sdl2SrcRoot -Url "https://github.com/libsdl-org/SDL.git" -Branch "SDL2"
Ensure-GitRepo -Path $sdlMixerSrcRoot -Url "https://github.com/libsdl-org/SDL_mixer.git" -Branch "SDL2"
Ensure-GitRepo -Path $freePatsRoot -Url "https://github.com/feross/freepats.git"

$sdl2BuildDir = Join-Path $sdl2SrcRoot ("VisualC-WinRT\x64\" + $Configuration + "\SDL-UWP")
$mixerProject = Join-Path $sdlMixerSrcRoot "VisualC-WinRT\SDL_mixer-UWP.vcxproj"
$mixerBuildDir = Join-Path $sdlMixerSrcRoot ("VisualC-WinRT\x64\" + $Configuration + "\SDL_mixer-UWP")

Update-TextFile -Path $mixerProject -Transform {
    param($content)

    $content = $content -replace '(?s)\s*<ItemGroup>\s*<ProjectReference Include="\.\.\\\.\.\\SDL\\VisualC-WinRT\\SDL-UWP\.vcxproj">.*?</ItemGroup>', ''
    $content = $content -replace '<WindowsTargetPlatformVersion>10\.0</WindowsTargetPlatformVersion>', '<WindowsTargetPlatformVersion>10.0.19041.0</WindowsTargetPlatformVersion>'
    $content = $content -replace '<WindowsTargetPlatformMinVersion>10\.0\.0\.0</WindowsTargetPlatformMinVersion>', '<WindowsTargetPlatformMinVersion>10.0.19041.0</WindowsTargetPlatformMinVersion>'
    $content = $content -replace '\.\.\\\.\.\\SDL\\include', '..\..\SDL2-uwp\include\SDL2'

    if ($content -notmatch 'src\\codecs\\remap_channels\.c') {
        $content = $content -replace '(<ClCompile Include="\.\.\\src\\codecs\\music_xmp\.c" />)', "`$1`r`n    <ClCompile Include=""..\src\codecs\remap_channels.c"" />"
    }

    if ($content -notmatch 'src\\codecs\\remap_channels\.h') {
        $content = $content -replace '(<ClInclude Include="\.\.\\src\\codecs\\music_xmp\.h" />)', "`$1`r`n    <ClInclude Include=""..\src\codecs\remap_channels.h"" />"
    }

    $debugX64LinkPatch = '$1' + "`r`n      <AdditionalLibraryDirectories>..\..\SDL2-uwp\lib\x64;%(AdditionalLibraryDirectories)</AdditionalLibraryDirectories>`r`n      <AdditionalDependencies>SDL2.lib;%(AdditionalDependencies)</AdditionalDependencies>"
    $releaseX64LinkPatch = '$1' + "`r`n      <AdditionalLibraryDirectories>..\..\SDL2-uwp\lib\x64;%(AdditionalLibraryDirectories)</AdditionalLibraryDirectories>`r`n      <AdditionalDependencies>SDL2.lib;%(AdditionalDependencies)</AdditionalDependencies>"
    $content = [regex]::Replace($content, '(?s)(<ItemDefinitionGroup Condition="''\$\(Configuration\)\|\$\(Platform\)''==''Debug\|x64''">.*?<Link>\s*<SubSystem>Console</SubSystem>\s*<IgnoreAllDefaultLibraries>false</IgnoreAllDefaultLibraries>\s*<GenerateWindowsMetadata>false</GenerateWindowsMetadata>)(?!\s*<AdditionalLibraryDirectories>)', $debugX64LinkPatch)
    $content = [regex]::Replace($content, '(?s)(<ItemDefinitionGroup Condition="''\$\(Configuration\)\|\$\(Platform\)''==''Release\|x64''">.*?<Link>\s*<SubSystem>Console</SubSystem>\s*<IgnoreAllDefaultLibraries>false</IgnoreAllDefaultLibraries>\s*<GenerateWindowsMetadata>false</GenerateWindowsMetadata>)(?!\s*<AdditionalLibraryDirectories>)', $releaseX64LinkPatch)
    return $content
}

& $msbuild (Join-Path $sdl2SrcRoot "VisualC-WinRT\SDL-UWP.sln") /p:Configuration=$Configuration /p:Platform=$Platform /v:minimal

Copy-ItemSafe (Join-Path $sdl2SrcRoot "include\SDL.h") (Join-Path $sdl2StageRoot "include\SDL2\SDL.h")
Copy-Item -Force (Join-Path $sdl2SrcRoot "include\*") (Join-Path $sdl2StageRoot "include\SDL2\") 
Copy-ItemSafe (Join-Path $sdl2BuildDir "SDL2.lib") (Join-Path $sdl2StageRoot "lib\x64\SDL2.lib")
Copy-ItemSafe (Join-Path $sdl2BuildDir "SDL2.dll") (Join-Path $sdl2StageRoot "bin\x64\SDL2.dll")

& $msbuild (Join-Path $sdlMixerSrcRoot "VisualC-WinRT\SDL_mixer-UWP.sln") /p:Configuration=$Configuration /p:Platform=$Platform /v:minimal

Copy-ItemSafe (Join-Path $sdlMixerSrcRoot "include\SDL_mixer.h") (Join-Path $sdlMixerStageRoot "include\SDL_mixer.h")
Copy-ItemSafe (Join-Path $mixerBuildDir "SDL2_mixer.lib") (Join-Path $sdlMixerStageRoot "lib\x64\SDL2_mixer.lib")
Copy-ItemSafe (Join-Path $mixerBuildDir "SDL2_mixer.dll") (Join-Path $sdlMixerStageRoot "bin\x64\SDL2_mixer.dll")

Write-Host "UWP dependency bootstrap complete."
Write-Host "SDL2 root:       $sdl2StageRoot"
Write-Host "SDL2_mixer root: $sdlMixerStageRoot"
Write-Host "FreePats root:   $freePatsRoot"
