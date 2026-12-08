package main

//import "core:fmt"
//import "core:strings"
//import sdl "vendor:sdl3"
//import ttf "vendor:sdl3/ttf"

beta_generate_team_player :: proc(state: ^Game_State) {
	generate_player(state, .human, .lineman, is_player = false)
	generate_player(state, .human, .blitzer, is_player = true)
	generate_player(state, .human, .catcher, is_player = false)
	generate_player(state, .human, .catcher, is_player = false)
	generate_player(state, .human, .thrower, is_player = true)
}
