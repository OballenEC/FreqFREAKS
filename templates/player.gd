extends CharacterBody3D

@export var fighter_id: String = "marea"
@export var speed: float = 6.0
@export var jump_velocity: float = 5.5
@export var pulse_impulse: float = 14.0
@export var max_hp: float = 100.0
@export var phase_title: String = "FASE 1 - CAMARA CERO"
@export var next_scene: String = "res://pozo_de_fase.tscn"
@export var requires_clear: bool = false

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var current_freq: int = 0
var hp: float = 100.0
var energy: float = 0.0
var thermal_load: float = 0.0
var overheated: bool = false
var thermal_lock_timer: float = 0.0
var arena_integrity: float = 100.0
var structural_triggered: bool = false
var show_dossier: bool = false
var dossier_idx: int = 0
var dossier_id: String = "marea"
var invuln_timer: float = 0.0
var dead: bool = false
var victory: bool = false
var telemetry_export_path: String = ""
var defeat_restart_timer: float = 0.0

var stats_speed_mult: float = 1.0
var stats_range_mult: float = 1.0
var stats_defense_mult: float = 1.0
var stats_potency_mult: float = 1.0

var is_blocking: bool = false
var block_time: float = 0.0
var parry_cd: float = 0.0
var stored_inertia: float = 0.0
var dead_timing_window: float = 0.0
var special_flash: String = ""
var special_flash_timer: float = 0.0

var remix_charge: float = 0.0
var remix_signature: int = 0
var remix_cd: float = 0.0

var punch_cd: float = 0.0
var kick_cd: float = 0.0
var pulse_cd: float = 0.0
var dash_cd: float = 0.0
var dash_timer: float = 0.0
var dash_dir: Vector3 = Vector3.ZERO
var dash_hit_ids: Array = []
var aerial_timer: float = 0.0
var aerial_cd: float = 0.0
var fx_timer: float = 0.0
var interact_cd: float = 0.0

var combo_count: int = 0
var max_combo: int = 0
var combo_timer: float = 0.0
var hud_timer: float = 0.0

var held_object: RigidBody3D = null
var hold_timer: float = 0.0
const HOLD_MAX_TIME: float = 4.0

var berserk_timer: float = 0.0
var shake_amount: float = 0.0
var cam: Camera3D
var sfx: Node
var tel: Node
var cdb: Node

var aura_root: Node3D
var aura_ring_a: MeshInstance3D
var aura_ring_b: MeshInstance3D
var aura_mat_a: StandardMaterial3D
var aura_mat_b: StandardMaterial3D
var mood_root: Node3D
var mood_rings: Array = []
var mood_lights: Array = []
var block_fx: MeshInstance3D
var block_fx_mat: StandardMaterial3D
var avatar_root: Node3D
var avatar_accent_mats: Array[StandardMaterial3D] = []

# --- v0.7.3: Camara Arena Brawler (Def Jam / Tom & Jerry Xbox style) ---
var _brawler_cam: Camera3D = null
var _cam_fov_base: float = 54.0
var _cam_punch_boost: float = 0.0
var _cam_zoom_boost: float = 0.0
var _cam_current_dist: float = 6.4
var _arena_dressing_ref: Node = null
var _glb_avatar_node: Node3D = null
var _glb_anim_player: AnimationPlayer = null


var colors: Array[Color] = [
    Color(1.0, 0.15, 0.25, 1.0),
    Color(0.75, 0.2, 1.0, 1.0),
    Color(0.1, 0.9, 1.0, 1.0)
]
var freq_names: Array[String] = [
    "ROJA (1) - IMPETU",
    "VIOLETA (2) - GRAVEDAD",
    "CIAN (3) - CINETICA"
]
var mat: StandardMaterial3D
var atk_fx: MeshInstance3D
var atk_mat: StandardMaterial3D
var hud_label: Label
var hp_bar: ProgressBar
var energy_bar: ProgressBar
var victory_label: Label
var synced: bool = false
var transitioning: bool = false
var intro_active: bool = false

func _ready() -> void:
    add_to_group("player")
    tel = get_node_or_null("/root/Telemetry")
    cdb = get_node_or_null("/root/CharacterDB")
    if cdb != null:
        var act: String = str(cdb.get("active_id"))
        if act != "":
            fighter_id = act
        var st: Dictionary = cdb.call("get_fighter", fighter_id).get("stats", {})
        stats_speed_mult = clampf(float(st.get("velocidad", 6.0)) / 6.0, 0.7, 1.4)
        stats_range_mult = clampf(float(st.get("alcance", 2.8)) / 2.8, 0.8, 1.4)
        stats_defense_mult = clampf(float(st.get("defensa", 1.0)), 0.7, 1.5)
        stats_potency_mult = clampf(float(st.get("potencia", 1.0)), 0.8, 1.5)
        dossier_id = fighter_id
        dossier_idx = int(cdb.call("index_of", fighter_id))
        if dossier_idx < 0:
            dossier_idx = 0

    var rpg_node := get_node_or_null("/root/RPG")
    if rpg_node:
        max_hp *= float(rpg_node.call("hp_mult"))
    if fighter_id == "marea":
        max_hp *= 1.08
    hp = max_hp

    var rs := get_node_or_null("/root/RunState")
    if rs != null and bool(rs.get("pending_carry")):
        var data: Dictionary = rs.call("consume_carry")
        var ratio: float = clampf(float(data.get("hp_ratio", 1.0)), 0.35, 1.0)
        hp = maxf(1.0, max_hp * ratio)
        energy = clampf(float(data.get("energy", 0.0)), 0.0, 100.0)
        stored_inertia = clampf(float(data.get("stored_inertia", 0.0)), 0.0, 100.0)
        max_combo = int(data.get("max_combo", 0))

    sfx = get_node_or_null("/root/Sfx")
    cam = get_node_or_null("../Camera3D") as Camera3D
    if cam == null:
        cam = get_viewport().get_camera_3d()

    mat = StandardMaterial3D.new()
    $MeshInstance3D.material_override = mat

    atk_fx = get_node_or_null("AtaqueFX")
    if atk_fx:
        atk_mat = StandardMaterial3D.new()
        atk_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
        atk_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
        atk_fx.material_override = atk_mat
        atk_fx.visible = false

    hud_label = get_node_or_null("../UI/Label")
    hp_bar = get_node_or_null("../UI/HPBar")
    energy_bar = get_node_or_null("../UI/EnergyBar")
    victory_label = get_node_or_null("../UI/VictoryLabel")
    if tel != null:
        tel.call("reset_combat", phase_title, fighter_id)
    _apply_freq_color()
    _update_hud()
    call_deferred("_deferred_setup_visuals")

func _deferred_setup_visuals() -> void:
    await get_tree().process_frame
    if not is_inside_tree():
        return
    _try_load_character_model()
    _setup_biomech_aura()
    _setup_arena_mood()
    _setup_block_fx()
    _start_battle_intro()

func _try_load_character_model() -> void:
    var candidates: Array[String] = ["res://models/%s.glb" % fighter_id, "res://models/marea.glb", "res://models/metron.glb"]
    for path in candidates:
        if ResourceLoader.exists(path):
            var packed := load(path) as PackedScene
            if packed != null:
                var vis: Node3D = packed.instantiate() as Node3D
                if vis != null:
                    vis.name = "CharacterModel"
                    vis.position = Vector3(0.0, -0.9, 0.0)
                    add_child(vis)
                    var cap: MeshInstance3D = get_node_or_null("MeshInstance3D") as MeshInstance3D
                    if cap != null:
                        cap.visible = false
                    var ap := vis.find_child("AnimationPlayer", true, false) as AnimationPlayer
                    if ap != null:
                        var anims: Array = ap.get_animation_list()
                        if anims.size() > 0:
                            ap.play(str(anims[0]))
                    return
    _build_procedural_avatar()

