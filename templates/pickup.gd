extends RigidBody3D

@export var pickup_type: String = "core"
@export var resonance_freq: int = -1

var is_held: bool = false
var holder: Node3D = null
var was_thrown: bool = false
var mat: StandardMaterial3D
var mesh_inst: MeshInstance3D

const FREQ_COLORS := [
    Color(1.0, 0.15, 0.25, 1.0),
    Color(0.75, 0.2, 1.0, 1.0),
    Color(0.1, 0.9, 1.0, 1.0)
]

func _ready() -> void:
    add_to_group("pickups")
    mesh_inst = MeshInstance3D.new()
    if pickup_type == "crate":
        var bm := BoxMesh.new()
        bm.size = Vector3(0.8, 0.8, 0.8)
        mesh_inst.mesh = bm
        var cs := CollisionShape3D.new()
        var bs := BoxShape3D.new()
        bs.size = Vector3(0.8, 0.8, 0.8)
        cs.shape = bs
        add_child(cs)
    else:
        var sm := SphereMesh.new()
        sm.radius = 0.3
        sm.height = 0.6
        mesh_inst.mesh = sm
        var cs2 := CollisionShape3D.new()
        var ss := SphereShape3D.new()
        ss.radius = 0.3
        cs2.shape = ss
        add_child(cs2)
    add_child(mesh_inst)

    var col := Color(0.5, 0.5, 0.5, 1.0)
    if resonance_freq >= 0 and resonance_freq < FREQ_COLORS.size():
        col = FREQ_COLORS[clampi(resonance_freq, 0, 2)]
    mat = StandardMaterial3D.new()
    mat.albedo_color = col
    mat.metallic = 0.3
    mat.roughness = 0.4
    if resonance_freq >= 0:
        mat.emission_enabled = true
        mat.emission = col
        mat.emission_energy_multiplier = 1.5
    mesh_inst.material_override = mat

func set_frequency(freq: int) -> void:
    resonance_freq = freq
    if mat:
        var col: Color = FREQ_COLORS[clampi(freq, 0, 2)]
        mat.albedo_color = col
        mat.emission_enabled = true
        mat.emission = col
        mat.emission_energy_multiplier = 2.0

func break_crate(freq: int) -> void:
    if pickup_type != "crate":
        return
    var parent := get_parent()
    if parent:
        var core_script := load("res://pickup.gd")
        if core_script:
            var core := RigidBody3D.new()
            core.set_script(core_script)
            core.set("pickup_type", "core")
            core.set("resonance_freq", freq)
            core.mass = 1.0
            parent.add_child(core)
            core.global_position = global_position + Vector3(0.0, 0.6, 0.0)
            core.linear_velocity = Vector3(randf_range(-2.5, 2.5), 5.5, randf_range(-2.5, 2.5))
    var sfx := get_node_or_null("/root/Sfx")
    if sfx:
        sfx.play("hit", 1.2)
    queue_free()

func _physics_process(_delta: float) -> void:
    if is_held and holder != null and is_instance_valid(holder):
        global_position = holder.global_position - holder.global_transform.basis.z * 1.2 + Vector3.UP * 1.0
        return

    if was_thrown:
        var speed: float = linear_velocity.length()
        if speed > 4.0:
            for freak in get_tree().get_nodes_in_group("freaks"):
                var fn: Node3D = freak as Node3D
                if fn == null:
                    continue
                if fn.global_position.distance_to(global_position) < 1.45:
                    var dir: Vector3 = (fn.global_position - global_position).normalized()
                    if freak.has_method("take_melee_hit"):
                        var f_id: int = resonance_freq if resonance_freq >= 0 else 0
                        freak.take_melee_hit(28.0, dir, 16.0, 0.9, f_id, "kick")
                    var sfx := get_node_or_null("/root/Sfx")
                    if sfx:
                        sfx.play("hit", 1.1)
                    queue_free()
                    return
        if speed < 1.5 and global_position.y < 1.0:
            was_thrown = false