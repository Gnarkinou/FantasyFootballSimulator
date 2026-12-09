#+feature dynamic-literals
package main
import "core:fmt"
//import "core:path"
import "core:strings"
import sdl "vendor:sdl3"
import img "vendor:sdl3/image"
import ttf "vendor:sdl3/ttf"

Pitch_Player :: struct {
	name:                string,
	number:              u8,
	surname:             string,
	race:                Race,
	coordinate:          [2]u8,
	init_size:           [2]int,
	rect:                sdl.FRect,
	tile:                ^Ground_Tile,
	strenght:            u8,
	agility:             u8,
	movement:            u8,
	armor:               u8,
	is_selected:         bool,
	is_hovered:          bool,
	is_opponent:         bool,
	has_moved:           bool,
	list_injuries:       [dynamic]Injuries,
	skill_access_simple: [dynamic]Skill_Access,
	skill_access_double: [dynamic]Skill_Access,
	value:               int,
	skills_strenght:     [dynamic]Strenght_Skills,
	skills_general:      [dynamic]General_Skills,
	skills_agility:      [dynamic]Agility_Skills,
	skills_mutation:     [dynamic]Mutation_Skills,
	skills_specials:     [dynamic]Special_Skills,
	position:            Positions_Players,
	hasmap_textures:     map[string]^sdl.Texture,
}

Injuries :: enum {
	commotion,
	broken_leg,
	broken_head,
	broken_neck,
	broken_arm,
	dead,
}

Positions_Players :: enum {
	lineman,
	blitzer,
	catcher,
	thrower,
	big_boy,
	blocker,
	runner,
}

Skill_Access :: enum {
	Mutation_Skills,
	Strenght_Skills,
	Agility_Skills,
	General_Skills,
}

Mutation_Skills :: enum {
	claw,
	long_tail,
	horn,
}

Strenght_Skills :: enum {
	hard_punch,
	guard,
	stay_still,
	though,
}

General_Skills :: enum {
	block,
	wrestle,
	sure_hands,
}

Special_Skills :: enum {
	slow_brain,
	lonely,
	throw_team_mate,
}

Agility_Skills :: enum {
	dodge,
	sprint,
	catch,
	throw,
}

Race :: enum {
	human,
	wood_elf,
	orc,
	skaven,
}