func _build_procedural_avatar() -> void:
    if avatar_root != null and is_instance_valid(avatar_root):
        return
    var cap: MeshInstance3D = get_node_or_null("MeshInstance3D") as MeshInstance3D
    if cap != null:
        cap.visible = false
    avatar_root = Node3D.new()
    avatar_root.name = "ProceduralAvatar"
    avatar_root.position = Vector3(0.0, 0.95, 0.0)
    add_child(avatar_root)

    var body_mat := StandardMaterial3D.new()
    body_mat.albedo_color = Color(0.14, 0.15, 0.19, 1.0)
    body_mat.metallic = 0.65
    body_mat.roughness = 0.35

    var torso := MeshInstance3D.new()
    var tm := CylinderMesh.new()
    tm.top_radius = 0.34
    tm.bottom_radius = 0.28
    tm.height = 0.95
    torso.mesh = tm
    torso.material_override = body_mat
    torso.position = Vector3(0.0, 0.0, 0.0)
    avatar_root.add_child(torso)

    var hips := MeshInstance3D.new()
    var hm := BoxMesh.new()
    hm.size = Vector3(0.52, 0.28, 0.38)
    hips.mesh = hm
    hips.material_override = body_mat
    hips.position = Vector3(0.0, -0.55, 0.0)
    avatar_root.add_child(hips)

    var head := MeshInstance3D.new()
    var sm := SphereMesh.new()
    sm.radius = 0.23
    sm.height = 0.46
    head.mesh = sm
    head.material_override = body_mat
    head.position = Vector3(0.0, 0.72, 0.0)
    avatar_root.add_child(head)

    var accent := StandardMaterial3D.new()
    accent.albedo_color = colors[0]
    accent.emission_enabled = true
    accent.emission = colors[0]
    accent.emission_energy_multiplier = 2.0
    avatar_accent_mats.append(accent)

    var visor := MeshInstance3D.new()
    var vm := BoxMesh.new()
    vm.size = Vector3(0.30, 0.075, 0.08)
    visor.mesh = vm
    visor.material_override = accent
    visor.position = Vector3(0.0, 0.74, 0.19)
    avatar_root.add_child(visor)

    var core := MeshInstance3D.new()
    var cm := SphereMesh.new()
    cm.radius = 0.10
    cm.height = 0.20
    core.mesh = cm
    core.material_override = accent
    core.position = Vector3(0.0, 0.12, 0.30)
    avatar_root.add_child(core)

    # Hombrera asimetrica (estilo MAREA)
    var pauldron := MeshInstance3D.new()
    var pm := BoxMesh.new()
    pm.size = Vector3(0.34, 0.22, 0.40)
    pauldron.mesh = pm
    pauldron.material_override = body_mat
    var pside: float = -0.40 if fighter_id == "marea" else 0.40
    pauldron.position = Vector3(pside, 0.42, 0.0)
    pauldron.rotation_degrees = Vector3(0.0, 0.0, 18.0 if pside < 0.0 else -18.0)
    avatar_root.add_child(pauldron)

    # Espinas / cables traseros
    for i in range(3):
        var fin := MeshInstance3D.new()
        var fm := PrismMesh.new()
        fm.size = Vector3(0.10, 0.42, 0.12)
        fin.mesh = fm
        var fmat := StandardMaterial3D.new()
        fmat.albedo_color = Color(0.22, 0.14, 0.26, 1.0)
        fmat.emission_enabled = true
        fmat.emission = Color(0.85, 0.25, 0.95, 1.0)
        fmat.emission_energy_multiplier = 1.2
        fin.material_override = fmat
        fin.position = Vector3((float(i) - 1.0) * 0.16, 0.30, -0.24)
        fin.rotation_degrees = Vector3(-24.0, 0.0, 0.0)
        avatar_root.add_child(fin)
        avatar_accent_mats.append(fmat)

func _spawn_player_popup(txt: String, col: Color, fsize: int = 40) -> void:
    var pop := load("res://popup.gd")
    if pop != null and get_parent() != null:
        pop.call("spawn", get_parent(), global_position + Vector3(0.0, 2.0, 0.0), txt, col, fsize)
func _setup_biomech_aura() -> void:
    if aura_root != null and is_instance_valid(aura_root):
        return
    aura_root = Node3D.new()
    aura_root.name = "BiomechAura"
    aura_root.position = Vector3(0.0, 0.95, 0.0)
    add_child(aura_root)

    aura_ring_a = MeshInstance3D.new()
    var tm_a := TorusMesh.new()
    tm_a.inner_radius = 0.62
    tm_a.outer_radius = 0.74
    aura_ring_a.mesh = tm_a
    aura_mat_a = StandardMaterial3D.new()
    aura_mat_a.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    aura_mat_a.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    aura_mat_a.albedo_color = Color(colors[0].r, colors[0].g, colors[0].b, 0.55)
    aura_ring_a.material_override = aura_mat_a
    aura_ring_a.rotation_degrees = Vector3(18.0, 0.0, 12.0)
    aura_root.add_child(aura_ring_a)

    aura_ring_b = MeshInstance3D.new()
    var tm_b := TorusMesh.new()
    tm_b.inner_radius = 0.78
    tm_b.outer_radius = 0.83
    aura_ring_b.mesh = tm_b
    aura_mat_b = StandardMaterial3D.new()
    aura_mat_b.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    aura_mat_b.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    aura_mat_b.albedo_color = Color(0.9, 0.35, 1.0, 0.35)
    aura_ring_b.material_override = aura_mat_b
    aura_ring_b.rotation_degrees = Vector3(-28.0, 0.0, 35.0)
    aura_root.add_child(aura_ring_b)

    for i in range(4):
        var shard := MeshInstance3D.new()
        var pm := PrismMesh.new()
        pm.size = Vector3(0.12, 0.26, 0.08)
        shard.mesh = pm
        var sm := StandardMaterial3D.new()
        sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
        sm.albedo_color = Color(0.25, 0.12, 0.30, 0.85)
        sm.emission_enabled = true
        sm.emission = Color(0.85, 0.2, 0.95, 1.0)
        sm.emission_energy_multiplier = 1.6
        shard.material_override = sm
        var ang: float = float(i) * TAU / 4.0
        shard.position = Vector3(cos(ang) * 0.72, sin(ang * 2.0) * 0.12, sin(ang) * 0.72)
        shard.rotation_degrees = Vector3(randf_range(0, 60), randf_range(0, 360), randf_range(0, 60))
        aura_root.add_child(shard)

func _setup_arena_mood() -> void:
    if mood_root != null and is_instance_valid(mood_root):
        return
    var parent := get_parent()
    if parent == null:
        return
    mood_root = Node3D.new()
    mood_root.name = "ArenaMood"
    parent.add_child(mood_root)

    var ring_specs: Array = [
        {"y": 5.6, "inner": 9.2, "outer": 9.26, "col": Color(1.0, 0.15, 0.75, 0.32), "rot": Vector3(16, 0, 8)},
        {"y": 6.8, "inner": 10.8, "outer": 10.85, "col": Color(0.1, 0.9, 1.0, 0.28), "rot": Vector3(-18, 0, -12)},
        {"y": 7.8, "inner": 12.0, "outer": 12.05, "col": Color(1.0, 0.72, 0.25, 0.22), "rot": Vector3(24, 0, 0)}
    ]
    for spec in ring_specs:
        var ring := MeshInstance3D.new()
        var tm := TorusMesh.new()
        tm.inner_radius = float(spec["inner"])
        tm.outer_radius = float(spec["outer"])
        ring.mesh = tm
        var rm := StandardMaterial3D.new()
        rm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
        rm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
        rm.albedo_color = spec["col"]
        ring.material_override = rm
        ring.position = Vector3(0.0, float(spec["y"]), 0.0)
        ring.rotation_degrees = spec["rot"]
        mood_root.add_child(ring)
        mood_rings.append(ring)

    var light_cols: Array[Color] = [Color(1.0, 0.15, 0.75, 1.0), Color(0.1, 0.9, 1.0, 1.0), Color(1.0, 0.72, 0.25, 1.0), Color(0.75, 0.2, 1.0, 1.0)]
    for i in range(4):
        var lt := OmniLight3D.new()
        var ang: float = float(i) * TAU / 4.0 + 0.4
        lt.position = Vector3(cos(ang) * 7.2, 2.6, sin(ang) * 7.2)
        lt.light_color = light_cols[i]
        lt.omni_range = 11.0
        lt.light_energy = 1.4
        mood_root.add_child(lt)
        mood_lights.append(lt)

