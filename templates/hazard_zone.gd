extends Area3D

@export var hazard_freq: int = 0 # 0=Foso Rojo (quema), 2=Piso Cian (ralentiza+daño)
@export var damage: float = 8.0
@export var tick_interval: float = 0.5
@export var size: Vector3 = Vector3(3.0, 0.4, 3.0)

var tick_timer: float = 0.0
var mat: StandardMaterial3D

func _ready() -> void:
    add_to_group("hazards")
    var cs := CollisionShape3D.new()
    var bs := BoxShape3D.new()
    bs.size = size
    cs.shape = bs
    add_child(cs)

    var mi := MeshInstance3D.new()
    var bm := BoxMesh.new()
    bm.size = Vector3(size.x, 0.12, size.z)
    mi.mesh = bm
    var col := Color(1.0, 0.2, 0.1, 1.0) if hazard_freq == 0 else Color(0.1, 0.9, 1.0, 1.0)
    mat = StandardMaterial3D.new()
    mat.albedo_color = col
    mat.emission_enabled = true
    mat.emission = col
    mat.emission_energy_multiplier = 1.8
    mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    mat.albedo_color.a = 0.65
    mi.material_override = mat
    mi.position.y = 0.08
    add_child(mi)

func _physics_process(delta: float) -> void:
    tick_timer -= delta
    if tick_timer > 0.0:
        return
    tick_timer = tick_interval

    for body in get_overlapping_bodies():
        if body is CharacterBody3D and body.has_method("take_damage"):
            body.take_damage(damage)
        elif body is RigidBody3D:
            if body.has_method("apply_freq_hit"):
                body.apply_freq_hit(hazard_freq, Vector3.UP, 4.0)
            elif body is RigidBody3D:
                body.apply_central_impulse(Vector3.UP * 4.0)