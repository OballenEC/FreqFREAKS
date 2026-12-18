extends RigidBody3D

@export var weakness_freq: int = 0
@export var max_hp: float = 130.0
@export var move_force: float = 34.0
@export var contact_damage: float = 12.0
@export var freak_class: int = 0

var hp: float = 130.0
var max_hp_real: float = 130.0
var spawn_pos: Vector3
var mat: StandardMaterial3D
var hp_label: Label3D
var sfx: Node
var current_weakness: int = 0
var boss_cycle_timer: float = 0.0
var boss_phase: int = 1

var attack_cooldown: float = 0.0
var stun_timer: float = 0.0
var slow_timer: float = 0.0
var burn_timer: float = 0.0
var burn_tick: float = 0.0
var hit_flash: float = 0.0
var knockback_resist: float = 1.0
var lunge_cd: float = 0.0
var orb_cd: float = 1.2
var dying: bool = false
var intro_frozen: bool = false
var orbit_node: Node3D = null
var orbit_angle: float = 0.0

func _spawn_popup(txt: String, col: Color, fsize: int = 38) -> void:
	var pop := load("res://popup.gd")
	if pop != null:
		pop.call("spawn", get_parent(), global_position + Vector3(0.0, 1.9, 0.0), txt, col, fsize)

var weakness_colors: Array[Color] = [
    Color(1.0, 0.15, 0.25, 1.0),
    Color(0.75, 0.2, 1.0, 1.0),
    Color(0.1, 0.9, 1.0, 1.0)
]
var freq_short: Array[String] = ["ROJA", "VIOLETA", "CIAN"]
var class_names: Array[String] = ["STRIKER", "BRUTE", "RESONANTE", "JEFE BREAKPOINT"]

func _ready() -> void:
    spawn_pos = global_position
    current_weakness = weakness_freq
    sfx = get_node_or_null("/root/Sfx")

    if freak_class == 1:
        mass = 4.5
        max_hp *= 1.9
        contact_damage = 18.0
        knockback_resist = 0.5
        move_force = 26.0
    elif freak_class == 2:
        mass = 3.0
        max_hp *= 1.55
        contact_damage = 14.0
        knockback_resist = 0.7
        move_force = 32.0
        orb_cd = 1.6
    elif freak_class == 3:
        mass = 7.0
        max_hp = 480.0
        contact_damage = 22.0
        knockback_resist = 0.25
        move_force = 30.0
        orb_cd = 2.0
        lunge_cd = 2.0
        if sfx:
            sfx.play("boss")

    max_hp_real = max_hp
    hp = max_hp_real
    linear_damp = 1.4
    angular_damp = 2.0

    mat = StandardMaterial3D.new()
    mat.albedo_color = Color(0.78, 0.8, 0.86, 1.0) if freak_class != 3 else Color(0.25, 0.22, 0.32, 1.0)
    mat.metallic = 0.45
    mat.roughness = 0.3
    mat.emission_enabled = true
    mat.emission = weakness_colors[clampi(current_weakness, 0, 2)]
    mat.emission_energy_multiplier = 0.45 if freak_class != 3 else 0.8
    $MeshInstance3D.material_override = mat
    _build_class_visuals()

    hp_label = Label3D.new()
    hp_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    hp_label.font_size = 34
    hp_label.pixel_size = 0.0052
    hp_label.outline_size = 8
    hp_label.position = Vector3(0.0, 1.65, 0.0)
    hp_label.no_depth_test = true
    add_child(hp_label)
    _update_label()