func _setup_block_fx() -> void:
    if block_fx != null and is_instance_valid(block_fx):
        return
    block_fx = MeshInstance3D.new()
    block_fx.name = "BlockFX"
    var sm := SphereMesh.new()
    sm.radius = 0.85
    sm.height = 1.6
    block_fx.mesh = sm
    block_fx_mat = StandardMaterial3D.new()
    block_fx_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    block_fx_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    block_fx_mat.albedo_color = Color(0.2, 0.85, 1.0, 0.22)
    block_fx.material_override = block_fx_mat
    block_fx.position = Vector3(0.0, 0.95, 0.0)
    block_fx.visible = false
    add_child(block_fx)

func _exit_tree() -> void:
    if aura_root != null and is_instance_valid(aura_root):
        aura_root.queue_free()
    if mood_root != null and is_instance_valid(mood_root):
        mood_root.queue_free()
    if block_fx != null and is_instance_valid(block_fx):
        block_fx.queue_free()

func _start_battle_intro() -> void:
    if intro_active:
        return
    intro_active = true
    if cam == null:
        cam = get_node_or_null("../Camera3D") as Camera3D
    if cam == null:
        cam = get_viewport().get_camera_3d()
    var intro_script := load("res://battle_intro.gd")
    if intro_script == null:
        intro_active = false
        return
    var intro_node := Node3D.new()
    intro_node.set_script(intro_script)
    var parent := get_parent()
    if parent != null:
        parent.add_child(intro_node)
        intro_node.call("start_intro", self, cam, phase_title)
    else:
        intro_active = false
        return
    await get_tree().create_timer(4.9).timeout
    if intro_active:
        intro_active = false
        if cam != null and is_instance_valid(cam):
            cam.current = true
        for f in get_tree().get_nodes_in_group("freaks"):
            var fn: Node3D = f as Node3D
            if fn != null:
                fn.set("intro_frozen", false)

func _apply_freq_color() -> void:
    if _arena_dressing_ref != null and is_instance_valid(_arena_dressing_ref) and _arena_dressing_ref.has_method("set_freq_band"):
        _arena_dressing_ref.call("set_freq_band", current_freq)
    mat.albedo_color = colors[current_freq]
    mat.emission_enabled = true
    mat.emission = colors[current_freq]
    mat.emission_energy_multiplier = 1.2
    if atk_mat:
        atk_mat.albedo_color = Color(colors[current_freq].r, colors[current_freq].g, colors[current_freq].b, 0.55)
    if aura_mat_a:
        aura_mat_a.albedo_color = Color(colors[current_freq].r, colors[current_freq].g, colors[current_freq].b, 0.55)

func _shake_camera(amount: float) -> void:
    _cam_punch_boost = minf(11.0, _cam_punch_boost + 4.2)
    _cam_zoom_boost = minf(3.2, _cam_zoom_boost + 1.4)
    shake_amount = maxf(shake_amount, amount)

func _add_thermal(amount: float) -> void:
    thermal_load = clampf(thermal_load + amount, 0.0, 100.0)
    if thermal_load >= 100.0 and not overheated:
        overheated = true
        thermal_lock_timer = 2.5
        special_flash = "SOBRECALENTAMIENTO // DISIPACION"
        special_flash_timer = 1.2
        if sfx:
            sfx.play("hit", 0.7)
    elif thermal_load >= 85.0:
        overheated = true
    if tel != null:
        tel.call("update_thermal", thermal_load)

func _apply_arena_damage(amount: float) -> void:
    if arena_integrity <= 0.0:
        return
    arena_integrity = maxf(0.0, arena_integrity - amount)
    if tel != null:
        tel.call("update_arena", arena_integrity)
    if arena_integrity <= 0.0 and not structural_triggered:
        structural_triggered = true
        if next_scene != "" and not requires_clear and not transitioning:
            synced = true
            if sfx:
                sfx.play("overdrive", 1.2)
            _start_transition()

func _do_parry_counter() -> void:
    _spawn_pulse_ring(1.15)
    _shake_camera(0.35)
    if sfx:
        sfx.play("resonate", 1.15)
    var forward: Vector3 = -global_transform.basis.z.normalized()
    for f in get_tree().get_nodes_in_group("freaks"):
        var frb: RigidBody3D = f as RigidBody3D
        if frb != null and frb.global_position.distance_to(global_position) < 4.6:
            var dir: Vector3 = frb.global_position - global_position
            dir.y = 0.0
            if dir.length() < 0.05:
                dir = forward
            if frb.has_method("take_melee_hit"):
                frb.take_melee_hit(10.0, dir.normalized(), 15.0, 1.6, current_freq, "kick")
            if tel != null:
                tel.call("add_damage_dealt", 10.0)

func _die_player() -> void:
    if dead:
        return
    dead = true
    combo_count = 0
    defeat_restart_timer = 4.0
    _export_combat_telemetry("defeat")
    special_flash = "SENAL PERDIDA // REINICIO EN 4s (R)"
    special_flash_timer = 2.0
    _update_hud()

func take_damage(amount: float) -> void:
    if dead or victory or intro_active or invuln_timer > 0.0:
        return

    if is_blocking and parry_cd <= 0.0:
        if block_time <= 0.35:
            parry_cd = 0.45
            block_time = 0.36
            invuln_timer = 0.30
            energy = minf(100.0, energy + 30.0)
            stored_inertia = minf(100.0, stored_inertia + 40.0)
            dead_timing_window = 2.8
            special_flash = "PARADA PERFECTA // CONTRAATAQUE"
            special_flash_timer = 1.1
            _do_parry_counter()
            _update_hud()
            return
        else:
            var factor: float = 0.25 if fighter_id == "marea" else 0.40
            factor /= stats_defense_mult
            var blocked_dmg: float = amount * clampf(factor, 0.1, 0.6)
            hp = maxf(0.0, hp - blocked_dmg)
            stored_inertia = minf(100.0, stored_inertia + blocked_dmg * 0.8)
            invuln_timer = 0.22
            _add_thermal(4.0)
            _spawn_pulse_ring(0.55)
            if sfx:
                sfx.play("hit", 1.25)
            if tel != null:
                tel.call("add_damage_taken", blocked_dmg)
            if hp <= 0.0:
                _die_player()
            _update_hud()
            return

    var reduced: float = amount / maxf(0.7, stats_defense_mult)
    hp = maxf(0.0, hp - reduced)
    invuln_timer = 0.55
    mat.albedo_color = Color(1.0, 0.1, 0.1, 1.0)
    mat.emission = Color(1.0, 0.1, 0.1, 1.0)
    mat.emission_energy_multiplier = 2.8
    combo_count = 0
    _shake_camera(0.35)
    if sfx:
        sfx.play("hit", 0.75)
    if tel != null:
        tel.call("add_damage_taken", reduced)
    if hp <= 0.0:
        _die_player()
    _update_hud()

func add_combo() -> void:
    combo_count += 1
    if combo_count > max_combo:
        max_combo = combo_count
    combo_timer = 2.2
    energy = minf(100.0, energy + 12.0)
    if tel != null:
        tel.call("update_combo", combo_count)

func on_freak_defeated(fclass: int, fweak: int) -> void:
    remix_signature = clampi(fclass, 0, 2)
    var gain: float = 60.0 if current_freq == fweak else 35.0
    remix_charge = minf(100.0, remix_charge + gain)
    if current_freq == fweak:
        special_flash = "FIRMA RESONANTE ABSORBIDA // REMIX +60%"
        special_flash_timer = 1.1
    _check_phase_end()
    _update_hud()

func _export_combat_telemetry(result: String) -> void:
    if tel == null or telemetry_export_path != "":
        return
    var lv: int = 1
    var rpg_node := get_node_or_null("/root/RPG")
    if rpg_node:
        lv = int(rpg_node.get("level"))
    telemetry_export_path = str(tel.call("export_json", result, lv))

