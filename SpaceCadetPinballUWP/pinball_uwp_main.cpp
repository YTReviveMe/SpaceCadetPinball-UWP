#include "../SpaceCadetPinball/pch.h"
#include "../SpaceCadetPinball/winmain.h"

extern "C" int SDL_main(int, char**)
{
	return winmain::WinMain("");
}
