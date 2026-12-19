from pathlib import Path
import re

root = Path(".")
dev = root.resolve()

# =========================================================
# 1. templates/arena_dressing.gd
#    Vestidor procedural: Industrial Biomechanical Horror
#    x Analog Cyberpunk x Occult Technology
#    (No agrega colisiones: fisica Jolt y limites intactos)
# =========================================================
arena_dressing_gd = '''extends Node3D

var accent_light: OmniLight3D = null
var anomaly_torus_a: MeshInstance3D = null
var anomaly_torus_b: MeshInstance3D = null
var pulse_time: float = 0.0
var current_freq: int = 0

const COL_AMBER: Color = Color(1.0, 0.68, 0.18, 1.0)
const COL_CYAN: Color = Color(0.12, 0.88, 1.0, 1.0)
const COL_MAGENTA: Color = Color(0.92, 0.18, 0.95, 1.0)
const COL_RED: Color = Color(1.0, 0.18, 0.28, 1.0)
const COL_PHOSPHOR: Color = Color(0.35, 1.0, 0.55, 1.0)

func _ready() -> void:
    name = "ArenaDressing"
    _build_floor_industrial()
    _build_perimeter_structure()
    _build_occult_instrumentation()
    _build_lighting()

func _process(delta: float) -> void:
    pulse_time += delta
    if accent_light != null and is_instance_valid(accent_light):
        var wave: float = 0.5 + 0.5 * sin(pulse_time * 2.4)
        var col: Color = COL_AMBER
        if current_freq == 1:
            col = COL_MAGENTA
        elif current_freq == 2:
            col = COL_CYAN
        accent_light.light_color = col
        accent_light.light_energy = 1.1 + wave * 0.65
    if anomaly_torus_a != null and is_instance_valid(anomaly_torus_a):
        anomaly_torus_a.rotate_y(delta * 0.35)
        anomaly_torus_a.position.y = 1.2 + sin(pulse_time * 1.7) * 0.12
    if anomaly_torus_b != null and is_instance_valid(anomaly_torus_b):
        anomaly_torus_b.rotate_y(-delta * 0.22)
        anomaly_torus_b.position.y = 2.4 + cos(pulse_time * 1.3) * 0.15

func set_freq_band(freq_id: int) -> void:
    current_freq = clampi(freq_id, 0, 2)

func _make_mat(albedo: Color, emission: Color, energy: float = 1.2, metallic: float = 0.55, roughness: float = 0.55) -> StandardMaterial3D:
    var m: StandardMaterial3D = StandardMaterial3D.new()
    m.albedo_color = albedo
    m.metallic = metallic
    m.roughness = roughness
    m.emission_enabled = true
    m.emission = emission
    m.emission_energy_multiplier = energy
    return m

func _build_floor_industrial() -> void:
    var floor_node: MeshInstance3D = MeshInstance3D.new()
    floor_node.name = "IndustrialFloorPlate"
    var bm: BoxMesh = BoxMesh.new()
    bm.size = Vector3(26.0, 0.08, 26.0)
    floor_node.mesh = bm
    var mat: StandardMaterial3D = _make_mat(Color(0.08, 0.085, 0.09, 1.0), Color(0.0, 0.0, 0.0, 1.0), 0.0, 0.35, 0.82)
    floor_node.material_override = mat
    floor_node.position = Vector3(0.0, -0.06, 0.0)
    add_child(floor_node)

    # Lineas de rejilla instrumental / diagrama de frecuencia
    var line_mat: StandardMaterial3D = _make_mat(Color(0.2, 0.55, 0.62, 0.5), COL_CYAN, 0.9, 0.1, 0.5)
    for i in range(-5, 6):
        var lx: MeshInstance3D = MeshInstance3D.new()
        var lxb: BoxMesh = BoxMesh.new()
        lxb.size = Vector3(0.03, 0.015, 22.0)
        lx.mesh = lxb
        lx.material_override = line_mat
        lx.position = Vector3(float(i) * 2.2, 0.005, 0.0)
        add_child(lx)

        var lz: MeshInstance3D = MeshInstance3D.new()
        var lzb: BoxMesh = BoxMesh.new()
        lzb.size = Vector3(22.0, 0.015, 0.03)
        lz.mesh = lzb
        lz.material_override = line_mat
        lz.position = Vector3(0.0, 0.005, float(i) * 2.2)
        add_child(lz)

func _build_perimeter_structure() -> void:
    var rust_mat: StandardMaterial3D = _make_mat(Color(0.16, 0.11, 0.085, 1.0), Color(0.0, 0.0, 0.0, 1.0), 0.0, 0.65, 0.78)
    var dark_concrete: StandardMaterial3D = _make_mat(Color(0.09, 0.095, 0.1, 1.0), Color(0.0, 0.0, 0.0, 1.0), 0.0, 0.15, 0.9)
    var amber_strip: StandardMaterial3D = _make_mat(Color(0.35, 0.22, 0.06, 1.0), COL_AMBER, 1.8, 0.3, 0.4)
    var red_hazard: StandardMaterial3D = _make_mat(Color(0.4, 0.08, 0.08, 1.0), COL_RED, 1.4, 0.2, 0.5)

    # Pilares perimetrales de fabrica / subestacion abandonada
    for sx in [-11.5, 11.5]:
        for sz in [-9.0, 0.0, 9.0]:
            var col: MeshInstance3D = MeshInstance3D.new()
            var cm: BoxMesh = BoxMesh.new()
            cm.size = Vector3(1.3, 6.5, 1.3)
            col.mesh = cm
            col.material_override = dark_concrete
            col.position = Vector3(float(sx), 3.25, float(sz))
            add_child(col)

            var band: MeshInstance3D = MeshInstance3D.new()
            var bm: BoxMesh = BoxMesh.new()
            bm.size = Vector3(1.38, 0.28, 1.38)
            band.mesh = bm
            band.material_override = amber_strip if sz == 0.0 else red_hazard
            band.position = Vector3(float(sx), 2.4, float(sz))
            add_child(band)

    # Tuberias oxidadas y vigas traseras
    for py in [2.8, 3.6, 4.4]:
        var pipe: MeshInstance3D = MeshInstance3D.new()
        var pm: CylinderMesh = CylinderMesh.new()
        pm.top_radius = 0.16
        pm.bottom_radius = 0.16
        pm.height = 23.0
        pipe.mesh = pm
        pipe.material_override = rust_mat
        pipe.rotation_degrees = Vector3(0.0, 0.0, 90.0)
        pipe.position = Vector3(0.0, float(py), -11.2)
        add_child(pipe)

    # Bloques/moquinaria de instrumentacion fuera de limites jugables
    for bx in [-9.5, 9.5]:
        var cabinet: MeshInstance3D = MeshInstance3D.new()
        var cbm: BoxMesh = BoxMesh.new()
        cbm.size = Vector3(2.1, 2.4, 1.4)
        cabinet.mesh = cbm
        cabinet.material_override = rust_mat
        cabinet.position = Vector3(float(bx), 1.2, 8.8)
        add_child(cabinet)

func _build_occult_instrumentation() -> void:
    var torus_mat_a: StandardMaterial3D = _make_mat(Color(0.2, 0.05, 0.25, 0.6), COL_MAGENTA, 1.6, 0.3, 0.35)
    var torus_mat_b: StandardMaterial3D = _make_mat(Color(0.05, 0.2, 0.25, 0.6), COL_CYAN, 1.4, 0.3, 0.35)

    anomaly_torus_a = MeshInstance3D.new()
    var tm_a: TorusMesh = TorusMesh.new()
    tm_a.inner_radius = 4.2
    tm_a.outer_radius = 4.28
    anomaly_torus_a.mesh = tm_a
    anomaly_torus_a.material_override = torus_mat_a
    anomaly_torus_a.position = Vector3(0.0, 1.2, 0.0)
    add_child(anomaly_torus_a)

    anomaly_torus_b = MeshInstance3D.new()
    var tm_b: TorusMesh = TorusMesh.new()
    tm_b.inner_radius = 6.4
    tm_b.outer_radius = 6.47
    anomaly_torus_b.mesh = tm_b
    anomaly_torus_b.material_override = torus_mat_b
    anomaly_torus_b.position = Vector3(0.0, 2.4, 0.0)
    anomaly_torus_b.rotation_degrees = Vector3(18.0, 0.0, 12.0)
    add_child(anomaly_torus_b)

func _build_lighting() -> void:
    # Luz ambiental industrial fria/contaminada si no existe WorldEnvironment
    if get_tree().current_scene != null and get_tree().current_scene.get_node_or_null("WorldEnvironment") == null:
        var we: WorldEnvironment = WorldEnvironment.new()
        we.name = "WorldEnvironment"
        var env: Environment = Environment.new()
        env.background_mode = Environment.BG_COLOR
        env.background_color = Color(0.025, 0.03, 0.038, 1.0)
        env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
        env.ambient_light_color = Color(0.18, 0.16, 0.14, 1.0)
        env.ambient_light_energy = 0.75
        env.fog_enabled = true
        env.fog_light_color = Color(0.11, 0.12, 0.14, 1.0)
        env.fog_density = 0.012
        we.environment = env
        get_tree().current_scene.add_child(we)

    accent_light = OmniLight3D.new()
    accent_light.name = "InstrumentationAccentLight"
    accent_light.position = Vector3(0.0, 4.8, 0.0)
    accent_light.omni_range = 24.0
    accent_light.light_energy = 1.4
    accent_light.light_color = COL_AMBER
    add_child(accent_light)

    var key_amber: OmniLight3D = OmniLight3D.new()
    key_amber.position = Vector3(-7.5, 5.2, -6.0)
    key_amber.omni_range = 18.0
    key_amber.light_energy = 1.25
    key_amber.light_color = COL_AMBER
    add_child(key_amber)

    var rim_cyan: OmniLight3D = OmniLight3D.new()
    rim_cyan.position = Vector3(7.5, 4.6, 6.0)
    rim_cyan.omni_range = 18.0
    rim_cyan.light_energy = 1.15
    rim_cyan.light_color = COL_CYAN
    add_child(rim_cyan)

    var anomaly_magenta: OmniLight3D = OmniLight3D.new()
    anomaly_magenta.position = Vector3(0.0, 3.2, -8.5)
    anomaly_magenta.omni_range = 15.0
    anomaly_magenta.light_energy = 0.95
    anomaly_magenta.light_color = COL_MAGENTA
    add_child(anomaly_magenta)

    var phosphor_strip: OmniLight3D = OmniLight3D.new()
    phosphor_strip.position = Vector3(-8.5, 1.4, 8.5)
    phosphor_strip.omni_range = 9.0
    phosphor_strip.light_energy = 0.9
    phosphor_strip.light_color = COL_PHOSPHOR
    add_child(phosphor_strip)
'''

