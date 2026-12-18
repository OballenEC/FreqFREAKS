extends Node3D

var t: float = 0.0
var cam: Camera3D
var started: bool = false
var rpg_label: Label
var prompt_label: Label

func _ready() -> void:
    cam = get_node_or_null("Camera3D")
    rpg_label = get_node_or_null("UI/RpgLabel")
    prompt_label = get_node_or_null("UI/Prompt")
    _refresh_ui()
    var sfx := get_node_or_null("/root/Sfx")
    if sfx:
        sfx.play("pulse_1", 0.8)
        if sfx.has_method("start_bgm"):
            sfx.call("start_bgm")
            sfx.call("set_bgm_intensity", 0.15, false)

func _refresh_ui() -> void:
    var rpg := get_node_or_null("/root/RPG")
    var cdb := get_node_or_null("/root/CharacterDB")
    var lv: int = 1
    var kills: int = 0
    if rpg:
        lv = int(rpg.get("level"))
        kills = int(rpg.get("kills"))
    var fname: String = "MAREA"
    var special: String = "INERTIA BLOOM"
    if cdb:
        var f: Dictionary = cdb.call("get_active")
        fname = str(f.get("name", "MAREA"))
        special = str(f.get("special", "INERTIA BLOOM"))
    if rpg_label:
        rpg_label.text = "RANGO ACTUAL: LV %d  |  BAJAS TOTALES: %d  |  LUCHADOR: %s (%s)\n[R] Reiniciar Rango   |   [M] Cambiar Luchador (MAREA / METRON)   |   [TAB en combate] Dossier" % [lv, kills, fname, special]
    if prompt_label:
        prompt_label.text = "FREQ//FREAKS - BREAKPOINT: THE AFTERBEAT CIRCUIT\nLuchador activo: %s (%s)\n\nENTER / ESPACIO / CLIC para entrar al circuito\nWASD Mover | Espacio Saltar | Shift Dash | C Bloquear/Parada | J Punetazo | K Patada (aire = Caida Sismica)\nE Pulso/Resonar | Q Sobrecarga/Berserk | X Resonance Remix | F Recoger/Lanzar/Agarrar\n1/2/3 Banda | Tab Dossier (<- / -> cambiar expediente) | R Reiniciar"

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventKey and event.pressed and not event.echo:
        if event.keycode == KEY_R:
            var rpg := get_node_or_null("/root/RPG")
            if rpg:
                rpg.call("reset_progress")
            var rs := get_node_or_null("/root/RunState")
            if rs:
                rs.call("clear")
            _refresh_ui()
            var sfx := get_node_or_null("/root/Sfx")
            if sfx:
                sfx.play("punch", 0.9)
            return
        if event.keycode == KEY_M:
            var cdb := get_node_or_null("/root/CharacterDB")
            if cdb:
                cdb.call("cycle_active")
            _refresh_ui()
            var sfx2 := get_node_or_null("/root/Sfx")
            if sfx2:
                sfx2.play("pulse_2", 1.1)
            return
    if started:
        return
    var go := false
    if event is InputEventKey and event.pressed and not event.echo:
        if event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER or event.keycode == KEY_SPACE or event.keycode == KEY_E:
            go = true
    elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
        go = true
    if go:
        started = true
        var rs2 := get_node_or_null("/root/RunState")
        if rs2:
            rs2.call("clear")
        var sfx3 := get_node_or_null("/root/Sfx")
        if sfx3:
            sfx3.play("resonate")
        await get_tree().create_timer(0.25).timeout
        get_tree().change_scene_to_file("res://camara_cero.tscn")

func _physics_process(delta: float) -> void:
    t += delta
    if cam:
        var radius: float = 11.5
        cam.position = Vector3(sin(t * 0.45) * radius, 5.5 + sin(t * 0.8) * 0.6, cos(t * 0.45) * radius)
        cam.look_at(Vector3(0.0, 1.2, 0.0), Vector3.UP)