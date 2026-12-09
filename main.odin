#+feature dynamic-literals
package main

import "core:fmt"
//import "core:strings"
import sdl "vendor:sdl3"
import ttf "vendor:sdl3/ttf"

SCREEN_WIDTH :: 1280
SCREEN_HEIGHT :: 1024
TILE_SIZE :: 64
WIDTH_TILES_PITCH :: 15
HEIGHT_TILES_PITCH :: 28

Game_State :: struct {
	window:                               ^sdl.Window,
	renderer:                             ^sdl.Renderer,
	scroll_coord:                         [2]int,
	zoom:                                 u8,
	zoom_max:                             u8,
	is_running:                           bool,
	is_pause:                             bool,
	scroll_delta:                         u8,
	list_grid_pitch:                      [WIDTH_TILES_PITCH][HEIGHT_TILES_PITCH]Ground_Tile,
	max_player_team:                      u8,
	list_grid_pitch_replacement_player:   [16]Ground_Tile,
	list_grid_pitch_replacement_opponent: [16]Ground_Tile,
	list_selected_tiles:                  [dynamic]^Ground_Tile,
	//selected_first_grid:                  ^Ground_Tile, // A refaire avec une liste dynamic de tiles que l'on peut sélectionner - déselectionner
	//selected_second_grid:                 ^Ground_Tile,
	player_selected:                      ^Pitch_Player,
	opponent_player_selected:             ^Pitch_Player,
	font:                                 ^ttf.Font,
	mode:                                 Game_Mode,
	pitch_state:                          Pitch_phase,
	team_player:                          Team,
	team_opponent:                        Team,
}

Team :: struct {
	race:         Race,
	money:        int,
	list_players: [dynamic]Pitch_Player,
}

Ground_Tile :: struct {
	tile_rect:        sdl.FRect,
	coord:            [2]u8,
	texture:          ^sdl.Texture,
	has_player:       bool,
	player:           ^Pitch_Player,
	has_ball:         bool,
	is_outside_pitch: bool,
	is_touchdown:     bool,
	is_selected:      bool,
	is_hovered:       bool,
	is_path:          bool,
}


Game_Mode :: enum {
	pitch,
	home,
}

Pitch_phase :: enum {
	placement_player,
	placement_opponent,
	player_turn,
	opponent_turn,
	touchdown_celebration,
}

main :: proc() {
	if !sdl.Init({.VIDEO}) {
		fmt.println("Initializing sdl video failed: ", sdl.GetError())
		return
	}
	defer sdl.Quit()

	state := Game_State { 	// This is state for testing
		is_running      = true,
		is_pause        = false,
		mode            = .pitch,
		pitch_state     = .placement_player,
		zoom            = 1,
		zoom_max        = 4,
		scroll_coord    = {0, 0},
		scroll_delta    = 10,
		max_player_team = 16,
	}

	state.window = sdl.CreateWindow("Rugby Fantasy Simulator 0.0", SCREEN_WIDTH, SCREEN_HEIGHT, {})
	if state.window == nil {
		fmt.println("Error creating the game window: ", sdl.GetError())
		return
	}
	defer sdl.DestroyWindow(state.window)

	state.renderer = sdl.CreateRenderer(state.window, nil)
	if state.renderer == nil {
		fmt.println("Error creating the sdl rendrere: ", sdl.GetError())
		return
	}
	defer sdl.DestroyRenderer(state.renderer)

	vsync_ok := sdl.SetRenderVSync(state.renderer, 1)
	if !vsync_ok {
		fmt.println("Vsync failed")
		sdl.SetHint(sdl.HINT_RENDER_VSYNC, "1")
	}

	sdl.SetRenderDrawBlendMode(state.renderer, sdl.BLENDMODE_BLEND)
	init_pitch(&state)
	defer clear_all(&state)

	beta_generate_team_player(&state)

	for state.is_running {
		handle_events(&state)
		update(&state)
		render(&state)
	}
}

handle_events :: proc(state: ^Game_State) {
	#partial switch state.mode {
	case .pitch:
		handle_events_pitch(state)
	case .home:
		fmt.println("Running the placeholder handle_events_home")
	}
}

update :: proc(state: ^Game_State) {

}

render :: proc(state: ^Game_State) {
	if !sdl.SetRenderDrawColor(state.renderer, 20, 20, 20, 255) {
		fmt.println("SetRenderDrawColor failed: ", sdl.GetError())
	}
	if !sdl.RenderClear(state.renderer) do fmt.println("Renderer clear failed: ", sdl.GetError())
	draw_pitch(state)
	draw_players(state) // THIS IS BETA FOR NOW
	sdl.RenderPresent(state.renderer)
}

clear_all :: proc(state: ^Game_State) {
	fmt.println("Calling clear all")
	clear_pitch(state)
	clear_opponent_players_texture(state)
	clear_players_texture(state)
}