func _build_class_visuals() -> void:
    var accent: Color = weakness_colors[clampi(current_weakness, 0, 2)]
    if freak_class == 0:
        for side in [-1.0, 1.0]:
            var fin := MeshInstance3D.new()
            var pm := PrismMesh.new()
            pm.size = Vector3(0.14, 0.65, 0.26)
            fin.mesh = pm
            var fm := StandardMaterial3D.new()
            fm.albedo_color = Color(0.25, 0.27, 0.32, 1.0)
            fm.metallic = 0.6
            fm.roughness = 0.3
            fm.emission_enabled = true
            fm.emission = accent
            fm.emission_energy_multiplier = 0.6
            fin.material_override = fm
            fin.position = Vector3(side * 0.52, 0.55, -0.15)
            fin.rotation_degrees = Vector3(-18.0, 0.0, side * -24.0)
            add_child(fin)
    elif freak_class == 1:
        for side in [-1.0, 1.0]:
            var pad := MeshInstance3D.new()
            var bm := BoxMesh.new()
            bm.size = Vector3(0.55, 0.38, 0.62)
            pad.mesh = bm
            var pm2 := StandardMaterial3D.new()
            pm2.albedo_color = Color(0.18, 0.18, 0.22, 1.0)
            pm2.metallic = 0.75
            pm2.roughness = 0.35
            pm2.emission_enabled = true
            pm2.emission = accent
            pm2.emission_energy_multiplier = 0.45
            pad.material_override = pm2
            pad.position = Vector3(side * 0.68, 0.45, 0.0)
            pad.rotation_degrees = Vector3(0.0, 0.0, side * -15.0)
            add_child(pad)
        var crown := MeshInstance3D.new()
        var cm := BoxMesh.new()
        cm.size = Vector3(0.42, 0.22, 0.42)
        crown.mesh = cm
        var c_mat := StandardMaterial3D.new()
        c_mat.albedo_color = Color(0.28, 0.2, 0.22, 1.0)
        c_mat.emission_enabled = true
        c_mat.emission = accent
        c_mat.emission_energy_multiplier = 0.8
        crown.material_override = c_mat
        crown.position = Vector3(0.0, 1.22, 0.0)
        add_child(crown)
    elif freak_class == 2:
        orbit_node = Node3D.new()
        orbit_node.position = Vector3(0.0, 0.95, 0.0)
        add_child(orbit_node)
        var ring := MeshInstance3D.new()
        var tm := TorusMesh.new()
        tm.inner_radius = 0.82
        tm.outer_radius = 0.88
        ring.mesh = tm
        var rm := StandardMaterial3D.new()
        rm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
        rm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
        rm.albedo_color = Color(accent.r, accent.g, accent.b, 0.65)
        ring.material_override = rm
        ring.rotation_degrees = Vector3(22.0, 0.0, 12.0)
        orbit_node.add_child(ring)
        var sat := MeshInstance3D.new()
        var sm := SphereMesh.new()
        sm.radius = 0.15
        sm.height = 0.3
        sat.mesh = sm
        var smat := StandardMaterial3D.new()
        smat.albedo_color = accent
        smat.emission_enabled = true
        smat.emission = accent
        smat.emission_energy_multiplier = 2.4
        sat.material_override = smat
        sat.position = Vector3(0.85, 0.0, 0.0)
        orbit_node.add_child(sat)
    elif freak_class == 3:
        var halo := MeshInstance3D.new()
        var tm2 := TorusMesh.new()
        tm2.inner_radius = 0.95
        tm2.outer_radius = 1.04
        halo.mesh = tm2
        var hm := StandardMaterial3D.new()
        hm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
        hm.albedo_color = Color(1.0, 0.35, 0.75, 0.85)
        hm.emission_enabled = true
        hm.emission = Color(1.0, 0.25, 0.7, 1.0)
        hm.emission_energy_multiplier = 2.2
        halo.material_override = hm
        halo.position = Vector3(0.0, 1.55, 0.0)
        halo.rotation_degrees = Vector3(18.0, 0.0, 0.0)
        add_child(halo)
        for i in range(4):
            var spike := MeshInstance3D.new()
            var spm := PrismMesh.new()
            spm.size = Vector3(0.18, 0.75, 0.18)
            spike.mesh = spm
            var spmat := StandardMaterial3D.new()
            spmat.albedo_color = Color(0.16, 0.14, 0.22, 1.0)
            spmat.emission_enabled = true
            spmat.emission = accent
            spmat.emission_energy_multiplier = 0.9
            spike.material_override = spmat
            var ang: float = float(i) * TAU / 4.0 + 0.6
            spike.position = Vector3(cos(ang) * 0.95, 0.45, sin(ang) * 0.95)
            spike.rotation_degrees = Vector3(0.0, rad_to_deg(-ang), 25.0)
            add_child(spike)

