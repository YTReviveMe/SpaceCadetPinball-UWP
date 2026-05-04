#include <windows.h>
#include <SDL.h>
#include <SDL_main.h>

using namespace Platform;

extern "C" int SDL_main(int argc, char* argv[]);

static int bootstrap(int argc, char** argv)
{
	return SDL_main(argc, argv);
}

int CALLBACK WinMain(HINSTANCE, HINSTANCE, LPSTR, int)
{
	return SDL_WinRTRunApp(bootstrap, nullptr);
}
