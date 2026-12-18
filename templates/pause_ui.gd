extends CanvasLayer

var overlay: Control
var paused_game: bool = false
var show_help: bool = false

func _ready() -> void:
    layer = 50
    process_mode = Node.PROCESS_MODE_ALWAYS
    set_process(true)
    overlay = Control.new()
    overlay.name = "PauseOverlay"
    overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
    overlay.draw.connect(_draw_overlay)
    add_child(overlay)
    overlay.queue_redraw()

func _process(_delta: float) -> void:
    if paused_game or show_help:
        if overlay != null and is_instance_valid(overlay):
            overlay.queue_redraw()

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventKey and event.pressed and not event.echo:
        if event.keycode == KEY_H:
            show_help = not show_help
            if overlay != null:
                overlay.queue_redraw()
        elif event.keycode == KEY_ESCAPE or event.keycode == KEY_P:
            _toggle_pause()
        elif paused_game and event.keycode == KEY_R:
            _resume()
            get_tree().reload_current_scene()
        elif paused_game and event.keycode == KEY_M:
            _resume()
            get_tree().change_scene_to_file("res://main_menu.tscn")

func _toggle_pause() -> void:
    if not paused_game:
        if get_tree().get_first_node_in_group("player") == null:
            return
        paused_game = true
        get_tree().paused = true
    else:
        _resume()
    if overlay != null:
        overlay.queue_redraw()

func _resume() -> void:
    paused_game = false
    get_tree().paused = false
    if overlay != null:
        overlay.queue_redraw()

func _draw_panel(dx: float, dy: float, dw: float, dh: float, border: Color, title: String, subtitle: String, lines: Array, footer: String) -> void:
    overlay.draw_rect(Rect2(dx, dy, dw, dh), Color(0.015, 0.035, 0.055, 0.94), true)
    overlay.draw_rect(Rect2(dx, dy, dw, dh), border, false, 2.0)
    var font: Font = ThemeDB.fallback_font
    overlay.draw_string(font, Vector2(dx + 18.0, dy + 30.0), title, HORIZONTAL_ALIGNMENT_LEFT, -1.0, 18, border)
    overlay.draw_string(font, Vector2(dx + 18.0, dy + 52.0), subtitle, HORIZONTAL_ALIGNMENT_LEFT, dw - 36.0, 11, Color(0.6, 0.72, 0.76, 0.9))
    var y: float = dy + 84.0
    for ln in lines:
        var txt: String = str(ln)
        var col: Color = Color(0.85, 0.92, 0.96, 0.95)
        if txt.begins_with("##"):
            txt = txt.substr(2)
            col = Color(1.0, 0.72, 0.25, 1.0)
        overlay.draw_string(font, Vector2(dx + 22.0, y), txt, HORIZONTAL_ALIGNMENT_LEFT, dw - 44.0, 12, col)
        y += 19.0
    overlay.draw_string(font, Vector2(dx + 18.0, dy + dh - 18.0), footer, HORIZONTAL_ALIGNMENT_LEFT, dw - 36.0, 12, Color(0.25, 0.9, 1.0, 1.0))

func _draw_overlay() -> void:
    if overlay == null:
        return
    var w: float = overlay.size.x
    var h: float = overlay.size.y
    if w <= 10.0 or h <= 10.0:
        return

    if paused_game:
        overlay.draw_rect(Rect2(0.0, 0.0, w, h), Color(0.01, 0.02, 0.04, 0.72), true)
        var dw: float = minf(w - 120.0, 640.0)
        var dh: float = 420.0
        var dx: float = (w - dw) * 0.5
        var dy: float = (h - dh) * 0.5
        var lines: Array = [
            "##CONTROLES EN COMBATE",
            "WASD: Mover    |    Espacio: Saltar    |    Shift: Dash (i-frames)",
            "C: Bloquear / PARADA PERFECTA (0.35s)    |    J: Punetazo    |    K: Patada",
            "K en aire: CAIDA SISMICA    |    E: Pulso / Resonar / Inertia Bloom (MAREA)",
            "Q: SOBRECARGA / BERSERK (RESONANCIA 100%)    |    X: RESONANCE REMIX (50%+)",
            "F: Recoger / Lanzar objeto o Agarrar Freak aturdido",
            "1 / 2 / 3: Banda ROJA / VIOLETA / CIAN    |    Tab: Dossier    |    R: Reiniciar",
            "##TERMINOLOGIA",
            "INTEGRIDAD = vida  |  RESONANCIA = barra azul  |  SOBRECARGA = Berserk 6s",
            "THERMAL LOAD = sobrecalentamiento  |  STRUCTURAL INTEGRITY = colapso de arena",
            "MAREA: bloqueo amortigua y acumula INERCIA -> E = INERTIA BLOOM",
            "METRON: Parada Perfecta -> DEAD TIMING (siguiente J/K x2.4)"
        ]
        _draw_panel(dx, dy, dw, dh, Color(0.15, 0.9, 1.0, 1.0), "PAUSA TACTICA // FREQ//FREAKS", "BREAKPOINT - The Afterbeat Circuit", lines, "[Esc / P] Continuar   |   [R] Reiniciar fase   |   [M] Menu principal   |   [H] Ayuda")

    if show_help and not paused_game:
        var dw2: float = minf(w - 120.0, 660.0)
        var dh2: float = 380.0
        var dx2: float = (w - dw2) * 0.5
        var dy2: float = (h - dh2) * 0.5 - 20.0
        var lines2: Array = [
            "##CONTROLES",
            "WASD Mover | Espacio Saltar | Shift Dash | C Bloquear/Parada | J Punetazo | K Patada",
            "K en aire = CAIDA SISMICA | E Pulso/Resonar | Q Sobrecarga/Berserk | X Remix | F Objeto/Agarrar",
            "1/2/3 Banda (ROJA/Violeta/CIAN) | Tab Dossier (<- / ->) | R Reiniciar | P/Esc Pausa",
            "##BANDAS",
            "ROJA (1) IMPETU: +dano/empuje, quemadura, patada K = explosion ignea AoE",
            "VIOLETA (2) GRAVEDAD: +stun, pulso E atrae Freaks, +25% pulso",
            "CIAN (3) CINETICA: +alcance, J mas rapido, Dash Shift golpea/ralentiza",
            "##ESTRUCTURA / REMIX",
            "STRUCTURAL INTEGRITY baja con golpes/pulsos/Q; a 0% colapsa la arena.",
            "Derrota Freaks con su banda debil para subir REMIX; con 50%+ pulsa X."
        ]
        _draw_panel(dx2, dy2, dw2, dh2, Color(1.0, 0.72, 0.25, 1.0), "AYUDA RAPIDA // FREQ//FREAKS", "H: ocultar ayuda", lines2, "[H] Cerrar ayuda   |   [P/Esc] Pausa")