func _update_label() -> void:
    if not hp_label:
        return
    var idx_c: int = clampi(freak_class, 0, 3)
    var idx_w: int = clampi(current_weakness, 0, 2)
    var cname: String = class_names[idx_c]
    if freak_class == 3 and boss_phase == 2:
        cname = "JEFE F2"
    var wname: String = freq_short[idx_w]
    var prefix: String = "DEBIL: " if freak_class != 3 else "CAMBIA: "
    hp_label.text = "%s [%s%s] HP:%d/%d" % [cname, prefix, wname, int(maxf(0.0, hp)), int(max_hp_real)]
    hp_label.modulate = weakness_colors[idx_w]

func take_melee_hit(damage: float, dir: Vector3, impulse_strength: float, stun_time: float, attacker_freq: int, attack_kind: String) -> void:
    if dying:
        return

    var dmg_mult: float = 1.0
    var kb_mult: float = knockback_resist

    if attacker_freq == current_weakness:
        dmg_mult = 1.5

    if freak_class == 2:
        dmg_mult *= 1.25 if attacker_freq == current_weakness else 0.75
    elif freak_class == 1:
        kb_mult *= 0.65

    if attack_kind == "kick" or attack_kind == "aerial":
        impulse_strength *= 1.25
        stun_time *= 1.2

    if attacker_freq == 0:
        burn_timer = maxf(burn_timer, 2.6 if attack_kind == "kick" else 1.2)
    elif attacker_freq == 1:
        stun_time += 0.45 if attack_kind == "punch" else 0.65
    elif attacker_freq == 2:
        slow_timer = maxf(slow_timer, 2.8)

    hp -= damage * dmg_mult
    stun_timer = maxf(stun_timer, stun_time * (0.55 if freak_class == 3 else 1.0))
    hit_flash = 0.18

    mat.emission = Color(1.0, 0.35, 0.1, 1.0)
    mat.emission_energy_multiplier = 2.6

    var push: Vector3 = dir * impulse_strength * kb_mult
    if attack_kind == "kick" or attack_kind == "aerial":
        push += Vector3.UP * (1.2 if freak_class == 3 else 3.2) * kb_mult
    else:
        push += Vector3.UP * (0.4 if freak_class == 3 else 1.0) * kb_mult
    apply_central_impulse(push)

    if sfx:
        sfx.play("hit", randf_range(0.9, 1.15))

    if freak_class == 3 and boss_phase == 1 and hp <= max_hp_real * 0.5 and hp > 0.0:
        _enter_boss_phase2()

    _update_label()

    if hp <= 0.0:
        _die()

func apply_freq_hit(freq_id: int, impulse_vec: Vector3, base_strength: float) -> void:
    if dying:
        return
    var mult: float = 1.0
    if freq_id == current_weakness:
        mult = 2.3
        hp -= 25.0 if freak_class != 3 else 34.0
        mat.emission = Color(1.0, 0.35, 0.1, 1.0)
        mat.emission_energy_multiplier = 2.2
    else:
        mult = 0.85
        hp -= 8.0 if freak_class != 3 else 10.0
        mat.emission = Color(0.3, 0.35, 0.9, 1.0)
        mat.emission_energy_multiplier = 1.5

    if freq_id == 0:
        burn_timer = maxf(burn_timer, 1.4)
    elif freq_id == 1:
        stun_timer = maxf(stun_timer, 1.1)
    elif freq_id == 2:
        slow_timer = maxf(slow_timer, 2.0)

    var pcol2: Color = Color(1.0, 0.45, 0.85, 1.0) if freq_id == current_weakness else Color(0.5, 0.8, 1.0, 1.0)
    _spawn_popup("PULSO", pcol2, 34)
    stun_timer = maxf(stun_timer, 0.65 * (0.5 if freak_class == 3 else 1.0))
    hit_flash = 0.18
    apply_central_impulse(impulse_vec * base_strength * mult * knockback_resist + Vector3.UP * 2.8 * mult * (0.5 if freak_class == 3 else 1.0))

    if freak_class == 3 and boss_phase == 1 and hp <= max_hp_real * 0.5 and hp > 0.0:
        _enter_boss_phase2()

    _update_label()

    if hp <= 0.0:
        _die()

