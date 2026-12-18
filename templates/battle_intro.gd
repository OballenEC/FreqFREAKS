extends Node3D

var cam: Camera3D
var ui: CanvasLayer
var banner: Label
var sfx: Node

var desired_pos: Vector3 = Vector3.ZERO
var desired_look: Vector3 = Vector3.ZERO
var desired_fov: float = 45.0
var cam_ready: bool = false

func _process(delta: float) -> void:
    if not cam_ready or cam == null or not is_instance_valid(cam):
        return
    var k: float = 1.0 - exp(-3.4 * delta)
    cam.global_position = cam.global_position.lerp(desired_pos, k)
    cam.fov = lerpf(cam.fov, desired_fov, k)
    if cam.global_position.distance_to(desired_look) > 0.1:
        cam.look_at(desired_look, Vector3.UP)

func start_intro(player_node: Node3D, gameplay_cam: Camera3D, title: String) -> void:
    await get_tree().process_frame
    if not is_inside_tree():
        return
    sfx = get_node_or_null("/root/Sfx")

    for f in get_tree().get_nodes_in_group("freaks"):
        var fn: Node3D = f as Node3D
        if fn != null:
            fn.set("intro_frozen", true)
        var rb: RigidBody3D = f as RigidBody3D
        if rb != null:
            rb.linear_velocity = Vector3.ZERO
            rb.angular_velocity = Vector3.ZERO

    var p_pos: Vector3 = player_node.global_position
    var freaks := get_tree().get_nodes_in_group("freaks")
    var f_center: Vector3 = p_pos + Vector3(0.0, 0.0, -4.0)
    if freaks.size() > 0:
        var sum := Vector3.ZERO
        var count: int = 0
        for f in freaks:
            var fn2: Node3D = f as Node3D
            if fn2 != null:
                sum += fn2.global_position
                count += 1
        if count > 0:
            f_center = sum / float(count)

    var sep: Vector3 = f_center - p_pos
    var flat_sep := Vector3(sep.x, 0.0, sep.z)
    if flat_sep.length() < 0.5:
        flat_sep = Vector3(0.0, 0.0, -1.0)
    var dir_pf: Vector3 = flat_sep.normalized()
    var right: Vector3 = Vector3.UP.cross(dir_pf).normalized()
    var mid: Vector3 = (p_pos + f_center) * 0.5 + Vector3.UP * 1.2

    cam = Camera3D.new()
    cam.fov = 48.0
    cam.near = 0.1
    cam.far = 200.0
    add_child.call_deferred(cam)
    cam_ready = true

    ui = CanvasLayer.new()
    add_child.call_deferred(ui)
    banner = Label.new()
    banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    banner.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    banner.anchor_left = 0.0
    banner.anchor_right = 1.0
    banner.anchor_top = 0.70
    banner.anchor_bottom = 0.90
    banner.add_theme_font_size_override("font_size", 34)
    banner.add_theme_constant_override("outline_size", 10)
    ui.add_child.call_deferred(banner)
    await get_tree().process_frame
    if not is_inside_tree() or cam == null or not is_instance_valid(cam):
        return

    desired_pos = p_pos + dir_pf * 5.0 - right * 2.6 + Vector3.UP * 2.6
    desired_look = p_pos + Vector3.UP * 1.0
    desired_fov = 50.0
    cam.global_position = desired_pos
    cam.look_at(desired_look, Vector3.UP)
    cam.current = true

    banner.text = "1/3  |  %s\nJUGADOR EN POSICION" % title
    banner.modulate = Color(1.0, 0.30, 0.40, 1.0)
    desired_pos = p_pos + dir_pf * 2.7 - right * 1.4 + Vector3.UP * 1.5
    desired_look = p_pos + Vector3.UP * 1.0
    desired_fov = 40.0
    if sfx:
        sfx.play("pulse_0", 0.85)
    await get_tree().create_timer(1.05).timeout
    if not is_inside_tree():
        return
    await get_tree().create_timer(0.45).timeout
    if not is_inside_tree():
        return

    banner.text = "2/3  |  FREAKS DETECTADOS"
    banner.modulate = Color(0.78, 0.30, 1.0, 1.0)
    desired_pos = f_center - dir_pf * 3.1 + right * 1.6 + Vector3.UP * 1.7
    desired_look = f_center + Vector3.UP * 0.8
    desired_fov = 44.0
    if sfx:
        sfx.play("pulse_1", 1.0)
    await get_tree().create_timer(1.05).timeout
    if not is_inside_tree():
        return
    await get_tree().create_timer(0.45).timeout
    if not is_inside_tree():
        return

    banner.text = "3/3  |  CHOQUE DE FRECUENCIAS!"
    banner.modulate = Color(0.20, 0.95, 1.0, 1.0)
    desired_pos = mid + right * 8.6 + Vector3.UP * 3.4
    desired_look = mid
    desired_fov = 52.0
    cam.fov = 52.0
    if sfx:
        sfx.play("boss", 1.05)
    await get_tree().create_timer(0.65).timeout
    if not is_inside_tree():
        return
    desired_pos = mid + right * 6.2 + Vector3.UP * 2.4
    desired_fov = 34.0
    await get_tree().create_timer(0.85).timeout
    if not is_inside_tree():
        return

    cam_ready = false
    if player_node != null and is_instance_valid(player_node):
        player_node.set("intro_active", false)
    if gameplay_cam != null and is_instance_valid(gameplay_cam):
        gameplay_cam.current = true
    else:
        cam.current = false
    for f in get_tree().get_nodes_in_group("freaks"):
        var fn3: Node3D = f as Node3D
        if fn3 != null:
            fn3.set("intro_frozen", false)

    banner.text = "PELEA!"
    banner.modulate = Color(1.0, 0.95, 0.25, 1.0)
    if sfx:
        sfx.play("overdrive", 1.1)

    await get_tree().create_timer(0.55).timeout
    if not is_inside_tree():
        return
    var fade := create_tween()
    fade.tween_property(banner, "modulate:a", 0.0, 0.35)
    fade.tween_callback(queue_free)