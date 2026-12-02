#+feature dynamic-literals
package main
import "core:fmt"
//import "core:strings"
import sdl "vendor:sdl3"
import ttf "vendor:sdl3/ttf"

Pitch_Player :: struct {
	name:                string,
	surname:             string,
	race:                Race,
	coordinate:          [2]u8,
	rect:                sdl.FRect,
	texture:             ^sdl.Texture,
	strenght:            u8,
	agility:             u8,
	movement:            u8,
	armor:               u8,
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
		race     = p_race,
		position = p_position_player,
	}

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

	if len(state.list_pitch_players) > int(state.max_player_team) {
		fmt.println("Error, state.liste_players is already full, cannot add one more player")
		return
	}
	append(&state.list_pitch_players, p)
	fmt.println("The list of players is: ", state.list_pitch_players[:])
}
