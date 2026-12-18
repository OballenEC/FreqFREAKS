extends Node

const SAVE_PATH := "user://freq_freaks_rpg.cfg"

var level: int = 1
var xp: int = 0
var xp_to_next: int = 2
var kills: int = 0

func _ready() -> void:
    load_progress()

func register_kill(amount: int = 1) -> void:
    kills += amount
    xp += amount
    var leveled: bool = false
    while xp >= xp_to_next:
        xp -= xp_to_next
        level += 1
        xp_to_next += 1
        leveled = true
    if leveled or amount > 0:
        save_progress()

func damage_mult() -> float:
    return 1.0 + float(level - 1) * 0.12

func hp_mult() -> float:
    return 1.0 + float(level - 1) * 0.10

func reset_progress() -> void:
    level = 1
    xp = 0
    xp_to_next = 2
    kills = 0
    save_progress()

func save_progress() -> void:
    var cfg := ConfigFile.new()
    cfg.set_value("rpg", "level", level)
    cfg.set_value("rpg", "xp", xp)
    cfg.set_value("rpg", "xp_to_next", xp_to_next)
    cfg.set_value("rpg", "kills", kills)
    cfg.save(SAVE_PATH)

func load_progress() -> void:
    var cfg := ConfigFile.new()
    var err := cfg.load(SAVE_PATH)
    if err == OK:
        level = int(cfg.get_value("rpg", "level", 1))
        xp = int(cfg.get_value("rpg", "xp", 0))
        xp_to_next = int(cfg.get_value("rpg", "xp_to_next", 2))
        kills = int(cfg.get_value("rpg", "kills", 0))