func _count_activated_resonators() -> int:
    var count: int = 0
    for r in get_tree().get_nodes_in_group("resonators"):
        if r.get("is_activated"):
            count += 1
    return count

func _update_hud() -> void:
    if not hud_label:
        return
    var total: int = get_tree().get_nodes_in_group("resonators").size()
    var act: int = _count_activated_resonators()
    var freaks_left: int = get_tree().get_nodes_in_group("freaks").size()
    var pulse_str: String = "LISTO" if pulse_cd <= 0.0 else "%.1fs" % pulse_cd
    var dash_str: String = "LISTO" if dash_cd <= 0.0 else "%.1fs" % dash_cd
    var hold_str: String = ""
    if held_object:
        hold_str = " | SOSTENIENDO (%.1fs)" % hold_timer
    var rpg_node := get_node_or_null("/root/RPG")
    var lv: int = 1
    if rpg_node:
        lv = int(rpg_node.get("level"))

    if hp_bar:
        hp_bar.max_value = max_hp
        hp_bar.value = hp
    if energy_bar:
        energy_bar.max_value = 100.0
        energy_bar.value = energy

    var sob_str: String = "LISTA [Q]" if energy >= 100.0 else "%d%%" % int(energy)
    var berserk_str: String = " | BERSERK:%.1fs" % berserk_timer if berserk_timer > 0.0 else ""
    var style_str: String = ""
    if fighter_id == "marea":
        style_str = " | INERCIA:%d/100" % int(stored_inertia)
    else:
        style_str = " | DEAD TIMING:%.1fs" % dead_timing_window if dead_timing_window > 0.0 else " | DEAD TIMING:--"
    var remix_str: String = " | REMIX:%d%%[X]" % int(remix_charge)
    if remix_charge >= 50.0:
        remix_str += "*"
    var flash_str: String = ""
    if special_flash_timer > 0.0 and special_flash != "":
        flash_str = "  << %s >>" % special_flash

    var objective_txt: String = "OBJETIVO: "
    if next_scene == "":
        objective_txt += "DERROTA AL JEFE BREAKPOINT"
    elif requires_clear:
        objective_txt += "SINCRONIZA 3 PILARES (E / 1-2-3) Y ELIMINA A LOS FREAKS"
    else:
        objective_txt += "SINCRONIZA 3 PILARES (E / 1-2-3) O COLAPSA LA ESTRUCTURA"

    var status: String = "[%s]\n" % phase_title
    status += objective_txt + "\n"
    status += "WASD | Espacio | Shift Dash | C Bloquear/Parada | J Punetazo | K Patada | E Pulso/Resonar | Q Sobrecarga | X Remix | F Objeto/Agarrar | Tab Dossier | R Reiniciar\n"
    status += "RANGO:LV%d | INTEGRIDAD:%d/%d | RESONANCIA:%d/100 [SOBRECARGA:%s] | BANDA:%s | Combo:x%d | Pulso:%s | Dash:%s%s%s%s%s | Res:%d/%d | Freaks:%d" % [
        lv, int(hp), int(max_hp), int(energy), sob_str, freq_names[current_freq], combo_count, pulse_str, dash_str, hold_str, berserk_str, style_str, remix_str, act, total, freaks_left
    ]
    if flash_str != "":
        status += flash_str
    if victory:
        status += "\nBREAKPOINT ALCANZADO - THE AFTERBEAT CIRCUIT!"
    elif dead:
        status += "\nSENAL PERDIDA - Pulsa R para reiniciar"
    elif synced:
        if next_scene != "":
            if requires_clear and freaks_left > 0:
                status += "\nRESONADORES SINCRONIZADOS! ELIMINA A LOS FREAKS PARA DESCENDER..."
            else:
                status += "\nCAMARA SINCRONIZADA! DESCENDIENDO..."
        else:
            status += "\nFASE SINCRONIZADA! ELIMINA AL JEFE/ENEMIGOS RESTANTES"
    hud_label.text = status

    if victory_label:
        if victory:
            victory_label.visible = true
            victory_label.text = "THE AFTERBEAT CIRCUIT - COMPLETADO\nRANGO FINAL: LV %d  |  BAJAS: %d  |  COMBO MAX: x%d\nTELEMETRIA: user://combat_telemetry_v1.json\n[ENTER] Volver al Menu   |   [R] Repetir Fase" % [lv, int(rpg_node.get("kills")) if rpg_node else 0, max_combo]
        elif dead:
            victory_label.visible = true
            victory_label.text = "SENAL PERDIDA\nTELEMETRIA: user://combat_telemetry_v1.json\n[R] Reintentar ahora  |  Auto-reinicio en %.1fs" % maxf(0.0, defeat_restart_timer)
        else:
            victory_label.visible = false

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventKey and event.pressed and not event.echo:
        if event.keycode == KEY_TAB:
            show_dossier = not show_dossier
            return
        if show_dossier and (event.keycode == KEY_LEFT or event.keycode == KEY_RIGHT):
            if cdb != null:
                var order: Array = cdb.get("order")
                if order.size() > 0:
                    var dir: int = -1 if event.keycode == KEY_LEFT else 1
                    dossier_idx = wrapi(dossier_idx + dir, 0, order.size())
                    dossier_id = str(order[dossier_idx])
            return
        if event.keycode == KEY_R:
            get_tree().reload_current_scene()
            return
        if victory and (event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER):
            var rs := get_node_or_null("/root/RunState")
            if rs:
                rs.call("clear")
            get_tree().change_scene_to_file("res://main_menu.tscn")
            return
        if dead or victory or intro_active:
            return
        if event.keycode == KEY_1:
            current_freq = 0
            _apply_freq_color()
            _update_hud()
        elif event.keycode == KEY_2:
            current_freq = 1
            _apply_freq_color()
            _update_hud()
        elif event.keycode == KEY_3:
            current_freq = 2
            _apply_freq_color()
            _update_hud()
        elif event.keycode == KEY_J:
            _try_melee("punch")
        elif event.keycode == KEY_K:
            if not is_on_floor() and aerial_cd <= 0.0:
                _try_aerial_kick()
            else:
                _try_melee("kick")
        elif event.keycode == KEY_E:
            _handle_resonance_and_pulse()
        elif event.keycode == KEY_Q:
            _try_overdrive()
        elif event.keycode == KEY_X:
            _try_resonance_remix()
        elif event.keycode == KEY_SHIFT:
            _try_dash()
        elif event.keycode == KEY_F:
            _try_pickup_or_throw()