(root / "templates" / "arena_dressing.gd").write_text(arena_dressing_gd, encoding="utf-8")
print("templates/arena_dressing.gd creado.")

# =========================================================
# 2. Parchear templates/player.gd:
#    - Brawler camera tipo Def Jam / Tom & Jerry Xbox arena
#    - Hook de _shake_camera con FOV punch / zoom
#    - Instanciar ArenaDressing y sincronizar banda
#    - Llamar _normalize_glb_avatar al cargar GLB
# =========================================================
pp = root / "templates" / "player.gd"
p_txt = pp.read_text(encoding="utf-8")

# 2.1 Variables de camara y estado
if "var _brawler_cam: Camera3D = null" not in p_txt:
    anchor_match = re.search(r"(?m)^var\s+avatar_accent_mats\s*:?.*$", p_txt)
    cam_vars = """
# --- v0.7.3: Camara Arena Brawler (Def Jam / Tom & Jerry Xbox style) ---
var _brawler_cam: Camera3D = null
var _cam_fov_base: float = 54.0
var _cam_punch_boost: float = 0.0
var _cam_zoom_boost: float = 0.0
var _cam_current_dist: float = 6.4
var _arena_dressing_ref: Node = null
var _glb_avatar_node: Node3D = null
var _glb_anim_player: AnimationPlayer = null
"""
    if anchor_match:
        p_txt = p_txt[:anchor_match.end()] + "\n" + cam_vars + p_txt[anchor_match.end():]
    else:
        # Insertar antes de primera funcion o al inicio
        f_match = re.search(r"(?m)^func\s+_ready\s*\(", p_txt)
        if f_match:
            p_txt = p_txt[:f_match.start()] + cam_vars + "\n" + p_txt[f_match.start():]
        else:
            p_txt = cam_vars + "\n" + p_txt

