package main

import "core:fmt"
import "core:strings"
import sdl "vendor:sdl3"
import img "vendor:sdl3/image"

resize_pitch_tiles_rect :: proc(state: ^Game_State) {
	for i := 0; i < HEIGHT_TILES_PITCH; i += 1 {
		for j := 0; j < WIDTH_TILES_PITCH; j += 1 {
			tile := &state.list_grid_pitch[j][i]
			tile.tile_rect.x = f32(
				TILE_SIZE * j * int(state.zoom) - state.scroll_coord[0] * int(state.zoom),
			)
			tile.tile_rect.y = f32(
				TILE_SIZE * i * int(state.zoom) - state.scroll_coord[1] * int(state.zoom),
			)
			tile.tile_rect.w = f32(TILE_SIZE * int(state.zoom))
			tile.tile_rect.h = f32(TILE_SIZE * int(state.zoom))
		}
	}

	for i := 0; i < int(state.max_player_team); i += 1 {
		tile := &state.list_grid_pitch_replacement_player[i]
		tile.tile_rect.x = f32(
			TILE_SIZE * (WIDTH_TILES_PITCH + 2) * int(state.zoom) -
			state.scroll_coord[0] * int(state.zoom),
		)
		tile.tile_rect.y = f32(
			TILE_SIZE * (HEIGHT_TILES_PITCH - i - 2) * int(state.zoom) -
			state.scroll_coord[1] * int(state.zoom),
		)
		tile.tile_rect.w = f32(TILE_SIZE * int(state.zoom))
		tile.tile_rect.h = f32(TILE_SIZE * int(state.zoom))

		tile2 := &state.list_grid_pitch_replacement_opponent[i]
		tile2.tile_rect.x = f32(
			TILE_SIZE * (WIDTH_TILES_PITCH + 3) * int(state.zoom) -
			state.scroll_coord[0] * int(state.zoom),
		)
		tile2.tile_rect.y = f32(
			TILE_SIZE * (i + 1) * int(state.zoom) - state.scroll_coord[1] * int(state.zoom),
		)
		tile2.tile_rect.w = f32(TILE_SIZE * int(state.zoom))
		tile2.tile_rect.h = f32(TILE_SIZE * int(state.zoom))
	}
}

