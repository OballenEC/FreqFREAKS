extends Node

var schema_version: String = "1.0"
var combat_active: bool = false
var phase_name: String = ""
var fighter_id: String = "marea"
var elapsed: float = 0.0
var damage_dealt: float = 0.0
var damage_taken: float = 0.0
var pulses: int = 0
var overdrives: int = 0
var dashes: int = 0
var resonations: int = 0
var kills: int = 0
var max_combo: int = 0
var thermal_peak: float = 0.0
var arena_min: float = 100.0
var last_export_path: String = ""

func reset_combat(phase: String, fighter: String) -> void:
    combat_active = true
    phase_name = phase
    fighter_id = fighter
    elapsed = 0.0
    damage_dealt = 0.0
    damage_taken = 0.0
    pulses = 0
    overdrives = 0
    dashes = 0
    resonations = 0
    kills = 0
    max_combo = 0
    thermal_peak = 0.0
    arena_min = 100.0
    last_export_path = ""

func tick(delta: float) -> void:
    if combat_active:
        elapsed += delta

func add_damage_dealt(v: float) -> void:
    damage_dealt += maxf(0.0, v)

func add_damage_taken(v: float) -> void:
    damage_taken += maxf(0.0, v)

func add_action(kind: String) -> void:
    if kind == "pulse":
        pulses += 1
    elif kind == "overdrive":
        overdrives += 1
    elif kind == "dash":
        dashes += 1
    elif kind == "resonate":
        resonations += 1

func update_combo(c: int) -> void:
    if c > max_combo:
        max_combo = c

func update_thermal(t: float) -> void:
    if t > thermal_peak:
        thermal_peak = t

func update_arena(a: float) -> void:
    if a < arena_min:
        arena_min = a

func add_kill() -> void:
    kills += 1

func get_metrics_dict() -> Dictionary:
    return {
        "duration_seconds": snappedf(elapsed, 0.01),
        "damage_dealt": snappedf(damage_dealt, 0.1),
        "damage_taken": snappedf(damage_taken, 0.1),
        "pulses": pulses,
        "overdrives": overdrives,
        "dashes": dashes,
        "resonations": resonations,
        "kills": kills,
        "max_combo": max_combo,
        "thermal_peak": snappedf(thermal_peak, 0.1),
        "arena_integrity_min": snappedf(arena_min, 0.1)
    }

func get_adaptive_advice() -> Array:
    var notes: Array = []
    if thermal_peak >= 85.0:
        notes.append("THERMAL: Sobrecarga alta; alterna Dash/J para disipar antes de Q/E.")
    elif thermal_peak < 25.0:
        notes.append("THERMAL: Margen amplio; puedes encadenar E/Q con seguridad.")
    if overdrives == 0:
        notes.append("RESONANCIA: Llena la barra azul y pulsa Q para entrar en BERSERK.")
    if pulses < 3:
        notes.append("PULSO: Usa E para resonar pilares y empujar Freaks.")
    if max_combo < 4:
        notes.append("CADENA: Encadena J -> K -> E para elevar el multiplicador.")
    if damage_taken > damage_dealt * 0.7:
        notes.append("DEFENSA: Manten C para bloquear y buscar Parada Perfecta.")
    if notes.is_empty():
        notes.append("SINCRONIA OPTIMA: ejecucion limpia del circuito.")
    return notes

func compute_combat_grade(result: String) -> Dictionary:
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

func export_json(result: String, level: int) -> String:
    combat_active = false
    var notes: Array = get_adaptive_advice()
    var grade_info: Dictionary = compute_combat_grade(result)
    var data: Dictionary = {
        "schema_version": schema_version,
        "game": "FREQ//FREAKS",
        "subtitle": "BREAKPOINT - The Afterbeat Circuit",
        "result": result,
        "phase": phase_name,
        "fighter_id": fighter_id,
        "level": level,
        "metrics": get_metrics_dict(),
        "combat_grade": grade_info.get("grade", "D"),
        "combat_score": grade_info.get("score", 0.0),
        "training_notes": notes
    }
    var path: String = "user://combat_telemetry_v1.json"
    var f: FileAccess = FileAccess.open(path, FileAccess.WRITE)
    if f != null:
        f.store_string(JSON.stringify(data, "  "))
        f.close()
        last_export_path = ProjectSettings.globalize_path(path)
        print("[TELEMETRY] Exportado JSON v1: ", last_export_path)
    else:
        last_export_path = "ERROR"
    return last_export_path