func _enter_boss_phase2() -> void:
    boss_phase = 2
    boss_cycle_timer = 0.0
    orb_cd = 0.8
    lunge_cd = 0.8
    move_force = 38.0
    if sfx:
        sfx.play("boss", 1.15)
    _update_label()

func _spawn_orb(player_pos: Vector3, offset_yaw: float = 0.0) -> void:
    var orb_script := load("res://orb.gd")
    if not orb_script:
        return
    var orb := Node3D.new()
    orb.set_script(orb_script)
    orb.set("freq_id", current_weakness)
    orb.set("damage", 10.0 if freak_class != 3 else 14.0)
    orb.set("friendly", false)
    var origin: Vector3 = global_position + Vector3(0.0, 0.9, 0.0)
    var target: Vector3 = player_pos + Vector3(0.0, 0.6, 0.0)
    var dir: Vector3 = (target - origin).normalized()
    if offset_yaw != 0.0:
        dir = dir.rotated(Vector3.UP, offset_yaw)
    orb.set("velocity", dir * 9.0)
    var parent := get_tree().current_scene
    if not parent:
        parent = get_parent()
    if parent:
        parent.add_child(orb)
        orb.global_position = origin

func _die() -> void:
    if dying:
        return
    dying = true
    remove_from_group("freaks")
    var rpg_node := get_node_or_null("/root/RPG")
    if rpg_node:
        rpg_node.call("register_kill", 2 if freak_class == 3 else 1)
    var tel_node := get_node_or_null("/root/Telemetry")
    if tel_node:
        tel_node.call("add_kill")
    var player := get_tree().get_first_node_in_group("player")
    if player != null and player.has_method("on_freak_defeated"):
        player.call("on_freak_defeated", freak_class, current_weakness)
    if sfx:
        sfx.play("overdrive", 1.35)
    collision_layer = 0
    collision_mask = 0
    freeze = true
    var tween := create_tween()
    tween.tween_property(self, "scale", Vector3(0.05, 0.05, 0.05), 0.25)
    tween.tween_callback(queue_free)