init_pitch :: proc(state: ^Game_State) {
	path: string

	#partial switch state.pitch_state {
	case .placement_player, .placement_opponent:
		for i := 0; i < int(state.max_player_team); i += 1 {
			path = "sources/tiles_pitch/pitch_2/grass_1.png"
			tile := &state.list_grid_pitch_replacement_player[i]
			tile2 := &state.list_grid_pitch_replacement_opponent[i]
			tile.is_outside_pitch = true
			tile2.is_outside_pitch = true

			tile.tile_rect.x = f32(
				TILE_SIZE * (WIDTH_TILES_PITCH + 2) * int(state.zoom) -
				state.scroll_coord[0] * int(state.zoom),
			)
			tile.tile_rect.y = f32(
				TILE_SIZE * (HEIGHT_TILES_PITCH - i - 2) * int(state.zoom) -
				state.scroll_coord[1] * int(state.zoom),
			)
			tile.tile_rect.w = f32(TILE_SIZE * int(state.zoom))
			tile.tile_rect.h = f32(TILE_SIZE * int(state.zoom))

			tile2.tile_rect.x = f32(
				TILE_SIZE * (WIDTH_TILES_PITCH + 3) * int(state.zoom) -
				state.scroll_coord[0] * int(state.zoom),
			)
			tile2.tile_rect.y = f32(
				TILE_SIZE * (i + 1) * int(state.zoom) - state.scroll_coord[1] * int(state.zoom),
			)
			tile2.tile_rect.w = f32(TILE_SIZE * int(state.zoom))
			tile2.tile_rect.h = f32(TILE_SIZE * int(state.zoom))

			c_path := strings.clone_to_cstring(path, context.temp_allocator)
			if len(c_path) == 0 || len(path) == 0 {
				fmt.println("Error loading the c_path of: ", path)
				continue
			}
			texture := img.LoadTexture(state.renderer, c_path)
			if texture == nil {
				fmt.println("Error loading texture:", path, "Error:", sdl.GetError())
				continue
			}
			if !sdl.SetTextureBlendMode(texture, sdl.BLENDMODE_BLEND) {
				fmt.println("Failed to enable texture blending: ", sdl.GetError())
				sdl.DestroyTexture(texture)
				continue
			}
			tile.texture = texture
			tile2.texture = texture
		}
	}

	for i := 0; i < HEIGHT_TILES_PITCH; i += 1 {
		for j := 0; j < WIDTH_TILES_PITCH; j += 1 {
			path = "sources/tiles_pitch/pitch_2/grass_1.png"
			tile := &state.list_grid_pitch[j][i]
			tile.is_touchdown = false
			tile.has_ball = false
			tile.has_player = false
			tile.is_hovered = false
			tile.is_selected = false
			tile.is_outside_pitch = false
			tile.tile_rect.x = f32(TILE_SIZE * j * int(state.zoom) - state.scroll_coord[0])
			tile.tile_rect.y = f32(TILE_SIZE * i * int(state.zoom) - state.scroll_coord[1])
			tile.tile_rect.w = f32(TILE_SIZE * int(state.zoom))
			tile.tile_rect.h = f32(TILE_SIZE * int(state.zoom))

			switch j {
			case 0:
				path = "sources/tiles_pitch/pitch_2/border_left_marks.png"
			case 3:
				path = "sources/tiles_pitch/pitch_2/border_right_marks.png"
			case WIDTH_TILES_PITCH - 4:
				path = "sources/tiles_pitch/pitch_2/border_left_marks.png"
			case WIDTH_TILES_PITCH - 1:
				path = "sources/tiles_pitch/pitch_2/border_right_marks.png"
			}

			switch i {
			case 0:
				path = "sources/tiles_pitch/pitch_2/border_bottom_marks.png"
				state.list_grid_pitch[j][i].is_touchdown = true
			case 1:
				if j == 0 {
					path = "sources/tiles_pitch/pitch_2/border_corner_top_left.png"
				} else if j == WIDTH_TILES_PITCH - 1 {
					path = "sources/tiles_pitch/pitch_2/border_corner_top_right.png"
				}
			case int((HEIGHT_TILES_PITCH / 2) - 1):
				if j == int(WIDTH_TILES_PITCH / 2) {
					path = "sources/tiles_pitch/pitch_2/middle_circle_top.png"
				}
			case HEIGHT_TILES_PITCH / 2:
				if j == int(WIDTH_TILES_PITCH / 2) {
					path = "sources/tiles_pitch/pitch_2/middle_circle_down.png"
				}
			case HEIGHT_TILES_PITCH - 2:
				if j == WIDTH_TILES_PITCH - 1 {
					path = "sources/tiles_pitch/pitch_2/border_corner_bottom_right.png"
				} else if j == 0 {
					path = "sources/tiles_pitch/pitch_2/border_corner_bottom_left.png"
				}
			case HEIGHT_TILES_PITCH - 1:
				path = "sources/tiles_pitch/pitch_2/border_top_marks.png"
				state.list_grid_pitch[j][i].is_touchdown = true
			}

			c_path := strings.clone_to_cstring(path, context.temp_allocator)
			if len(c_path) == 0 || len(path) == 0 {
				fmt.println("Error loading the c_path of: ", path)
				continue
			}
			texture := img.LoadTexture(state.renderer, c_path)
			if texture == nil {
				fmt.println("Error loading texture:", path, "Error:", sdl.GetError())
				continue
			}
			if !sdl.SetTextureBlendMode(texture, sdl.BLENDMODE_BLEND) {
				fmt.println("Failed to enable texture blending: ", sdl.GetError())
				sdl.DestroyTexture(texture)
				continue
			}
			tile.texture = texture
		}
	}
}