generate_player :: proc(
	state: ^Game_State,
	p_race: Race,
	p_position_player: Positions_Players,
	is_player: bool = true,
) {
	p := Pitch_Player {
		race        = p_race,
		position    = p_position_player,
		is_hovered  = false,
		is_selected = false,
		has_moved   = false,
		init_size   = {TILE_SIZE, TILE_SIZE},
	}
	i: int = 0

	if !is_player {
		i = len(state.team_opponent.list_players)
		if i > int(state.max_player_team) {
			fmt.println(
				"Error, state.list_opponent_players is already full, cannot add one more player",
			)
			return
		}
		p.is_opponent = true
		p.rect = state.list_grid_pitch_replacement_opponent[i].tile_rect
		p.tile = &state.list_grid_pitch_replacement_opponent[i]
		state.list_grid_pitch_replacement_opponent[i].has_player = true
		state.list_grid_pitch_replacement_opponent[i].player = &p
	} else {
		i = len(state.team_player.list_players)
		if i > int(state.max_player_team) {
			fmt.println("Error, state.list_players is already full, cannot add one more player")
			return
		}

		i = int(state.max_player_team) - i - 1 // This should be deleted, it is only for BeTa debug display
		p.is_opponent = false
		p.rect = state.list_grid_pitch_replacement_player[i].tile_rect
		p.tile = &state.list_grid_pitch_replacement_player[i]
		state.list_grid_pitch_replacement_player[i].has_player = true
		state.list_grid_pitch_replacement_player[i].player = &p
	}
	available_sprites: [dynamic]string = {"front_1", "back_1", "right_1", "left_1"}

	#partial switch p_race {
	case .human:
		#partial switch p_position_player {
		case .lineman:
			p.name = "3/4 de ligne"
			p.agility = 3
			p.armor = 9
			p.movement = 6
			p.strenght = 3
			p.skill_access_simple = {.General_Skills}
			p.skill_access_double = {.Agility_Skills, .Strenght_Skills}
			p.value = 50000
			for sprite_name in available_sprites {
				switch sprite_name {
				case "front_1":
					p.hasmap_textures[sprite_name] = load_player_texture(
						state,
						path = "sources/players/humans/lineman_front_red.png",
					)
				case "back_1":
					p.hasmap_textures[sprite_name] = load_player_texture(
						state,
						path = "sources/players/humans/lineman_back_red.png",
					)
				case "right_1":
					p.hasmap_textures[sprite_name] = load_player_texture(
						state,
						path = "sources/players/humans/lineman_right_red.png",
					)
				case "left_1":
					p.hasmap_textures[sprite_name] = load_player_texture(
						state,
						path = "sources/players/humans/lineman_left_red.png",
					)
				}
			}
		case .blitzer:
			p.name = "Blitzer"
			p.agility = 3
			p.armor = 9
			p.movement = 7
			p.strenght = 3
			p.skill_access_simple = {.General_Skills, .Strenght_Skills}
			p.skill_access_double = {.Agility_Skills}
			p.skills_general = {.block}
			p.value = 85000
			for sprite_name in available_sprites {
				switch sprite_name {
				case "front_1":
					p.hasmap_textures[sprite_name] = load_player_texture(
						state,
						path = "sources/players/humans/blitzer_front_red.png",
					)
				case "back_1":
					p.hasmap_textures[sprite_name] = load_player_texture(
						state,
						path = "sources/players/humans/blitzer_back_red.png",
					)
				case "right_1":
					p.hasmap_textures[sprite_name] = load_player_texture(
						state,
						path = "sources/players/humans/blitzer_right_red.png",
					)
				case "left_1":
					p.hasmap_textures[sprite_name] = load_player_texture(
						state,
						path = "sources/players/humans/blitzer_left_red.png",
					)
				}
			}

		case .thrower:
			p.name = "Thrower"
			p.agility = 3
			p.armor = 9
			p.movement = 6
			p.strenght = 3
			p.skill_access_simple = {.Agility_Skills, .General_Skills}
			p.skill_access_double = {.Strenght_Skills}
			p.skills_agility = {.throw}
			p.skills_general = {.sure_hands}
			p.value = 75000
			for sprite_name in available_sprites {
				switch sprite_name {
				case "front_1":
					p.hasmap_textures[sprite_name] = load_player_texture(
						state,
						path = "sources/players/humans/thrower_front_red.png",
					)
				case "back_1":
					p.hasmap_textures[sprite_name] = load_player_texture(
						state,
						path = "sources/players/humans/thrower_back_red.png",
					)
				case "right_1":
					p.hasmap_textures[sprite_name] = load_player_texture(
						state,
						path = "sources/players/humans/thrower_right_red.png",
					)
				case "left_1":
					p.hasmap_textures[sprite_name] = load_player_texture(
						state,
						path = "sources/players/humans/thrower_left_red.png",
					)
				}
			}

		case .big_boy:
			p.name = "Ogre"
			p.agility = 2
			p.armor = 10
			p.movement = 5
			p.strenght = 5
			p.skill_access_simple = {.Strenght_Skills}
			p.skill_access_double = {.General_Skills}
			p.skills_strenght = {.hard_punch, .though}
			p.skills_specials = {.slow_brain, .lonely, .throw_team_mate}
			p.value = 140000
		case .catcher:
			p.name = "Catcher"
			p.agility = 3
			p.armor = 8
			p.movement = 8
			p.strenght = 3
			p.skill_access_simple = {.Agility_Skills, .General_Skills}
			p.skill_access_double = {.Strenght_Skills}
			p.skills_agility = {.catch, .dodge}
			p.value = 75000
			for sprite_name in available_sprites {
				switch sprite_name {
				case "front_1":
					p.hasmap_textures[sprite_name] = load_player_texture(
						state,
						path = "sources/players/humans/catcher_front_red.png",
					)
				case "back_1":
					p.hasmap_textures[sprite_name] = load_player_texture(
						state,
						path = "sources/players/humans/catcher_back_red.png",
					)
				case "right_1":
					p.hasmap_textures[sprite_name] = load_player_texture(
						state,
						path = "sources/players/humans/catcher_right_red.png",
					)
				case "left_1":
					p.hasmap_textures[sprite_name] = load_player_texture(
						state,
						path = "sources/players/humans/catcher_left_red.png",
					)
				}
			}
		}
	case .orc:
		#partial switch p_position_player {
		case .lineman:
			p.name = "3/4 ork"
			p.agility = 3
			p.armor = 10
			p.movement = 6
			p.strenght = 3
			p.skill_access_simple = {.General_Skills}
			p.skill_access_double = {.Agility_Skills, .Strenght_Skills}
			p.value = 50000
		}
	}

	if is_player {
		append(&state.team_player.list_players, p)

		player := &state.team_player.list_players[len(state.team_player.list_players) - 1]
		tile := &state.list_grid_pitch_replacement_player[i]
		player.tile = tile
		player.rect = tile.tile_rect
		tile.has_player = true
		tile.player = player
	} else {
		append(&state.team_opponent.list_players, p)
		player := &state.team_opponent.list_players[len(state.team_opponent.list_players) - 1]
		tile := &state.list_grid_pitch_replacement_opponent[i]
		player.tile = tile
		player.rect = tile.tile_rect
		tile.has_player = true
		tile.player = player


	}
	fmt.println("The list of players is: ", state.team_player.list_players[:])
	fmt.println("The list of opponent players is: ", state.team_opponent.list_players[:])
}

