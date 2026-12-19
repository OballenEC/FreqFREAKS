extends Node3D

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