draw_pitch :: proc(state: ^Game_State) {
	for &tile_h in state.list_grid_pitch {
		for &tile in tile_h {
			if tile.tile_rect.x > SCREEN_WIDTH || tile.tile_rect.x < -tile.tile_rect.w do continue
			if tile.tile_rect.y < -tile.tile_rect.h || tile.tile_rect.y > SCREEN_HEIGHT do continue
			if tile.texture == nil {
				fmt.println("Error loading tile texture")
				continue
			}
			sdl.RenderTexture(state.renderer, tile.texture, nil, &tile.tile_rect)

			if tile.is_hovered {
				sdl.SetRenderDrawColor(state.renderer, 0, 0, 40, 50)
				sdl.RenderFillRect(state.renderer, &tile.tile_rect)
			}
			if tile.is_selected {
				sdl.SetRenderDrawColor(state.renderer, 180, 0, 00, 70)
				sdl.RenderFillRect(state.renderer, &tile.tile_rect)
			}
		}
	}

	#partial switch state.pitch_state {
	case .placement_player, .placement_opponent:
		for &tile in state.list_grid_pitch_replacement_player {
			if tile.tile_rect.x > SCREEN_WIDTH || tile.tile_rect.x < -tile.tile_rect.w do continue
			if tile.tile_rect.y < -tile.tile_rect.h || tile.tile_rect.y > SCREEN_HEIGHT do continue
			if tile.texture == nil {
				fmt.println("Error loading tile texture from list_grid_pitch_replacement_player")
				continue
			}
			sdl.RenderTexture(state.renderer, tile.texture, nil, &tile.tile_rect)

			if tile.is_hovered {
				sdl.SetRenderDrawColor(state.renderer, 0, 0, 40, 50)
				sdl.RenderFillRect(state.renderer, &tile.tile_rect)
			}

		}

		for &tile in state.list_grid_pitch_replacement_opponent {
			if tile.tile_rect.x > SCREEN_WIDTH || tile.tile_rect.x < -tile.tile_rect.w do continue
			if tile.tile_rect.y < -tile.tile_rect.h || tile.tile_rect.y > SCREEN_HEIGHT do continue
			if tile.texture == nil {
				fmt.println("Error loading tile texture from list_grid_pitch_replacement_player")
				continue
			}
			sdl.RenderTexture(state.renderer, tile.texture, nil, &tile.tile_rect)

			if tile.is_hovered {
				sdl.SetRenderDrawColor(state.renderer, 0, 0, 40, 50)
				sdl.RenderFillRect(state.renderer, &tile.tile_rect)
			}

		}
	}
}