load_player_texture :: proc(state: ^Game_State, path: string) -> (texture: ^sdl.Texture) {
	c_path := strings.clone_to_cstring(path, context.temp_allocator)
	if len(c_path) == 0 || len(path) == 0 {
		fmt.println("Error loading the c_path of: ", path)
		return nil
	}

	surface := sdl.LoadSurface(c_path)
	if surface == nil {
		fmt.println("Loading surface failed", sdl.GetError())
		return nil
	}
	defer sdl.DestroySurface(surface)

	details := sdl.GetPixelFormatDetails(surface.format)
	red_key := sdl.MapRGB(details, nil, 255, 0, 0)
	if !sdl.SetSurfaceColorKey(surface, true, red_key) {
		fmt.println("Failed to set surface color key: ", sdl.GetError())
	}

	texture = sdl.CreateTextureFromSurface(state.renderer, surface)
	if texture == nil {
		fmt.println("Error loading texture:", path, "Error:", sdl.GetError())
		return nil
	}

	if !sdl.SetTextureBlendMode(texture, sdl.BLENDMODE_BLEND) {
		fmt.println("Failed to enable texture blending: ", sdl.GetError())
		sdl.DestroyTexture(texture)
		return nil
	}
	return texture
}

clear_opponent_players_texture :: proc(state: ^Game_State) {
	fmt.println("Clearning the opponent team textures")
	for &player in state.team_opponent.list_players {
		for _, &texture in player.hasmap_textures {
			if texture == nil do continue
			sdl.DestroyTexture(texture)
		}
	}
	state.team_opponent = {}
}

clear_players_texture :: proc(state: ^Game_State) {
	fmt.println("Clearing the player team texture")
	for &player in state.team_player.list_players {
		for _, &texture in player.hasmap_textures {
			if texture == nil do continue
			sdl.DestroyTexture(texture)
		}
	}
	state.team_player = {}
}

draw_players :: proc(state: ^Game_State) {
	for &player in state.team_player.list_players {
		if player.rect.x > SCREEN_WIDTH || player.rect.x < -player.rect.w do continue
		if player.rect.y < -player.rect.h || player.rect.y > SCREEN_HEIGHT do continue

		tex := player.hasmap_textures["front_1"]
		if tex == nil {
			fmt.println("Error loading player rect texture for: ", player.name)
			continue
		}
		sdl.RenderTexture(state.renderer, tex, nil, &player.rect)
		if player.is_hovered {
			sdl.SetRenderDrawColor(state.renderer, 0, 0, 40, 50)
			sdl.RenderFillRect(state.renderer, &player.rect)
		}
		if player.is_selected {
			sdl.SetRenderDrawColor(state.renderer, 180, 0, 00, 70)
			sdl.RenderFillRect(state.renderer, &player.rect)
		}
	}

	for &player in state.team_opponent.list_players {
		if player.rect.x > SCREEN_WIDTH || player.rect.x < -player.rect.w do continue
		if player.rect.y < -player.rect.h || player.rect.y > SCREEN_HEIGHT do continue

		tex := player.hasmap_textures["front_1"]
		if tex == nil {
			fmt.println("Error loading player rect texture for: ", player.name)
			continue
		}
		sdl.RenderTexture(state.renderer, tex, nil, &player.rect)
		if player.is_hovered {
			sdl.SetRenderDrawColor(state.renderer, 0, 0, 40, 50)
			sdl.RenderFillRect(state.renderer, &player.rect)
		}
		if player.is_selected {
			sdl.SetRenderDrawColor(state.renderer, 180, 0, 00, 70)
			sdl.RenderFillRect(state.renderer, &player.rect)
		}
	}

}

resize_players_tiles :: proc(state: ^Game_State) {
	// This is buggy for now formula not good at all
	// See in pitch for inspiration
	/*
	for &player in state.team_player.list_players {
		if player.rect == {} do continue

		player.rect.x = (player.rect.x - f32(state.scroll_coord.x)) * f32(state.zoom)
		player.rect.y = (player.rect.y - f32(state.scroll_coord.y) * f32(state.zoom))
		player.rect.w = f32(player.init_size[0] * int(state.zoom))
		player.rect.h = f32(player.init_size[1] * int(state.zoom))
	}*/
}
