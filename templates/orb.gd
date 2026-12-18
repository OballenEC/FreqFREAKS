extends Node3D

@export var velocity: Vector3 = Vector3.ZERO
@export var life: float = 3.8
@export var damage: float = 10.0
@export var freq_id: int = 2
@export var friendly: bool = false

const COLORS := [
    Color(1.0, 0.15, 0.25, 1.0),
    Color(0.75, 0.2, 1.0, 1.0),
    Color(0.1, 0.9, 1.0, 1.0)
]

func _ready() -> void:
    var mesh_inst := MeshInstance3D.new()
    var sm := SphereMesh.new()
    sm.radius = 0.28
    sm.height = 0.56
    mesh_inst.mesh = sm

    var mat := StandardMaterial3D.new()
    var c: Color = COLORS[clampi(freq_id, 0, 2)]
    mat.albedo_color = c
    mat.emission_enabled = true
    mat.emission = c
    mat.emission_energy_multiplier = 2.6 if not friendly else 3.2
    mesh_inst.material_override = mat
    add_child(mesh_inst)

    var light := OmniLight3D.new()
    light.light_color = c
    light.omni_range = 4.5
    light.light_energy = 2.0
    add_child(light)

func _physics_process(delta: float) -> void:
    life -= delta
    if life <= 0.0 or global_position.y < -12.0:
        queue_free()
        return

    global_position += velocity * delta

    if friendly:
        for freak in get_tree().get_nodes_in_group("freaks"):
            var fn: Node3D = freak as Node3D
            if fn != null and fn.global_position.distance_to(global_position) < 1.35:
                if freak.has_method("take_melee_hit"):
                    var dir: Vector3 = (fn.global_position - global_position).normalized()
                    freak.take_melee_hit(damage, dir, 9.0, 0.7, freq_id, "kick")
                if freak.has_method("apply_freq_hit"):
                    freak.apply_freq_hit(freq_id, Vector3.UP, 5.0)
                queue_free()
                return
    else:
        var player := get_tree().get_first_node_in_group("player")
        if player and player.global_position.distance_to(global_position) < 1.25:
            if player.has_method("take_damage"):
                player.take_damage(damage)
            queue_free()