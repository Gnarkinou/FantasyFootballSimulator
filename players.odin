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
	rect:                sdl.FRect,
	strenght:            u8,
	agility:             u8,
	movement:            u8,
	armor:               u8,
	is_selected:         bool,
	is_hovered:          bool,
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

generate_player :: proc(state: ^Game_State, p_race: Race, p_position_player: Positions_Players) {
	p := Pitch_Player {
		race        = p_race,
		position    = p_position_player,
		is_hovered  = false,
		is_selected = false,
	}
	p.rect = state.list_grid_pitch_replacement_opponent[0].tile_rect // This is BETA for now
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

	if len(state.team_player.list_players) > int(state.max_player_team) {
		fmt.println("Error, state.liste_players is already full, cannot add one more player")
		return
	}

	append(&state.team_player.list_players, p)
	fmt.println("The list of players is: ", state.team_player.list_players[:])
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
	fmt.println("Clearning the opponent teal textures")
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
		fmt.println("Trying to draw player: ", player.name)
		if player.rect.x > SCREEN_WIDTH || player.rect.x < -player.rect.w do continue
		if player.rect.y < -player.rect.h || player.rect.y > SCREEN_HEIGHT do continue

		//
		// BETA testing for now
		//
		fmt.println("OK to draw player !")
		tex := player.hasmap_textures["front_1"]
		if tex == nil {
			fmt.println("Error loading player rect texture")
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
