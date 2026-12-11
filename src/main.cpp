#include "raylib.h"

#include "player.h"

constexpr int WIDTH = 1000;
constexpr int HEIGHT = 800;

int main() {
	InitWindow(WIDTH,HEIGHT,"Vampire shitters");

	while (!WindowShouldClose()) {
		BeginDrawing();

		ClearBackground(RAYWHITE);

		EndDrawing();
	}

	CloseWindow();
}