handle_events_pitch :: proc(state: ^Game_State) {
	event: sdl.Event
	for sdl.PollEvent(&event) {
		#partial switch event.type {
		case .QUIT:
			state.is_running = false
		case .KEY_DOWN:
			resized_needed: bool = false
			fmt.println("The key pressed is: ", event.key.scancode)
			if event.key.scancode == .ESCAPE do state.is_running = false
			if event.key.scancode == .DOWN {
				resized_needed = true
				state.scroll_coord[1] += int(state.scroll_delta)
				if state.scroll_coord[1] >= 1200 * int(state.zoom) do state.scroll_coord[1] = 1200 * int(state.zoom)
				fmt.println("Adding to the scrolling")
			} else if event.key.scancode == .UP {
				resized_needed = true
				state.scroll_coord[1] -= int(state.scroll_delta)
				if state.scroll_coord[1] < -40 * int(state.scroll_delta) do state.scroll_coord[1] = -40 * int(state.scroll_delta)
				fmt.println("Adding to the scrolling")
			} else if event.key.scancode == .RIGHT {
				resized_needed = true
				state.scroll_coord[0] += int(state.scroll_delta)
				if state.scroll_coord[0] >= 500 * int(state.zoom) do state.scroll_coord[0] = 500 * int(state.zoom)
				fmt.println("Adding to the scrolling")
			} else if event.key.scancode == .LEFT {
				resized_needed = true
				state.scroll_coord[0] -= int(state.scroll_delta)
				if state.scroll_coord[0] < -40 * int(state.scroll_delta) do state.scroll_coord[0] = -40 * int(state.scroll_delta)
				fmt.println("Adding to the scrolling")
			} else if event.key.scancode == .KP_PLUS {
				resized_needed = true
				state.zoom += 1
				if state.zoom >= state.zoom_max do state.zoom = state.zoom_max
				fmt.println("Zooming in")
			} else if event.key.scancode == .KP_MINUS {
				resized_needed = true
				state.zoom -= 1
				if state.zoom <= 0 do state.zoom = 1
				fmt.println("Zooming out")
			}

			fmt.println("Clicked on: ", event.key.scancode)
			fmt.println("Coordonates: ", state.scroll_coord)
			fmt.println("Zoom factor: ", state.zoom)

			if resized_needed {
				resize_pitch_tiles_rect(state)
				resize_players_tiles(state)
			}
		case .MOUSE_MOTION:
			mouse_motion_x: f32 = event.motion.x
			mouse_motion_y: f32 = event.motion.y
			//fmt.println("The mouse coord is: ", mouse_motion_x, mouse_motion_y)

			for &tile_h in state.list_grid_pitch {
				for &tile in tile_h {
					if mouse_motion_x < tile.tile_rect.x ||
					   mouse_motion_x > tile.tile_rect.x + tile.tile_rect.w {
						tile.is_hovered = false
						if tile.has_player do tile.player.is_hovered = false
						continue
					}
					if mouse_motion_y < tile.tile_rect.y ||
					   mouse_motion_y > tile.tile_rect.y + tile.tile_rect.h {
						tile.is_hovered = false
						if tile.has_player do tile.player.is_hovered = false
						continue
					}
					tile.is_hovered = true
					if tile.has_player do tile.player.is_hovered = true
				}
			}

			for &tile in state.list_grid_pitch_replacement_player {
				if mouse_motion_x < tile.tile_rect.x ||
				   mouse_motion_x > tile.tile_rect.x + tile.tile_rect.w {
					tile.is_hovered = false
					if tile.has_player do tile.player.is_hovered = false
					continue
				}
				if mouse_motion_y < tile.tile_rect.y ||
				   mouse_motion_y > tile.tile_rect.y + tile.tile_rect.h {
					tile.is_hovered = false
					if tile.has_player do tile.player.is_hovered = false
					continue
				}
				tile.is_hovered = true
				if tile.has_player do tile.player.is_hovered = true
			}

			for &tile in state.list_grid_pitch_replacement_opponent {
				if mouse_motion_x < tile.tile_rect.x ||
				   mouse_motion_x > tile.tile_rect.x + tile.tile_rect.w {
					tile.is_hovered = false
					if tile.has_player do tile.player.is_hovered = false
					continue
				}
				if mouse_motion_y < tile.tile_rect.y ||
				   mouse_motion_y > tile.tile_rect.y + tile.tile_rect.h {
					tile.is_hovered = false
					if tile.has_player do tile.player.is_hovered = false
					continue
				}
				tile.is_hovered = true
				if tile.has_player do tile.player.is_hovered = true
			}
		case .MOUSE_BUTTON_DOWN:
			fmt.println("Bouton clicked: ", event.button.button)
			mouse_motion_x := event.motion.x
			mouse_motion_y := event.motion.y
			fmt.println("The mouse is at: ", mouse_motion_x, mouse_motion_y)
			right_click: u8 = 3
			left_click: u8 = 1
			if event.button.button == right_click do clear_selected(state)
			if event.button.button == left_click {
				select_tile(state, mouse_motion_x, mouse_motion_y)
				select_tiles_placement(state, mouse_motion_x, mouse_motion_y)
			}
		}
	}
}

select_tile :: proc(state: ^Game_State, mouse_x: f32, mouse_y: f32) {
	fmt.println("Running the select_tile function now...")
	for &tile_h in state.list_grid_pitch {
		for &tile in tile_h {
			if mouse_x < tile.tile_rect.x || mouse_x > tile.tile_rect.x + tile.tile_rect.w do continue
			if mouse_y < tile.tile_rect.y || mouse_y > tile.tile_rect.y + tile.tile_rect.h do continue

			if tile.has_player && tile.player.is_opponent {
				tile.player.is_selected = true
				state.opponent_player_selected = tile.player
			}
			if tile.has_player && !tile.player.is_opponent {
				tile.player.is_selected = true
				state.player_selected = tile.player
			}
			fmt.println(
				"The lenght of the list selected tiles is: ",
				len(state.list_selected_tiles),
			)
			if len(state.list_selected_tiles) > 0 {
				if state.list_selected_tiles[len(state.list_selected_tiles) - 1] == &tile {
					pop(&state.list_selected_tiles)
					fmt.println("Unselecting the tile")
					tile.is_selected = false
					for &t in state.list_selected_tiles {
						if t == &tile do tile.is_selected = true
					}
					return
				}
			}

			fmt.println("Selecting a tile !")
			tile.is_selected = true
			append(&state.list_selected_tiles, &tile)
		}
	}
}