func _try_resonance_remix() -> void:
    if remix_charge < 50.0 or remix_cd > 0.0 or is_blocking or thermal_lock_timer > 0.0:
        return
    remix_charge -= 50.0
    remix_cd = 2.0
    _add_thermal(18.0)
    _spawn_pulse_ring(1.7)
    _shake_camera(0.6)
    _apply_arena_damage(8.0)
    var forward: Vector3 = -global_transform.basis.z.normalized()
    var sig_txt: String = "REMIX"
    if remix_signature == 0:
        sig_txt = "REMIX: ECO CINETICO"
        for freak in get_tree().get_nodes_in_group("freaks"):
            if freak is RigidBody3D:
                var diff: Vector3 = freak.global_position - global_position
                var flat := Vector3(diff.x, 0.0, diff.z)
                var dist: float = flat.length()
                if dist < 5.5:
                    var dir: Vector3 = flat.normalized() if dist > 0.05 else forward
                    if freak.has_method("take_melee_hit"):
                        freak.take_melee_hit(34.0, dir, 18.0, 0.9, current_freq, "kick")
                    if tel != null:
                        tel.call("add_damage_dealt", 34.0)
        dash_cd = 0.0
    elif remix_signature == 1:
        sig_txt = "REMIX: ANCLA DE MASA"
        for freak in get_tree().get_nodes_in_group("freaks"):
            if freak is RigidBody3D:
                var diff2: Vector3 = freak.global_position - global_position
                var dist2: float = diff2.length()
                if dist2 < 6.5 and dist2 > 0.1:
                    var dir2: Vector3 = diff2.normalized()
                    if freak.has_method("take_melee_hit"):
                        freak.take_melee_hit(42.0, dir2, 28.0, 1.5, current_freq, "kick")
                    freak.apply_central_impulse(Vector3.UP * 6.0)
                    if tel != null:
                        tel.call("add_damage_dealt", 42.0)
    else:
        sig_txt = "REMIX: ORBES ARMONICOS"
        var orb_script := load("res://orb.gd")
        var parent := get_parent()
        if orb_script != null and parent != null:
            for i in range(3):
                var orb := Node3D.new()
                orb.set_script(orb_script)
                orb.set("freq_id", current_freq)
                orb.set("damage", 16.0)
                orb.set("friendly", true)
                var ang: float = float(i - 1) * 0.26
                var dir3: Vector3 = forward.rotated(Vector3.UP, ang)
                orb.set("velocity", dir3 * 13.0 + Vector3.UP * 1.5)
                parent.add_child(orb)
                orb.global_position = global_position + Vector3.UP * 1.1 + dir3 * 0.6
    if fighter_id == "marea":
        stored_inertia = minf(100.0, stored_inertia + 25.0)
        sig_txt += " // MAREA: +25 INERCIA"
    else:
        dead_timing_window = maxf(dead_timing_window, 2.0)
        sig_txt += " // METRON: DEAD TIMING 2.0s"
    special_flash = sig_txt
    special_flash_timer = 1.3
    if sfx:
        sfx.play("overdrive", 1.2)
    add_combo()
    _update_hud()

func _try_pickup_or_throw() -> void:
    if interact_cd > 0.0:
        return
    interact_cd = 0.25
    if held_object:
        _throw_held_object()
        return
    var target_freak: RigidBody3D = null
    var best_f: float = 2.4
    for f in get_tree().get_nodes_in_group("freaks"):
        var frb: RigidBody3D = f as RigidBody3D
        if frb != null:
            var d_f: float = frb.global_position.distance_to(global_position)
            if d_f < best_f:
                var stunned: bool = float(frb.get("stun_timer")) > 0.0 or float(frb.get("slow_timer")) > 0.0
                if stunned:
                    best_f = d_f
                    target_freak = frb
    if target_freak != null:
        var forward: Vector3 = -global_transform.basis.z.normalized()
        if target_freak.has_method("take_melee_hit"):
            target_freak.take_melee_hit(36.0, forward, 26.0, 1.2, current_freq, "kick")
        target_freak.apply_central_impulse(Vector3.UP * 7.5 + forward * 12.0)
        energy = minf(100.0, energy + 22.0)
        if tel != null:
            tel.call("add_damage_dealt", 36.0)
        _shake_camera(0.45)
        if sfx:
            sfx.play("overdrive", 1.1)
        add_combo()
        _check_phase_end()
        _update_hud()
        return
    var nearest: RigidBody3D = null
    var best_dist: float = 2.2
    for p in get_tree().get_nodes_in_group("pickups"):
        if p is RigidBody3D and not p.get("is_held"):
            var d: float = p.global_position.distance_to(global_position)
            if d < best_dist:
                best_dist = d
                nearest = p
    if nearest:
        held_object = nearest
        nearest.set("is_held", true)
        nearest.set("holder", self)
        hold_timer = HOLD_MAX_TIME
        if sfx:
            sfx.play("pulse_%d" % clampi(current_freq, 0, 2), 1.2)
        if nearest.get("pickup_type") == "core":
            if nearest.has_method("set_frequency"):
                nearest.set_frequency(current_freq)
        _update_hud()

func _throw_held_object() -> void:
    if not held_object:
        return
    var obj: RigidBody3D = held_object
    held_object = null
    obj.set("is_held", false)
    obj.set("holder", null)
    obj.set("was_thrown", true)
    var forward: Vector3 = -global_transform.basis.z.normalized()
    var launch_speed: float = 15.0
    if current_freq == 2:
        launch_speed = 19.0
    obj.global_position = global_position + forward * 1.2 + Vector3.UP * 1.2
    obj.linear_velocity = forward * launch_speed + Vector3.UP * 4.5 + velocity * 0.4
    obj.angular_velocity = Vector3(randf_range(-4, 4), randf_range(-4, 4), randf_range(-4, 4))
    if sfx:
        sfx.play("kick", 1.1)
    _shake_camera(0.18)
    _update_hud()

func _try_aerial_kick() -> void:
    aerial_cd = 1.1
    aerial_timer = 0.65
    velocity.y = -16.5
    var forward: Vector3 = -global_transform.basis.z.normalized()
    velocity.x = forward.x * 8.5
    velocity.z = forward.z * 8.5
    if sfx:
        sfx.play("kick", 0.85)
    _show_attack_fx("kick")
    _shake_camera(0.2)

func _trigger_aerial_slam() -> void:
    aerial_timer = 0.0
    _spawn_pulse_ring(1.6)
    _shake_camera(0.65)
    _apply_arena_damage(8.0)
    if sfx:
        sfx.play("overdrive", 1.15)
    for freak in get_tree().get_nodes_in_group("freaks"):
        if freak is RigidBody3D:
            var diff: Vector3 = freak.global_position - global_position
            var flat := Vector3(diff.x, 0.0, diff.z)
            var dist: float = flat.length()
            if dist < 5.0:
                var dir: Vector3 = flat.normalized() if dist > 0.05 else Vector3.FORWARD
                var falloff: float = maxf(0.3, 1.0 - dist / 5.0)
                var dmg: float = 38.0 * falloff * (1.35 if current_freq == 0 else 1.0) * stats_potency_mult
                if freak.has_method("take_melee_hit"):
                    freak.take_melee_hit(dmg, dir, 15.0 * falloff, 1.0, current_freq, "aerial")
                    energy = minf(100.0, energy + 20.0)
                    if tel != null:
                        tel.call("add_damage_dealt", dmg)
    _check_phase_end()
    _update_hud()

func _try_dash() -> void:
    if dash_cd > 0.0 or dash_timer > 0.0 or is_blocking or thermal_lock_timer > 0.0:
        return
    var move_vec := Vector3.ZERO
    if Input.is_key_pressed(KEY_A): move_vec.x -= 1.0
    if Input.is_key_pressed(KEY_D): move_vec.x += 1.0
    if Input.is_key_pressed(KEY_W): move_vec.z -= 1.0
    if Input.is_key_pressed(KEY_S): move_vec.z += 1.0
    var dir := move_vec.normalized()
    if dir == Vector3.ZERO:
        dir = -global_transform.basis.z.normalized()
    else:
        dir = (global_transform.basis * dir).normalized()
    dash_dir = Vector3(dir.x, 0.0, dir.z).normalized()
    dash_timer = 0.18
    dash_cd = 1.1
    dash_hit_ids.clear()
    invuln_timer = maxf(invuln_timer, 0.26)
    _add_thermal(4.0)
    if tel != null:
        tel.call("add_action", "dash")
    if sfx:
        sfx.play("pulse_%d" % clampi(current_freq, 0, 2), 1.4)
    _spawn_dash_ghost()
    _update_hud()

func _spawn_dash_ghost() -> void:
    var ghost := MeshInstance3D.new()
    var cm := CapsuleMesh.new()
    cm.radius = 0.45
    cm.height = 1.8
    ghost.mesh = cm
    var gm := StandardMaterial3D.new()
    var c: Color = colors[current_freq]
    gm.albedo_color = Color(c.r, c.g, c.b, 0.4)
    gm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    gm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    ghost.material_override = gm
    var parent := get_parent()
    if parent:
        parent.add_child(ghost)
        ghost.global_position = global_position
        var tw := ghost.create_tween()
        tw.tween_property(gm, "albedo_color:a", 0.0, 0.28)
        tw.tween_callback(ghost.queue_free)