func _physics_process(delta: float) -> void:
    if dying:
        return

    if orbit_node != null and is_instance_valid(orbit_node):
        orbit_angle += delta * (1.8 if slow_timer <= 0.0 else 0.7)
        orbit_node.rotation.y = orbit_angle

    if intro_frozen:
        linear_velocity.x = move_toward(linear_velocity.x, 0.0, 22.0 * delta)
        linear_velocity.z = move_toward(linear_velocity.z, 0.0, 22.0 * delta)
        return

    attack_cooldown = maxf(0.0, attack_cooldown - delta)
    stun_timer = maxf(0.0, stun_timer - delta)
    slow_timer = maxf(0.0, slow_timer - delta)
    lunge_cd = maxf(0.0, lunge_cd - delta)
    orb_cd = maxf(0.0, orb_cd - delta)

    if freak_class == 3:
        boss_cycle_timer += delta
        var cycle_len: float = 3.0 if boss_phase == 2 else 4.5
        if boss_cycle_timer >= cycle_len:
            boss_cycle_timer = 0.0
            current_weakness = (current_weakness + 1) % 3
            if hit_flash <= 0.0 and mat:
                mat.emission = weakness_colors[clampi(current_weakness, 0, 2)]
                mat.emission_energy_multiplier = 1.0 if boss_phase == 2 else 0.8
            _update_label()

    if burn_timer > 0.0:
        burn_timer -= delta
        burn_tick -= delta
        if burn_tick <= 0.0:
            burn_tick = 0.5
            hp -= 5.0
            hit_flash = 0.12
            mat.emission = Color(1.0, 0.45, 0.05, 1.0)
            mat.emission_energy_multiplier = 2.4
            _update_label()
            if hp <= 0.0:
                _die()
                return

    if hit_flash > 0.0:
        hit_flash -= delta
        if hit_flash <= 0.0 and mat:
            if slow_timer > 0.0:
                mat.emission = Color(0.1, 0.85, 1.0, 1.0)
                mat.emission_energy_multiplier = 1.2
            else:
                mat.emission = weakness_colors[clampi(current_weakness, 0, 2)]
                mat.emission_energy_multiplier = 0.45 if freak_class != 3 else (1.0 if boss_phase == 2 else 0.8)

    if global_position.y < -14.0:
        global_position = spawn_pos
        linear_velocity = Vector3.ZERO
        angular_velocity = Vector3.ZERO
        return

    var hv := Vector3(linear_velocity.x, 0.0, linear_velocity.z)
    if hv.length() > 10.5:
        hv = hv.normalized() * 10.5
        linear_velocity.x = hv.x
        linear_velocity.z = hv.z

    var player := get_tree().get_first_node_in_group("player")
    if not player or stun_timer > 0.0:
        return

    var to_player: Vector3 = player.global_position - global_position
    var dist: float = to_player.length()
    var flat_dir := Vector3(to_player.x, 0.0, to_player.z).normalized()
    var slow_mult: float = 0.45 if slow_timer > 0.0 else 1.0

    if freak_class == 1:
        if dist > 2.2 and dist < 4.2 and lunge_cd <= 0.0:
            apply_central_impulse(flat_dir * 11.0 * slow_mult + Vector3.UP * 2.2)
            lunge_cd = 2.4
    elif freak_class == 2:
        if dist > 3.2 and dist < 15.0 and orb_cd <= 0.0:
            _spawn_orb(player.global_position)
            orb_cd = 2.6
        if dist < 2.8:
            apply_central_force(-flat_dir * move_force * 0.8 * slow_mult)
        elif dist > 9.0 and dist < 22.0:
            apply_central_force(flat_dir * move_force * 0.6 * slow_mult)
    elif freak_class == 3:
        if dist > 2.6 and dist < 20.0:
            apply_central_force(flat_dir * move_force * slow_mult)
        if orb_cd <= 0.0 and dist > 2.5 and dist < 18.0:
            if boss_phase == 2:
                for ang in [-0.35, -0.175, 0.0, 0.175, 0.35]:
                    _spawn_orb(player.global_position, ang)
                orb_cd = 2.8
            else:
                _spawn_orb(player.global_position, -0.22)
                _spawn_orb(player.global_position, 0.0)
                _spawn_orb(player.global_position, 0.22)
                orb_cd = 3.2
        if dist > 2.5 and dist < 5.2 and lunge_cd <= 0.0:
            apply_central_impulse(flat_dir * (13.5 if boss_phase == 2 else 12.0) * slow_mult + Vector3.UP * 2.0)
            lunge_cd = 2.4 if boss_phase == 2 else 3.0
    else:
        if dist > 1.5 and dist < 22.0:
            apply_central_force(flat_dir * move_force * slow_mult)

    if dist < 1.9 and attack_cooldown <= 0.0 and player.has_method("take_damage"):
        player.take_damage(contact_damage)
        attack_cooldown = 1.15
        apply_central_impulse(-flat_dir * 5.0 + Vector3.UP * 1.5)