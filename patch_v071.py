from pathlib import Path

root = Path(".")

# --- build_project.py: autoload PauseUI ---
bp = root / "build_project.py"
b_txt = bp.read_text(encoding="utf-8")
if 'PauseUI="*res://pause_ui.gd"' not in b_txt:
    if 'RunState="*res://run_state.gd"' in b_txt:
        b_txt = b_txt.replace(
            'RunState="*res://run_state.gd"',
            'RunState="*res://run_state.gd"\nPauseUI="*res://pause_ui.gd"'
        )
    elif 'CharacterDB="*res://character_db.gd"' in b_txt:
        b_txt = b_txt.replace(
            'CharacterDB="*res://character_db.gd"',
            'CharacterDB="*res://character_db.gd"\nPauseUI="*res://pause_ui.gd"'
        )
    else:
        b_txt = b_txt.replace(
            'RPG="*res://rpg.gd"',
            'RPG="*res://rpg.gd"\nPauseUI="*res://pause_ui.gd"'
        )
    bp.write_text(b_txt, encoding="utf-8")
    print("build_project.py: autoload PauseUI agregado.")

# --- telemetry.gd: compute_combat_grade + grade en JSON ---
tp = root / "templates" / "telemetry.gd"
t_txt = tp.read_text(encoding="utf-8")

if "func compute_combat_grade" not in t_txt:
    grade_func = '''func compute_combat_grade(result: String) -> Dictionary:
    var score: float = 50.0
    score += clampf(damage_dealt / maxf(1.0, damage_dealt + damage_taken) * 40.0, 0.0, 40.0)
    score += minf(20.0, float(max_combo) * 2.0)
    score += minf(15.0, float(overdrives) * 5.0)
    score += minf(12.0, float(resonations) * 3.0)
    if thermal_peak > 85.0:
        score -= 8.0
    if arena_min < 25.0:
        score -= 6.0
    if result == "victory":
        score += 15.0
    else:
        score -= 20.0
    score = clampf(score, 0.0, 130.0)
    var grade: String = "D"
    if score >= 110.0:
        grade = "S"
    elif score >= 90.0:
        grade = "A"
    elif score >= 70.0:
        grade = "B"
    elif score >= 50.0:
        grade = "C"
    return {"grade": grade, "score": snappedf(score, 0.1)}

'''
    idx = t_txt.find("func export_json")
    if idx != -1:
        t_txt = t_txt[:idx] + grade_func + t_txt[idx:]
    else:
        t_txt += "\n" + grade_func

if '"combat_grade"' not in t_txt:
    t_txt = t_txt.replace(
        '    var notes: Array = get_adaptive_advice()\n',
        '    var notes: Array = get_adaptive_advice()\n    var grade_info: Dictionary = compute_combat_grade(result)\n'
    )
    t_txt = t_txt.replace(
        '        "metrics": get_metrics_dict(),\n        "training_notes": notes',
        '        "metrics": get_metrics_dict(),\n        "combat_grade": grade_info.get("grade", "D"),\n        "combat_score": grade_info.get("score", 0.0),\n        "training_notes": notes'
    )

tp.write_text(t_txt, encoding="utf-8")

# --- hud_telemetry.gd: mostrar rango en Combat Lab + panel un poco mas alto ---
hp = root / "templates" / "hud_telemetry.gd"
h_txt = hp.read_text(encoding="utf-8")

h_txt = h_txt.replace("            var dh2: float = 380.0", "            var dh2: float = 410.0")

old_block = '''            var lv: int = 1
            var kills: int = 0
            if rpg != null:
                lv = int(rpg.get("level"))
                kills = int(rpg.get("kills"))
            var phase_s: String = str(player.get("phase_title"))
            var fighter_s: String = str(player.get("fighter_id")).to_upper()

            var col1_x: float = dx2 + 22.0
            var col2_x: float = dx2 + dw2 * 0.50
            var y: float = dy2 + 68.0'''

new_block = '''            var grade_info: Dictionary = {}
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
            var y: float = dy2 + 82.0'''

if old_block in h_txt:
    h_txt = h_txt.replace(old_block, new_block)

h_txt = h_txt.replace(
    'var prompt_txt: String = "[ENTER] Volver al Menu   |   [R] Repetir Fase" if is_victory else "[R] Reintentar ahora   |   Auto-reinicio en %.1fs" % maxf(0.0, float(player.get("defeat_restart_timer")))',
    'var prompt_txt: String = "[ENTER] Volver al Menu   |   [R] Repetir Fase   |   [H] Ayuda   |   [P/Esc] Pausa" if is_victory else "[R] Reintentar ahora   |   Auto-reinicio en %.1fs   |   [H] Ayuda" % maxf(0.0, float(player.get("defeat_restart_timer")))'
)

hp.write_text(h_txt, encoding="utf-8")
print("Patch v0.7.1 aplicado (PauseUI, Grade en Telemetry/HUD).")