func _try_overdrive() -> void:
    if energy < 100.0 or is_blocking or thermal_lock_timer > 0.0:
        return
    energy = 0.0
    berserk_timer = 6.0
    pulse_cd = 0.0
    _add_thermal(35.0)
    _apply_arena_damage(12.0)
    if tel != null:
        tel.call("add_action", "overdrive")
    _spawn_pulse_ring(2.4)
    _shake_camera(0.9)
    if sfx:
        sfx.play("overdrive")
    for r in get_tree().get_nodes_in_group("resonators"):
        if r.has_method("force_activate"):
            r.force_activate()
    for freak in get_tree().get_nodes_in_group("freaks"):
        if freak is RigidBody3D:
            var diff: Vector3 = freak.global_position - global_position
            var dist: float = diff.length()
            if dist < 20.0:
                var dir: Vector3 = diff.normalized() if dist > 0.05 else Vector3.UP
                var falloff: float = maxf(0.25, 1.0 - dist / 20.0)
                var dmg: float = 65.0 * falloff * stats_potency_mult
                if freak.has_method("apply_freq_hit"):
                    freak.apply_freq_hit(current_freq, dir, 26.0 * falloff)
                    if freak.has_method("take_melee_hit"):
                        freak.take_melee_hit(dmg, dir, 18.0 * falloff, 1.2, current_freq, "kick")
                else:
                    freak.apply_central_impulse(dir * 26.0 * falloff + Vector3.UP * 6.0)
                if tel != null:
                    tel.call("add_damage_dealt", dmg)
    synced = true
    _check_phase_end()
    _update_hud()

func _try_melee(kind: String) -> void:
    if is_blocking or thermal_lock_timer > 0.0:
        return
    if kind == "punch" and punch_cd > 0.0:
        return
    if kind == "kick" and kick_cd > 0.0:
        return
    var range_m: float = (2.4 if kind == "punch" else 3.0) * stats_range_mult
    var min_dot: float = 0.35 if kind == "punch" else 0.2
    var dmg: float = (14.0 if kind == "punch" else 26.0) * stats_potency_mult
    var impulse: float = 7.0 if kind == "punch" else 16.0
    var stun: float = 0.35 if kind == "punch" else 0.85

    if current_freq == 0:
        if kind == "kick":
            dmg *= 1.35
            impulse *= 1.3
        else:
            dmg *= 1.15
    elif current_freq == 1:
        stun += 0.45 if kind == "punch" else 0.65
    elif current_freq == 2:
        range_m += 0.6
    if dash_timer > 0.0:
        dmg *= 1.4
        impulse *= 1.5
        range_m += 1.0
    if berserk_timer > 0.0:
        dmg *= 1.6
        impulse *= 1.3
    if fighter_id == "metron" and dead_timing_window > 0.0:
        dmg *= 2.4
        impulse *= 1.45
        dead_timing_window = 0.0
        special_flash = "DEAD TIMING // CRITICO"
        special_flash_timer = 1.0
        _spawn_pulse_ring(0.95)
        if sfx:
            sfx.play("resonate", 1.25)
    var combo_mult: float = 1.0 + minf(0.6, float(combo_count) * 0.06)
    dmg *= combo_mult
    var rpg_node := get_node_or_null("/root/RPG")
    if rpg_node:
        dmg *= float(rpg_node.call("damage_mult"))

    if kind == "punch":
        punch_cd = 0.23 if (current_freq == 2 or fighter_id == "metron") else 0.28
        _add_thermal(2.0)
        if sfx:
            sfx.play("punch")
    else:
        kick_cd = 0.60 if fighter_id == "metron" else 0.65
        _add_thermal(6.0)
        if sfx:
            sfx.play("kick")

    _show_attack_fx(kind)
    var forward: Vector3 = -global_transform.basis.z.normalized()
    var hit_any: bool = false
    var hits_count: int = 0
    var resonated_any: bool = false

    for r in get_tree().get_nodes_in_group("resonators"):
        if r.has_method("try_resonate"):
            var rdiff: Vector3 = r.global_position - global_position
            var rflat := Vector3(rdiff.x, 0.0, rdiff.z)
            if rflat.length() <= range_m + 0.9:
                if r.try_resonate(current_freq, global_position):
                    resonated_any = true
                    energy = minf(100.0, energy + 25.0)
                    _apply_arena_damage(6.0)
                    if tel != null:
                        tel.call("add_action", "resonate")

    for freak in get_tree().get_nodes_in_group("freaks"):
        if freak is RigidBody3D:
            var diff: Vector3 = freak.global_position - global_position
            var flat := Vector3(diff.x, 0.0, diff.z)
            var dist: float = flat.length()
            if dist <= range_m:
                var dir: Vector3 = flat.normalized() if dist > 0.01 else forward
                if dist < 1.2 or forward.dot(dir) >= min_dot:
                    if freak.has_method("take_melee_hit"):
                        freak.take_melee_hit(dmg, dir, impulse, stun, current_freq, kind)
                        hit_any = true
                        hits_count += 1
                        energy = minf(100.0, energy + (14.0 if kind == "punch" else 22.0))

    if hit_any:
        _apply_arena_damage(3.5 if kind == "punch" else 6.0)
        if tel != null:
            tel.call("add_damage_dealt", dmg * float(hits_count))
        _shake_camera(0.22 if kind == "punch" else 0.42)

    if kind == "kick" and current_freq == 0 and hit_any:
        _spawn_pulse_ring(0.9)
        for f2 in get_tree().get_nodes_in_group("freaks"):
            if f2 is RigidBody3D:
                var d2: float = f2.global_position.distance_to(global_position)
                if d2 > 0.1 and d2 < 2.8:
                    var dir2: Vector3 = (f2.global_position - global_position).normalized()
                    if f2.has_method("take_melee_hit"):
                        f2.take_melee_hit(12.0, dir2, 10.0, 0.5, 0, "punch")
                        if tel != null:
                            tel.call("add_damage_dealt", 12.0)

    for p in get_tree().get_nodes_in_group("pickups"):
        if p is RigidBody3D and p.get("pickup_type") == "crate":
            var pdiff: Vector3 = p.global_position - global_position
            var pflat := Vector3(pdiff.x, 0.0, pdiff.z)
            if pflat.length() <= range_m + 0.5:
                if p.has_method("break_crate"):
                    p.break_crate(current_freq)

    if hit_any or resonated_any:
        add_combo()
    if resonated_any:
        _after_resonated_effect(true)
    else:
        _check_phase_end()
    _update_hud()

func _check_phase_end() -> void:
    var freaks_left: int = get_tree().get_nodes_in_group("freaks").size()
    if next_scene == "":
        if freaks_left == 0 and not victory:
            victory = true
            _export_combat_telemetry("victory")
        return
    if synced and (not requires_clear or freaks_left == 0) and not transitioning:
        _start_transition()

func _show_attack_fx(kind: String) -> void:
    if not atk_fx:
        return
    fx_timer = 0.14 if kind == "punch" else 0.2
    atk_fx.visible = true
    if kind == "punch":
        atk_fx.position = Vector3(0, 0.2, -1.1)
        atk_fx.scale = Vector3(0.9, 0.8, 1.2)
    else:
        atk_fx.position = Vector3(0, 0.1, -1.45)
        atk_fx.scale = Vector3(1.2, 1.0, 1.8)

func _spawn_pulse_ring(radius_scale: float = 1.0) -> void:
    var ring := MeshInstance3D.new()
    var tm := TorusMesh.new()
    tm.inner_radius = 0.82
    tm.outer_radius = 1.0
    ring.mesh = tm
    var m := StandardMaterial3D.new()
    var c: Color = colors[current_freq]
    m.albedo_color = Color(c.r, c.g, c.b, 0.65)
    m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    ring.material_override = m
    var parent := get_parent()
    if not parent:
        return
    parent.add_child(ring)
    ring.global_position = global_position + Vector3(0.0, 0.25, 0.0)
    ring.scale = Vector3(0.4, 0.8, 0.4)
    var tw := ring.create_tween()
    tw.set_parallel(true)
    tw.tween_property(ring, "scale", Vector3(4.2 * radius_scale, 1.0, 4.2 * radius_scale), 0.35)
    tw.tween_property(m, "albedo_color:a", 0.0, 0.35)
    tw.chain().tween_callback(ring.queue_free)

