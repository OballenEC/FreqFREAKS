extends StaticBody3D

@export var freq_id: int = 0
@export var resonance_radius: float = 3.8
@export var active_color: Color = Color(0.2, 1.0, 0.45, 1.0)

var base_colors: Array[Color] = [
    Color(1.0, 0.15, 0.25, 1.0),
    Color(0.75, 0.2, 1.0, 1.0),
    Color(0.1, 0.9, 1.0, 1.0)
]
var is_activated: bool = false
var mat: StandardMaterial3D
var light: OmniLight3D
var wrong_flash: float = 0.0

func _ready() -> void:
    mat = StandardMaterial3D.new()
    mat.albedo_color = base_colors[clampi(freq_id, 0, 2)]
    mat.emission_enabled = true
    mat.emission = base_colors[clampi(freq_id, 0, 2)]
    mat.emission_energy_multiplier = 1.6
    $MeshInstance3D.material_override = mat

    light = get_node_or_null("OmniLight3D")
    if light:
        light.light_color = base_colors[clampi(freq_id, 0, 2)]
        light.light_energy = 1.5

func force_activate() -> bool:
    if is_activated:
        return false
    is_activated = true
    if mat:
        mat.albedo_color = active_color
        mat.emission = active_color
        mat.emission_energy_multiplier = 3.2
    if light:
        light.light_color = active_color
        light.light_energy = 3.0
    return true

func try_resonate(player_freq: int, player_pos: Vector3) -> bool:
    if is_activated:
        return false
    if player_pos.distance_to(global_position) > resonance_radius:
        return false

    if player_freq != freq_id:
        wrong_flash = 0.35
        if mat:
            mat.emission = Color(1.0, 0.05, 0.05, 1.0)
            mat.emission_energy_multiplier = 2.6
        return false

    return force_activate()

func _physics_process(delta: float) -> void:
    if wrong_flash > 0.0 and not is_activated:
        wrong_flash -= delta
        if wrong_flash <= 0.0 and mat:
            mat.albedo_color = base_colors[clampi(freq_id, 0, 2)]
            mat.emission = base_colors[clampi(freq_id, 0, 2)]
            mat.emission_energy_multiplier = 1.6