select_tiles_placement :: proc(state: ^Game_State, mouse_x: f32, mouse_y: f32) {
	fmt.println("Running the select_tile placement function now...")
	for &tile in state.list_grid_pitch_replacement_opponent {
		if mouse_x < tile.tile_rect.x || mouse_x > tile.tile_rect.x + tile.tile_rect.w do continue
		if mouse_y < tile.tile_rect.y || mouse_y > tile.tile_rect.y + tile.tile_rect.h do continue

		if tile.has_player && tile.player.is_opponent {
			tile.player.is_selected = true
			state.opponent_player_selected = tile.player

		}
		if tile.has_player && !tile.player.is_opponent {
			tile.player.is_selected = true
			state.player_selected = tile.player
		}
		fmt.println(state.list_selected_tiles[:])

		if len(state.list_selected_tiles) > 0 {
			fmt.println("The lenght of the list is :", len(state.list_selected_tiles))
			if state.list_selected_tiles[len(state.list_selected_tiles) - 1] == &tile {
				pop(&state.list_selected_tiles)
				fmt.println("Unselecting the tile")
				tile.is_selected = false
				for &t in state.list_selected_tiles {
					if t == &tile do tile.is_selected = true
				}
				return
			}
		}

		fmt.println("Selecting a tile !")
		tile.is_selected = true
		append(&state.list_selected_tiles, &tile)
	}

	for &tile in state.list_grid_pitch_replacement_opponent {
		if mouse_x < tile.tile_rect.x || mouse_x > tile.tile_rect.x + tile.tile_rect.w do continue
		if mouse_y < tile.tile_rect.y || mouse_y > tile.tile_rect.y + tile.tile_rect.h do continue

		if tile.has_player && tile.player.is_opponent {
			tile.player.is_selected = true
			state.opponent_player_selected = tile.player

		}
		if tile.has_player && !tile.player.is_opponent {
			tile.player.is_selected = true
			state.player_selected = tile.player
		}

		fmt.println(state.list_selected_tiles[:])
		if len(state.list_selected_tiles) > 0 {
			fmt.println("The lenght of the list is :", len(state.list_selected_tiles))
			if state.list_selected_tiles[len(state.list_selected_tiles) - 1] == &tile {
				pop(&state.list_selected_tiles)
				fmt.println("Unselecting the tile")
				tile.is_selected = false
				for &t in state.list_selected_tiles {
					if t == &tile do tile.is_selected = true
				}
				fmt.println(state.list_selected_tiles[:])
				return
			}
		}

		fmt.println("Selecting a tile !")
		tile.is_selected = true
		append(&state.list_selected_tiles, &tile)
	}
}

clear_selected :: proc(state: ^Game_State) {
	fmt.println("Running clear selected function")
	for &tile in state.list_selected_tiles {
		if tile == nil do continue
		tile.is_selected = false
	}
	state.list_selected_tiles = {}

	for &tile_h in state.list_grid_pitch {
		if tile_h == {} do continue
		for &tile in tile_h {
			if tile == {} do continue
			tile.is_selected = false
		}
	}

	if state.opponent_player_selected != nil {
		state.opponent_player_selected.is_selected = false
		state.opponent_player_selected = {}
	}

	if state.player_selected != nil {
		state.player_selected.is_selected = false
		state.player_selected = {}
	}
}

clear_pitch :: proc(state: ^Game_State) {
	fmt.println("Clearing all the pitch tiles")
	clear_selected(state)
	fmt.println("Clearing all textures tiles now")
	for &tile_h in state.list_grid_pitch {
		for &tile in tile_h {
			if tile.texture == nil do continue
			sdl.DestroyTexture(tile.texture)
		}
	}

	fmt.println("Clearing the grid replacement players")
	for &tile in state.list_grid_pitch_replacement_player {
		if tile.texture == nil do continue
		sdl.DestroyTexture(tile.texture)
	}

	fmt.println("Clearing the grid replacement opponent")
	for &tile in state.list_grid_pitch_replacement_opponent {
		if tile.texture == nil do continue
		sdl.DestroyTexture(tile.texture)
	}

	state.list_grid_pitch = {}
	state.list_grid_pitch_replacement_opponent = {}
	state.list_grid_pitch_replacement_player = {}
}