func _handle_resonance_and_pulse() -> void:
    if is_blocking or thermal_lock_timer > 0.0:
        if thermal_lock_timer > 0.0:
            special_flash = "SOBRECALENTADO // ESPERA DISIPACION"
            special_flash_timer = 0.8
            _update_hud()
        return
    if fighter_id == "marea" and stored_inertia >= 45.0:
        stored_inertia -= 45.0
        special_flash = "INERTIA BLOOM // DESCARGA DE INERCIA"
        special_flash_timer = 1.2
        _spawn_pulse_ring(1.9)
        _shake_camera(0.7)
        _add_thermal(14.0)
        _apply_arena_damage(14.0)
        if sfx:
            sfx.play("overdrive", 1.25)
        for freak in get_tree().get_nodes_in_group("freaks"):
            if freak is RigidBody3D:
                var diff: Vector3 = freak.global_position - global_position
                var dist: float = diff.length()
                if dist > 0.1 and dist < 7.5:
                    var dir: Vector3 = diff.normalized()
                    var dmg: float = 46.0 * stats_potency_mult * (1.0 - dist / 9.0)
                    if freak.has_method("take_melee_hit"):
                        freak.take_melee_hit(dmg, dir, 22.0, 1.1, current_freq, "kick")
                    if freak.has_method("apply_freq_hit"):
                        freak.apply_freq_hit(current_freq, dir, 18.0)
                    if tel != null:
                        tel.call("add_damage_dealt", dmg)
        energy = minf(100.0, energy + 20.0)
        _update_hud()
        return

    if pulse_cd > 0.0:
        return
    pulse_cd = 1.45 if overheated else 1.0
    _add_thermal(10.0)
    _apply_arena_damage(6.0)
    if tel != null:
        tel.call("add_action", "pulse")
    var just_resonated: bool = false
    for r in get_tree().get_nodes_in_group("resonators"):
        if r.has_method("try_resonate"):
            if r.try_resonate(current_freq, global_position):
                just_resonated = true
    _after_resonated_effect(just_resonated)
    _update_hud()

func _after_resonated_effect(just_resonated: bool) -> void:
    var total: int = get_tree().get_nodes_in_group("resonators").size()
    var act: int = _count_activated_resonators()
    if act >= total and total > 0 and not synced:
        synced = true
    var boost: float = 2.2 if just_resonated else 1.0
    if synced:
        boost *= 1.5
    if current_freq == 1:
        boost *= 1.25
    if sfx:
        if just_resonated:
            sfx.play("resonate")
        else:
            sfx.play_pulse(current_freq)
    emit_freq_pulse(boost)
    if current_freq == 1:
        for freak in get_tree().get_nodes_in_group("freaks"):
            if freak is RigidBody3D:
                var diff: Vector3 = global_position - freak.global_position
                var dist: float = diff.length()
                if dist > 0.2 and dist < 9.0:
                    freak.apply_central_impulse(diff.normalized() * 8.0 * (1.0 - dist / 9.0) + Vector3.UP * 1.5)
    _spawn_pulse_ring(1.0 if synced else 0.75)
    _shake_camera(0.3 if just_resonated else 0.12)
    if just_resonated:
        energy = minf(100.0, energy + 25.0)
    _check_phase_end()
    _update_hud()

func _start_transition() -> void:
    transitioning = true
    var rs := get_node_or_null("/root/RunState")
    if rs != null:
        rs.call("save_for_next_phase", self)
    if sfx:
        sfx.play("resonate", 0.8)
    await get_tree().create_timer(1.4).timeout
    get_tree().change_scene_to_file(next_scene)

func emit_freq_pulse(multiplier: float = 1.0) -> void:
    for freak in get_tree().get_nodes_in_group("freaks"):
        if freak is RigidBody3D:
            var diff: Vector3 = freak.global_position - global_position
            var dist: float = diff.length()
            if dist > 0.1 and dist < 12.0:
                var strength: float = pulse_impulse * multiplier * (1.0 - dist / 12.0)
                var dir: Vector3 = diff.normalized()
                if freak.has_method("apply_freq_hit"):
                    freak.apply_freq_hit(current_freq, dir, strength)
                else:
                    freak.apply_central_impulse(dir * strength + Vector3.UP * 3.5 * multiplier)
                energy = minf(100.0, energy + 12.0)
                if tel != null:
                    tel.call("add_damage_dealt", 20.0 * multiplier)

func _physics_process(delta: float) -> void:
    _update_brawler_camera(delta: float)
    punch_cd = maxf(0.0, punch_cd - delta)
    kick_cd = maxf(0.0, kick_cd - delta)
    pulse_cd = maxf(0.0, pulse_cd - delta)
    dash_cd = maxf(0.0, dash_cd - delta)
    aerial_cd = maxf(0.0, aerial_cd - delta)
    interact_cd = maxf(0.0, interact_cd - delta)
    parry_cd = maxf(0.0, parry_cd - delta)
    remix_cd = maxf(0.0, remix_cd - delta)
    thermal_lock_timer = maxf(0.0, thermal_lock_timer - delta)
    berserk_timer = maxf(0.0, berserk_timer - delta)
    dead_timing_window = maxf(0.0, dead_timing_window - delta)
    special_flash_timer = maxf(0.0, special_flash_timer - delta)

    var cool_rate: float = 9.0 if overheated else 13.0
    thermal_load = maxf(0.0, thermal_load - cool_rate * delta)
    if overheated and thermal_load <= 35.0 and thermal_lock_timer <= 0.0:
        overheated = false
    if tel != null:
        tel.call("tick", delta)

    if aura_root != null and is_instance_valid(aura_root):
        aura_root.rotation.y += delta * (1.4 + energy * 0.012)
        if aura_mat_a != null:
            var pulse_a: float = 0.45 + 0.25 * sin(Time.get_ticks_msec() * 0.004)
            aura_mat_a.albedo_color = Color(colors[current_freq].r, colors[current_freq].g, colors[current_freq].b, clampf(pulse_a + thermal_load * 0.002, 0.2, 0.9))
    if mood_root != null and is_instance_valid(mood_root):
        mood_root.rotation.y += delta * 0.12
        for i in range(mood_lights.size()):
            var lt: OmniLight3D = mood_lights[i] as OmniLight3D
            if lt != null and is_instance_valid(lt):
                lt.light_energy = 1.2 + 0.5 * sin(Time.get_ticks_msec() * 0.0015 + float(i))

    if held_object:
        hold_timer -= delta
        if hold_timer <= 0.0:
            _throw_held_object()
    if combo_timer > 0.0:
        combo_timer -= delta
        if combo_timer <= 0.0:
            combo_count = 0
    if dash_timer > 0.0:
        dash_timer -= delta
    if aerial_timer > 0.0:
        aerial_timer -= delta

    if shake_amount > 0.0 and cam and is_instance_valid(cam):
        shake_amount = maxf(0.0, shake_amount - delta * 1.8)
        cam.h_offset = randf_range(-shake_amount, shake_amount) * 0.35
        cam.v_offset = randf_range(-shake_amount, shake_amount) * 0.35

    hud_timer += delta
    if hud_timer >= 0.12:
        hud_timer = 0.0
        _update_hud()

    if fx_timer > 0.0:
        fx_timer -= delta
        if fx_timer <= 0.0 and atk_fx:
            atk_fx.visible = false
    if invuln_timer > 0.0:
        invuln_timer -= delta
        if invuln_timer <= 0.0 and not dead:
            _apply_freq_color()
    if not is_on_floor():
        velocity.y -= gravity * delta
    elif aerial_timer > 0.0:
        _trigger_aerial_slam()

    if not dead and not victory and global_position.y < -14.0:
        _die_player()

    if dead:
        defeat_restart_timer -= delta
        velocity = Vector3.ZERO
        move_and_slide()
        if defeat_restart_timer <= 0.0:
            get_tree().reload_current_scene()
        return

    if dead or victory or intro_active:
        velocity.x = move_toward(velocity.x, 0.0, speed)
        velocity.z = move_toward(velocity.z, 0.0, speed)
        move_and_slide()
        return

    var want_block: bool = Input.is_key_pressed(KEY_C) and is_on_floor() and dash_timer <= 0.0 and aerial_timer <= 0.0
    if want_block and not is_blocking:
        block_time = 0.0
    is_blocking = want_block
    if block_fx != null and is_instance_valid(block_fx):
        block_fx.visible = is_blocking
        if is_blocking and block_fx_mat != null:
            var parry_glow: bool = block_time <= 0.35
            if parry_glow:
                block_fx_mat.albedo_color = Color(1.0, 0.95, 0.3, 0.55)
            else:
                block_fx_mat.albedo_color = Color(colors[current_freq].r, colors[current_freq].g, colors[current_freq].b, 0.28)
    if is_blocking:
        block_time += delta
        velocity.x = move_toward(velocity.x, 0.0, speed * 2.5)
        velocity.z = move_toward(velocity.z, 0.0, speed * 2.5)
        move_and_slide()
        return

    if Input.is_key_pressed(KEY_SPACE) and is_on_floor():
        velocity.y = jump_velocity

    if dash_timer > 0.0:
        velocity.x = dash_dir.x * 15.5
        velocity.z = dash_dir.z * 15.5
        if current_freq == 2:
            for freak in get_tree().get_nodes_in_group("freaks"):
                if freak is RigidBody3D:
                    var fid: int = freak.get_instance_id()
                    if fid in dash_hit_ids:
                        continue
                    if freak.global_position.distance_to(global_position) < 1.7:
                        dash_hit_ids.append(fid)
                        if freak.has_method("take_melee_hit"):
                            freak.take_melee_hit(14.0, dash_dir, 9.0, 0.6, 2, "punch")
                            if tel != null:
                                tel.call("add_damage_dealt", 14.0)
                        energy = minf(100.0, energy + 10.0)
        move_and_slide()
        return

    if aerial_timer > 0.0:
        move_and_slide()
        return

    var input_dir := Vector2.ZERO
    if Input.is_key_pressed(KEY_A): input_dir.x -= 1.0
    if Input.is_key_pressed(KEY_D): input_dir.x += 1.0
    if Input.is_key_pressed(KEY_W): input_dir.y -= 1.0
    if Input.is_key_pressed(KEY_S): input_dir.y += 1.0
    input_dir = input_dir.normalized()
    var move_speed: float = speed * stats_speed_mult
    var direction := (global_transform.basis * Vector3(input_dir.x, 0.0, input_dir.y)).normalized()
    if direction != Vector3.ZERO:
        velocity.x = direction.x * move_speed
        velocity.z = direction.z * move_speed
        var target_yaw: float = atan2(-direction.x, -direction.z)
        rotation.y = lerp_angle(rotation.y, target_yaw, 10.0 * delta)
    else:
        velocity.x = move_toward(velocity.x, 0.0, move_speed)
        velocity.z = move_toward(velocity.z, 0.0, move_speed)
    move_and_slide()

