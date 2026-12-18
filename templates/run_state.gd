extends Node

var pending_carry: bool = false
var carry_hp_ratio: float = 1.0
var carry_energy: float = 0.0
var carry_inertia: float = 0.0
var carry_max_combo: int = 0

func _ready() -> void:
    get_tree().auto_accept_quit = false

func _notification(what: int) -> void:
    if what == NOTIFICATION_WM_CLOSE_REQUEST:
        get_tree().quit()

func save_for_next_phase(player_node: Node) -> void:
    if player_node == null or not is_instance_valid(player_node):
        return
    var hp_now: float = float(player_node.get("hp"))
    var hp_max: float = maxf(1.0, float(player_node.get("max_hp")))
    carry_hp_ratio = clampf(hp_now / hp_max, 0.35, 1.0)
    carry_energy = clampf(float(player_node.get("energy")), 0.0, 100.0)
    carry_inertia = clampf(float(player_node.get("stored_inertia")), 0.0, 100.0)
    carry_max_combo = int(player_node.get("max_combo"))
    pending_carry = true

func consume_carry() -> Dictionary:
    var data: Dictionary = {
        "hp_ratio": carry_hp_ratio,
        "energy": carry_energy,
        "stored_inertia": carry_inertia,
        "max_combo": carry_max_combo
    }
    pending_carry = false
    return data

func clear() -> void:
    pending_carry = false
    carry_hp_ratio = 1.0
    carry_energy = 0.0
    carry_inertia = 0.0
    carry_max_combo = 0