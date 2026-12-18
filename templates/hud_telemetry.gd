extends Control

var time: float = 0.0
var player: Node = null
var char_db: Node = null

func _ready() -> void:
    mouse_filter = Control.MOUSE_FILTER_IGNORE
    set_process(true)

func _process(delta: float) -> void:
    time += delta
    if player == null or not is_instance_valid(player):
        player = get_tree().get_first_node_in_group("player")
    if char_db == null:
        char_db = get_node_or_null("/root/CharacterDB")
    queue_redraw()

func _draw() -> void:
    var w: float = size.x
    var h: float = size.y
    if w <= 10.0 or h <= 10.0:
        return
    var font: Font = ThemeDB.fallback_font
    var amber: Color = Color(1.0, 0.72, 0.25, 1.0)
    var cyan: Color = Color(0.15, 0.9, 1.0, 1.0)
    var red: Color = Color(1.0, 0.25, 0.35, 1.0)
    var violet: Color = Color(0.78, 0.35, 1.0, 1.0)
    var dim: Color = Color(0.55, 0.68, 0.72, 0.9)
    var panel: Color = Color(0.02, 0.04, 0.06, 0.78)

    # Panel derecho: Resonance Scanner
    var scan_w: float = 310.0
    var scan_h: float = 122.0
    var sx: float = w - scan_w - 22.0
    var sy: float = 24.0
    draw_rect(Rect2(sx, sy, scan_w, scan_h), panel, true)
    draw_rect(Rect2(sx, sy, scan_w, scan_h), Color(0.15, 0.9, 1.0, 0.55), false, 1.5)
    draw_string(font, Vector2(sx + 10.0, sy + 18.0), "RESONANCE SCANNER // FIRMA ACTIVA", HORIZONTAL_ALIGNMENT_LEFT, -1.0, 12, cyan)

    for gx in range(1, 5):
        var gx_x: float = sx + scan_w * (float(gx) / 5.0)
        draw_line(Vector2(gx_x, sy + 26.0), Vector2(gx_x, sy + scan_h - 28.0), Color(0.2, 0.35, 0.4, 0.35), 1.0)
    draw_line(Vector2(sx + 8.0, sy + 64.0), Vector2(sx + scan_w - 8.0, sy + 64.0), Color(0.2, 0.35, 0.4, 0.35), 1.0)

    var energy_n: float = 0.0
    var freq_id: int = 0
    var player_ok: bool = false
    var remix_charge: float = 0.0
    var remix_sig: int = 0
    if player != null and is_instance_valid(player):
        player_ok = true
        energy_n = clampf(float(player.get("energy")) / 100.0, 0.0, 1.0)
        freq_id = int(player.get("current_freq"))
        remix_charge = clampf(float(player.get("remix_charge")), 0.0, 100.0)
        remix_sig = int(player.get("remix_signature"))

    var wave_color: Color = red
    if freq_id == 1:
        wave_color = violet
    elif freq_id == 2:
        wave_color = cyan

    var base_f: float = 2.2 + float(freq_id) * 1.5 + energy_n * 3.0
    var points: PackedVector2Array = PackedVector2Array()
    var steps: int = 72
    for i in range(steps):
        var u: float = float(i) / float(steps - 1)
        var px: float = sx + 12.0 + u * (scan_w - 24.0)
        var phase: float = time * base_f * 2.0 + u * TAU * 2.0
        var amp: float = 11.0 + energy_n * 15.0
        var wave: float = sin(phase) * 0.65 + sin(phase * 2.0 + 0.7) * 0.35
        var py: float = sy + 64.0 + wave * amp
        points.append(Vector2(px, py))
    if points.size() >= 2:
        draw_polyline(points, wave_color, 2.2)

    var band_txt: String = "BANDA: ROJA // IMPETU"
    if freq_id == 1:
        band_txt = "BANDA: VIOLETA // GRAVEDAD"
    elif freq_id == 2:
        band_txt = "BANDA: CIAN // CINETICA"
    var bpm_dot: String = ">>" if fmod(time, 0.5) < 0.25 else "  "
    draw_string(font, Vector2(sx + 10.0, sy + scan_h - 28.0), "%s   RES:%d%%   %s 120BPM" % [band_txt, int(energy_n * 100.0), bpm_dot], HORIZONTAL_ALIGNMENT_LEFT, -1.0, 11, dim)

    var sig_names: Array[String] = ["STRIKER // ECO CINETICO", "BRUTE // ANCLA DE MASA", "RESONANTE // ORBES ARMONICOS"]
    var sig_txt: String = sig_names[clampi(remix_sig, 0, 2)]
    draw_string(font, Vector2(sx + 10.0, sy + scan_h - 10.0), "REMIX[X]: %d%%  %s" % [int(remix_charge), sig_txt], HORIZONTAL_ALIGNMENT_LEFT, -1.0, 11, amber)

    # Panel inferior izquierdo: THERMAL + STRUCTURAL
    var thermal: float = 0.0
    var arena_i: float = 100.0
    var overheated: bool = false
    var thermal_lock: float = 0.0
    if player_ok:
        thermal = clampf(float(player.get("thermal_load")), 0.0, 100.0)
        arena_i = clampf(float(player.get("arena_integrity")), 0.0, 100.0)
        overheated = bool(player.get("overheated"))
        thermal_lock = float(player.get("thermal_lock_timer"))

    var bx: float = 20.0
    var by: float = h - 78.0
    var bw: float = 350.0
    draw_rect(Rect2(bx, by, bw, 60.0), panel, true)
    draw_rect(Rect2(bx, by, bw, 60.0), Color(1.0, 0.72, 0.25, 0.5), false, 1.2)

    var th_col: Color = amber
    if thermal >= 85.0 or overheated:
        th_col = red
    var th_label: String = "THERMAL LOAD: %d%%" % int(thermal)
    if thermal_lock > 0.0:
        th_label += "  // SOBRECALENTADO %.1fs" % thermal_lock
    elif overheated:
        th_label += "  // DISIPANDO"
    draw_string(font, Vector2(bx + 10.0, by + 18.0), th_label, HORIZONTAL_ALIGNMENT_LEFT, -1.0, 12, th_col)
    _draw_seg_bar(bx + 10.0, by + 24.0, bw - 20.0, 10.0, thermal / 100.0, th_col)

    var ar_col: Color = cyan if arena_i > 40.0 else red
    draw_string(font, Vector2(bx + 10.0, by + 48.0), "STRUCTURAL INTEGRITY: %d%%" % int(arena_i), HORIZONTAL_ALIGNMENT_LEFT, -1.0, 12, ar_col)
    _draw_seg_bar(bx + 220.0, by + 38.0, bw - 230.0, 10.0, arena_i / 100.0, ar_col)

    # Dossier overlay
    var show_dossier: bool = false
    if player_ok:
        show_dossier = bool(player.get("show_dossier"))
    if show_dossier and char_db != null:
        var fid: String = "marea"
        if player_ok:
            var did: String = str(player.get("dossier_id"))
            if did != "":
                fid = did
            else:
                fid = str(player.get("fighter_id"))
        var f: Dictionary = char_db.call("get_fighter", fid)
        var playable: bool = bool(f.get("playable", false))
        var dw: float = 520.0
        var dh: float = 280.0
        var dx: float = (w - dw) * 0.5
        var dy: float = (h - dh) * 0.5 - 30.0
        draw_rect(Rect2(dx, dy, dw, dh), Color(0.02, 0.05, 0.07, 0.94), true)
        draw_rect(Rect2(dx, dy, dw, dh), Color(0.15, 0.9, 1.0, 0.85), false, 2.0)
        draw_string(font, Vector2(dx + 16.0, dy + 26.0), "CHARACTER DOSSIER // %s - %s" % [str(f.get("name", "")), str(f.get("alias", ""))], HORIZONTAL_ALIGNMENT_LEFT, -1.0, 15, cyan)
        var state_txt: String = "JUGABLE EN MVP" if playable else "ARCHIVO / NO JUGABLE EN MVP"
        var state_col: Color = amber if playable else dim
        draw_string(font, Vector2(dx + 16.0, dy + 48.0), state_txt + "   |   EMPATIA NARRATIVA: %s" % str(f.get("empathy", "0")), HORIZONTAL_ALIGNMENT_LEFT, -1.0, 11, state_col)
        draw_string(font, Vector2(dx + 16.0, dy + 78.0), "ESTILO: " + str(f.get("style", "")), HORIZONTAL_ALIGNMENT_LEFT, dw - 32.0, 11, dim)
        draw_string(font, Vector2(dx + 16.0, dy + 110.0), "ESPECIAL: " + str(f.get("special", "")), HORIZONTAL_ALIGNMENT_LEFT, dw - 32.0, 13, amber)
        draw_string(font, Vector2(dx + 16.0, dy + 134.0), str(f.get("special_desc", "")), HORIZONTAL_ALIGNMENT_LEFT, dw - 32.0, 11, dim)
        draw_string(font, Vector2(dx + 16.0, dy + 166.0), "PRINCIPIOS: " + str(f.get("physics", "")), HORIZONTAL_ALIGNMENT_LEFT, dw - 32.0, 11, dim)
        draw_string(font, Vector2(dx + 16.0, dy + 196.0), "MATERIALES: " + str(f.get("materials", "")), HORIZONTAL_ALIGNMENT_LEFT, dw - 32.0, 11, dim)
        var st: Dictionary = f.get("stats", {})
        var stats_txt: String = "STATS -> VEL:%s ALC:%s DEF:%s POT:%s" % [str(st.get("velocidad", "-")), str(st.get("alcance", "-")), str(st.get("defensa", "-")), str(st.get("potencia", "-"))]
        draw_string(font, Vector2(dx + 16.0, dy + 228.0), stats_txt, HORIZONTAL_ALIGNMENT_LEFT, dw - 32.0, 12, cyan)
        draw_string(font, Vector2(dx + 16.0, dy + 256.0), "[TAB] Cerrar  |  [<- / ->] Cambiar Expediente  |  [X] Resonance Remix  |  [C] Bloquear", HORIZONTAL_ALIGNMENT_LEFT, -1.0, 11, dim)

    # Combat Lab / Post-match overlay
    if player_ok:
        var is_dead: bool = bool(player.get("dead"))
        var is_victory: bool = bool(player.get("victory"))
        if is_dead or is_victory:
            var tel := get_node_or_null("/root/Telemetry")
            var rpg := get_node_or_null("/root/RPG")
            var dw2: float = minf(w - 120.0, 760.0)
            var dh2: float = 410.0
            var dx2: float = (w - dw2) * 0.5
            var dy2: float = (h - dh2) * 0.5 - 20.0
            draw_rect(Rect2(dx2, dy2, dw2, dh2), Color(0.015, 0.035, 0.055, 0.95), true)
            var border_col: Color = cyan if is_victory else red
            draw_rect(Rect2(dx2, dy2, dw2, dh2), border_col, false, 2.5)
            var title_txt: String = "COMBAT LAB // POST-MATCH ANALYSIS" if is_victory else "SIGNAL LOST // POST-MATCH DIAGNOSTIC"
            draw_string(font, Vector2(dx2 + 20.0, dy2 + 32.0), title_txt, HORIZONTAL_ALIGNMENT_LEFT, -1.0, 18, border_col)

            var m: Dictionary = {}
            var notes: Array = []
            if tel != null:
                m = tel.call("get_metrics_dict")
                notes = tel.call("get_adaptive_advice")
            var grade_info: Dictionary = {}
            if tel != null:
                grade_info = tel.call("compute_combat_grade", "victory" if is_victory else "defeat")
            var grade_s: String = str(grade_info.get("grade", "D"))
            var grade_score: float = float(grade_info.get("score", 0.0))
            var lv: int = 1
            var kills: int = 0
            if rpg != null:
                lv = int(rpg.get("level"))
                kills = int(rpg.get("kills"))
            var phase_s: String = str(player.get("phase_title"))
            var fighter_s: String = str(player.get("fighter_id")).to_upper()

            var col1_x: float = dx2 + 22.0
            var col2_x: float = dx2 + dw2 * 0.50
            var grade_col: Color = Color(1.0, 0.85, 0.25, 1.0) if (grade_s == "S" or grade_s == "A") else (cyan if grade_s == "B" else red)
            draw_string(font, Vector2(col1_x, dy2 + 56.0), "RANGO DE COMBATE: %s  (%.0f pts)" % [grade_s, grade_score], HORIZONTAL_ALIGNMENT_LEFT, -1.0, 14, grade_col)
            var y: float = dy2 + 82.0
            draw_string(font, Vector2(col1_x, y), "FASE: %s" % phase_s, HORIZONTAL_ALIGNMENT_LEFT, dw2 * 0.45, 12, dim)
            y += 22.0
            draw_string(font, Vector2(col1_x, y), "LUCHADOR: %s   |   RANGO: LV %d   |   BAJAS: %d" % [fighter_s, lv, kills], HORIZONTAL_ALIGNMENT_LEFT, dw2 - 40.0, 12, amber)
            y += 26.0
            draw_string(font, Vector2(col1_x, y), "DURACION: %.1fs" % float(m.get("duration_seconds", 0.0)), HORIZONTAL_ALIGNMENT_LEFT, -1.0, 12, dim)
            draw_string(font, Vector2(col2_x, y), "DANO INFLIGIDO: %.0f" % float(m.get("damage_dealt", 0.0)), HORIZONTAL_ALIGNMENT_LEFT, -1.0, 12, cyan)
            y += 20.0
            draw_string(font, Vector2(col1_x, y), "DANO RECIBIDO: %.0f" % float(m.get("damage_taken", 0.0)), HORIZONTAL_ALIGNMENT_LEFT, -1.0, 12, red)
            draw_string(font, Vector2(col2_x, y), "COMBO MAX: x%d" % int(m.get("max_combo", 0)), HORIZONTAL_ALIGNMENT_LEFT, -1.0, 12, amber)
            y += 20.0
            draw_string(font, Vector2(col1_x, y), "PULSOS: %d   RESONANCIAS: %d" % [int(m.get("pulses", 0)), int(m.get("resonations", 0))], HORIZONTAL_ALIGNMENT_LEFT, -1.0, 12, dim)
            draw_string(font, Vector2(col2_x, y), "SOBRECARGAS: %d   DASHES: %d" % [int(m.get("overdrives", 0)), int(m.get("dashes", 0))], HORIZONTAL_ALIGNMENT_LEFT, -1.0, 12, dim)
            y += 20.0
            draw_string(font, Vector2(col1_x, y), "PICO TERMICO: %.0f%%" % float(m.get("thermal_peak", 0.0)), HORIZONTAL_ALIGNMENT_LEFT, -1.0, 12, amber)
            draw_string(font, Vector2(col2_x, y), "ESTRUCTURA MIN: %.0f%%" % float(m.get("arena_integrity_min", 100.0)), HORIZONTAL_ALIGNMENT_LEFT, -1.0, 12, cyan)
            y += 28.0
            draw_line(Vector2(dx2 + 18.0, y), Vector2(dx2 + dw2 - 18.0, y), Color(0.25, 0.45, 0.5, 0.6), 1.2)
            y += 22.0
            draw_string(font, Vector2(col1_x, y), "ADAPTIVE TRAINING // DETERMINISTIC NOTES", HORIZONTAL_ALIGNMENT_LEFT, -1.0, 13, violet)
            y += 20.0
            var max_notes: int = mini(notes.size(), 4)
            for i in range(max_notes):
                draw_string(font, Vector2(col1_x + 8.0, y), "- " + str(notes[i]), HORIZONTAL_ALIGNMENT_LEFT, dw2 - 60.0, 12, dim)
                y += 19.0
            y += 8.0
            draw_string(font, Vector2(col1_x, y), "JSON v1: user://combat_telemetry_v1.json", HORIZONTAL_ALIGNMENT_LEFT, -1.0, 11, cyan)
            y += 22.0
            var prompt_txt: String = "[ENTER] Volver al Menu   |   [R] Repetir Fase   |   [H] Ayuda   |   [P/Esc] Pausa" if is_victory else "[R] Reintentar ahora   |   Auto-reinicio en %.1fs   |   [H] Ayuda" % maxf(0.0, float(player.get("defeat_restart_timer")))
            draw_string(font, Vector2(col1_x, y), prompt_txt, HORIZONTAL_ALIGNMENT_LEFT, -1.0, 13, amber)

func _draw_seg_bar(x: float, y: float, width: float, height: float, ratio: float, col: Color) -> void:
    var segs: int = 24
    var gap: float = 2.0
    var seg_w: float = (width - gap * float(segs - 1)) / float(segs)
    var active_n: int = int(round(clampf(ratio, 0.0, 1.0) * float(segs)))
    for i in range(segs):
        var rx: float = x + float(i) * (seg_w + gap)
        var c: Color = col if i < active_n else Color(0.18, 0.22, 0.25, 0.8)
        draw_rect(Rect2(rx, y, seg_w, height), c, true)