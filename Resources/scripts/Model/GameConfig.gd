class_name GameConfig
extends RefCounted
## MODEL: static game data (tower, enemy, level and wave tables).
## Read-only: nothing writes to these values at runtime. Runtime state lives in LevelModel.

## where progress, settings and key bindings are stored
const SAVE_DIR := "user://saves/"
const SAVE_PATH := "user://saves/save_01.tres"
const OPTIONS_SAVE_PATH := "user://saves/options_save.tres"
const KEYBINDS_PATH := "res://Resources/Config/keybinds.ini"

## main menu music: file name (Assets/Audio/Music/MenuMusic/<name>.mp3) -> title shown in the menu
const MENU_MUSIC := {
	"music0": "A Thousend Exotic Places",
	"music1": "Rising Tension",
	"music2": "Someday I Will",
}

const STARTING_BLOOD := 100.0
const MAIN_TOWER_HEALTH := 1000
const SECONDS_BETWEEN_WAVES := 1.0
const ENEMIES_PER_WAVE_MIN := 8
const ENEMIES_PER_WAVE_MAX := 15

## rof = seconds between shots, cost = blood needed to build
const TOWERS := {
	"Turret_one": {"damage": 3, "health": 100, "rangex": 4.5, "rangey": 20, "rof": 0.2, "cost": 0},
	"TeslaCoil": {"damage": 10, "health": 250, "rangex": 4.5, "rangey": 20, "rof": 1.5, "cost": 0},
	"Shotgun": {"damage": 10, "health": 250, "rangex": 4.5, "rangey": 20, "rof": 1.5, "cost": 0},
	"MissileTower": {"damage": 8, "health": 250, "rangex": 4.5, "rangey": 20, "rof": 1.2, "cost": 0},
	"RailTower": {"damage": 30, "health": 250, "rangex": 4.5, "rangey": 20, "rof": 2.5, "cost": 0},
}

## blood = reward when killed, damage = damage to the main tower, rod = seconds between those hits
const ENEMIES := {
	"Zombie01": {"hp": 12, "speed": 175, "blood": 2.5, "damage": 5, "rod": 2},
	"blokb": {"hp": 25, "speed": 100, "blood": 2, "damage": 3, "rod": 3}, # test and debug enemy
}

## difficulty tier of every level
const LEVEL_TIERS := {
	"level1": 1, "level2": 1, "level3": 1, "level4": 2, "level5": 2,
	"level6": 2, "level7": 3, "level8": 3, "level9": 3, "level10": 3,
	"level11": 4, "level12": 4, "level13": 4, "level14": 5, "level15": 5,
	"level16": 5, "level17": 6, "level18": 6, "level19": 6, "level20": 6,
	"level21": 7, "level22": 7, "level23": 7, "level24": 8, "level25": 8,
	"level26": 8, "level27": 9, "level28": 9, "level29": 9, "level30": 9,
	"level31": 10, "level32": 10, "level33": 10, "level34": 11, "level35": 11,
	"level36": 11, "level37": 12, "level38": 12, "level39": 12, "level40": 12,
	"level41": 13, "level42": 13, "level43": 13, "level44": 14, "level45": 14,
	"level46": 14, "level47": 15, "level48": 15, "level49": 15, "level50": 15,
}

## enemy types that can appear in a wave, per tier (tiers 2-15 have no enemies yet)
const WAVE_ENEMIES := {
	1: ["blokb", "Zombie01"],
	2: [], 3: [], 4: [], 5: [], 6: [], 7: [], 8: [],
	9: [], 10: [], 11: [], 12: [], 13: [], 14: [], 15: [],
}

## [min, max] seconds between two spawns, per tier
const WAVE_SPAWN_DELAYS := {
	1: [5, 8], 2: [4, 7], 3: [3, 6], 4: [5, 8], 5: [4, 7],
	6: [3, 6], 7: [5, 8], 8: [5, 8], 9: [4, 7], 10: [3, 6],
	11: [5, 8], 12: [4, 7], 13: [3, 6], 14: [5, 8], 15: [5, 8],
}
