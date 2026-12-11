#pragma once

#include "raylib.h"
#include "raymath.h"

class Player {

	Image player_sprite;

	Vector2 position = {0,0};

	int speed = 5;

	Player(Image& sprite) {
		player_sprite = sprite;
	}

	void update() {
		Vector2 vel = {0,0};
		if (IsKeyPressed(KEY_W))
			vel.y -= 1;
		if (IsKeyPressed(KEY_A))
			vel.x -= 1;
		if (IsKeyPressed(KEY_S))
			vel.y += 1;
		if (IsKeyPressed(KEY_D))
			vel.x += 1;

		if (Vector2Length(vel) > 0) {
			vel = Vector2Normalize(vel);
		}

		position.x += vel.x * speed;
		position.y += vel.y * speed;
	}
};