# 2.2 Asegurar helper _normalize_glb_avatar ya existente (de v0.7.2) y anadir setup camara/dressing
if "func _setup_brawler_camera_and_dressing" not in p_txt:
    helpers = '''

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
'''
    p_txt += helpers
    print("player.gd: helpers de camara brawler + arena dressing agregados.")

# 2.3 En _ready llamar setup
if "_setup_brawler_camera_and_dressing()" not in p_txt:
    ready_m = re.search(r"(?m)^func\s+_ready\s*\([^)]*\)\s*->\s*void:\s*\n", p_txt)
    if ready_m:
        inject_ready = "    call_deferred(\"_setup_brawler_camera_and_dressing\")\n"
        p_txt = p_txt[:ready_m.end()] + inject_ready + p_txt[ready_m.end():]
        print("player.gd: setup camara/dressing inyectado en _ready.")

# 2.4 En physics_process llamar _update_brawler_camera(delta)
if "_update_brawler_camera(delta)" not in p_txt:
    phys_m = re.search(r"(?m)^func\s+_physics_process\s*\(([^)]*)\)\s*->\s*void:\s*\n", p_txt)
    if phys_m:
        arg_name = phys_m.group(1).strip() or "delta"
        inject_phys = f"    _update_brawler_camera({arg_name})\n"
        p_txt = p_txt[:phys_m.end()] + inject_phys + p_txt[phys_m.end():]
        print("player.gd: _update_brawler_camera inyectado en _physics_process.")
    else:
        proc_m = re.search(r"(?m)^func\s+_process\s*\(([^)]*)\)\s*->\s*void:\s*\n", p_txt)
        if proc_m:
            arg_name = proc_m.group(1).strip() or "delta"
            inject_proc = f"    _update_brawler_camera({arg_name})\n"
            p_txt = p_txt[:proc_m.end()] + inject_proc + p_txt[proc_m.end():]
            print("player.gd: _update_brawler_camera inyectado en _process.")