func _compute_node_aabb(node: Node) -> AABB:
    var has_box: bool = false
    var result: AABB = AABB()
    var stack: Array = [node]
    while not stack.is_empty():
        var cur: Node = stack.pop_back()
        if cur is VisualInstance3D:
            var vi: VisualInstance3D = cur as VisualInstance3D
            var box: AABB = vi.get_aabb()
            if box.size.length_squared() > 0.000001:
                if not has_box:
                    result = box
                    has_box = true
                else:
                    result = result.merge(box)
        for ch in cur.get_children():
            stack.append(ch)
    return result

func _normalize_glb_avatar(model_root: Node3D, target_height: float = 1.75, rot_y_deg: float = 0.0) -> void:
    if model_root == null or not is_instance_valid(model_root):
        return
    model_root.rotation_degrees.y = rot_y_deg
    var raw_aabb: AABB = _compute_node_aabb(model_root)
    if raw_aabb.size.y > 0.001:
        var s: float = target_height / raw_aabb.size.y
        model_root.scale = Vector3(s, s, s)
        var norm_aabb: AABB = _compute_node_aabb(model_root)
        var cx: float = norm_aabb.position.x + norm_aabb.size.x * 0.5
        var cz: float = norm_aabb.position.z + norm_aabb.size.z * 0.5
        model_root.position.x -= cx
        model_root.position.z -= cz
        model_root.position.y -= norm_aabb.position.y


func _setup_brawler_camera_and_dressing() -> void:
    if _brawler_cam == null or not is_instance_valid(_brawler_cam):
        _brawler_cam = get_viewport().get_camera_3d()
        if _brawler_cam != null:
            _cam_fov_base = _brawler_cam.fov
    if get_parent() != null and get_parent().get_node_or_null("ArenaDressing") == null:
        var dress_script: Script = load("res://arena_dressing.gd")
        if dress_script != null:
            var dress_node: Node3D = Node3D.new()
            dress_node.set_script(dress_script)
            get_parent().add_child(dress_node)
            _arena_dressing_ref = dress_node

func _find_nearest_freak_pos() -> Vector3:
    var best_pos: Vector3 = global_position + global_transform.basis.z * -2.5
    var best_dist: float = 9999.0
    var groups_to_check: Array[String] = ["freaks", "freak", "enemies"]
    var seen: Dictionary = {}
    for g in groups_to_check:
        for n in get_tree().get_nodes_in_group(g):
            if n == null or not is_instance_valid(n) or seen.has(n.get_instance_id()):
                continue
            seen[n.get_instance_id()] = true
            if n is Node3D:
                var n3: Node3D = n as Node3D
                var is_dead_v: Variant = n.get("dead")
                if is_dead_v != null and bool(is_dead_v):
                    continue
                var d: float = global_position.distance_to(n3.global_position)
                if d < best_dist:
                    best_dist = d
                    best_pos = n3.global_position
    return best_pos

func _update_brawler_camera(delta: float) -> void:
    if _brawler_cam == null or not is_instance_valid(_brawler_cam):
        _brawler_cam = get_viewport().get_camera_3d()
        if _brawler_cam == null:
            return
        _cam_fov_base = _brawler_cam.fov

    var enemy_pos: Vector3 = _find_nearest_freak_pos()
    var mid: Vector3 = (global_position + enemy_pos) * 0.5
    var separation: float = global_position.distance_to(enemy_pos)
    var desired_dist: float = clampf(5.2 + separation * 0.42, 5.0, 8.6)
    if berserk_timer > 0.0 or remix_charge >= 100.0:
        desired_dist = clampf(desired_dist - 0.9, 4.4, 7.4)
    _cam_current_dist = lerpf(_cam_current_dist, desired_dist, clampf(delta * 4.5, 0.0, 1.0))

    # 2.5D/3D brawler framing: ligero angulo lateral + altura industrial
    var cam_offset: Vector3 = Vector3(2.6, 3.35, 5.4).normalized() * _cam_current_dist
    var desired_pos: Vector3 = mid + cam_offset
    var look_target: Vector3 = mid + Vector3(0.0, 1.15, 0.0)
    if berserk_timer > 0.0 or remix_charge >= 100.0:
        desired_pos.y -= 0.55
        look_target.y += 0.35

    _brawler_cam.global_position = _brawler_cam.global_position.lerp(desired_pos, clampf(delta * 5.2, 0.0, 1.0))
    _brawler_cam.look_at(look_target, Vector3.UP)

    # FOV punch en impactos / paradas / berserk
    _cam_punch_boost = lerpf(_cam_punch_boost, 0.0, clampf(delta * 7.5, 0.0, 1.0))
    _cam_zoom_boost = lerpf(_cam_zoom_boost, 0.0, clampf(delta * 5.0, 0.0, 1.0))
    var target_fov: float = _cam_fov_base + _cam_punch_boost - _cam_zoom_boost
    if berserk_timer > 0.0:
        target_fov += 3.5
    _brawler_cam.fov = lerpf(_brawler_cam.fov, target_fov, clampf(delta * 8.0, 0.0, 1.0))