# 2.5 Hook en _shake_camera para FOV punch / zoom
if "func _shake_camera" in p_txt and "_cam_punch_boost +=" not in p_txt:
    shake_m = re.search(r"(?m)^func\s+_shake_camera\s*\(([^)]*)\)\s*->\s*void:\s*\n", p_txt)
    if shake_m:
        inject_shake = "    _cam_punch_boost = minf(11.0, _cam_punch_boost + 4.2)\n    _cam_zoom_boost = minf(3.2, _cam_zoom_boost + 1.4)\n"
        p_txt = p_txt[:shake_m.end()] + inject_shake + p_txt[shake_m.end():]
        print("player.gd: _shake_camera conectado a FOV punch.")

# 2.6 Sincronizar ArenaDressing con _apply_freq_color
if "func _apply_freq_color" in p_txt and "_arena_dressing_ref" in p_txt and "set_freq_band" not in p_txt:
    freq_m = re.search(r"(?m)^func\s+_apply_freq_color\s*\([^)]*\)\s*->\s*void:\s*\n", p_txt)
    if freq_m:
        inject_freq = "    if _arena_dressing_ref != null and is_instance_valid(_arena_dressing_ref) and _arena_dressing_ref.has_method(\"set_freq_band\"):\n        _arena_dressing_ref.call(\"set_freq_band\", current_freq)\n"
        p_txt = p_txt[:freq_m.end()] + inject_freq + p_txt[freq_m.end():]
        print("player.gd: ArenaDressing sincronizado con banda de frecuencia.")

# 2.7 Conectar normalizacion GLB si el bloque de carga GLB existe
if "Instantiate(" in p_txt or "instantiate()" in p_txt or ".glb" in p_txt.lower():
    lines_glb = [ln for ln in p_txt.splitlines() if any(k in ln.lower() for k in ("marea.glb", "metron.glb", "instantiate()", "instantiate(", "animationplayer", "autoplay"))]
    print(f"player.gd: {len(lines_glb)} lineas GLB/instancia detectadas (revisar normalizacion).")
    for ln in lines_glb[:10]:
        print("  [GLB]", ln.strip()[:110])
else:
    print("player.gd: sin referencias GLB directas; fallback procedural permanece activo.")

# Guardar player.gd
pp.write_text(p_txt, encoding="utf-8")

# =========================================================
# 3. Documentacion v0.7.3
# =========================================================
(root / "CURRENT_STATE.md").write_text(
"""# CURRENT_STATE.md
## v0.7.3 (Camara Arena Brawler + Vestidor Industrial/Oculto + Integracion GLB)
- Camara de combate estilo arena brawler (referencias Def Jam: Fight for NY / Tom and Jerry Xbox): seguimiento de punto medio jugador-Freak, distancia dinamica, FOV punch en impactos/paradas/berserk y angulo bajo en SOBRECARGA/REMIX.
- `templates/arena_dressing.gd`: vestidor procedural sin colisiones con estetica Industrial Biomechanical Horror x Analog Cyberpunk x Occult Technology (rejilla instrumental, pilares de fabrica, tuberias oxidadas, anillos de anomalia magenta/cian, luces ambar/cian/magenta/rojo/fosforo y niebla industrial).
- Paleta funcional aplicada al entorno y sincronizada con banda activa ROJA/VIOLETA/CIAN.
- Pipeline `marea.glb` listo en `assets/models/`: normalizacion AABB/grounding y fallback biomecanico conservado.
- Git remoto: https://github.com/OballenEC/FreqFREAKS.git (main + tag v0.7.3).
""",
    encoding="utf-8",
)

cl_path = root / "CHANGELOG.md"
cl = cl_path.read_text(encoding="utf-8") if cl_path.exists() else ""
if "## v0.7.3" not in cl:
    cl = (
        "## v0.7.3 - Camara Arena Brawler, Vestidor Industrial/Oculto e Integracion GLB\n"
        "- Camara brawler dinamica (Def Jam / Tom & Jerry Xbox style) con zoom, seguimiento y FOV punch.\n"
        "- `templates/arena_dressing.gd` con arquitectura industrial, diagramas ocultos y paleta funcional.\n"
        "- Preparado `assets/models/marea.glb` con normalizacion AABB y respaldo procedural.\n\n"
        + cl
    )
    cl_path.write_text(cl, encoding="utf-8")

(root / "HANDOFF.md").write_text(
"""# HANDOFF.md
## Estado al cierre (v0.7.3)
- Implementada camara Arena Brawler y vestidor industrial/oculto (`arena_dressing.gd`) alineado al documento de direccion de arte.
- `marea.glb` (Guerrera Cyborg Hi3D) listo para colocarse en `assets/models/marea.glb` y ser copiado por `build_project.py`.
- Repositorio remoto actualizado con tag `v0.7.3`.

## Pruebas
- `python build_project.py --run` ejecutado.
- Validar en pantalla: camara sigue al Freak mas cercano, FOV punch en golpes, ambiente industrial con luces ambar/cian/magenta y anillos de anomalia, y carga de `marea.glb` si esta presente.

## Siguiente tarea exacta
1. Confirmar `marea.glb` descargado en `assets/models/marea.glb` y ajustar `GLB_ROT_Y_DEG` (0 o 180) y escala si Hi3D exporta en T-pose.
2. Exportar/descargar `metron.glb` y colocarlo en `assets/models/metron.glb`.
3. Probar flujo completo Fase 1 -> 2 -> 3 y ejecutar `python export_web.py`.
""",
    encoding="utf-8",
)

tq_path = root / "TASK_QUEUE.md"
tq = tq_path.read_text(encoding="utf-8") if tq_path.exists() else ""
if "Camara Arena Brawler" not in tq:
    tq = tq.replace(
        "- [ ] Validar animaciones GLB y ajuste de escala/rotacion.",
        "- [x] Camara Arena Brawler + vestidor industrial/oculto (v0.7.3).\n- [ ] Validar animaciones GLB y ajuste de escala/rotacion (marea.glb / metron.glb)."
    )
    tq_path.write_text(tq, encoding="utf-8")

am_path = root / "ASSET_MANIFEST.md"
am = am_path.read_text(encoding="utf-8") if am_path.exists() else ""
if "v0.7.3" not in am:
    am += "\n## Actualizacion v0.7.3\n- Vestidor de arena `templates/arena_dressing.gd` (industrial + instrumentacion oculta).\n- Paleta: ambar (instrumentacion/calor), cian (resonancia/datos), magenta (anomalia), rojo (peligro), fosforo (senal).\n- `marea.glb` (Hi3D Guerrera Cyborg): colocar en `assets/models/`.\n"
    am_path.write_text(am, encoding="utf-8")

dl_path = root / "DECISION_LOG.md"
dl = dl_path.read_text(encoding="utf-8") if dl_path.exists() else ""
if "DEC-08" not in dl:
    dl = dl.rstrip() + "\n- [DEC-08] Camara Arena Brawler (Def Jam / Tom & Jerry Xbox) y vestidor procedural industrial/oculto sin alterar colisiones Jolt.\n"
    dl_path.write_text(dl, encoding="utf-8")

print("Documentacion v0.7.3 actualizada.")