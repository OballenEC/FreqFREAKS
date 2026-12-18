from pathlib import Path
import re

p = Path("templates/player.gd")
txt = p.read_text(encoding="utf-8")

if "defeat_restart_timer" not in txt:
    txt = txt.replace(
        'var telemetry_export_path: String = ""',
        'var telemetry_export_path: String = ""\nvar defeat_restart_timer: float = 0.0'
    )

if "func _die_player()" not in txt:
    txt = txt.replace(
        "func add_combo() -> void:",
        '''func _die_player() -> void:
    if dead:
        return
    dead = true
    combo_count = 0
    defeat_restart_timer = 4.0
    _export_combat_telemetry("defeat")
    special_flash = "SENAL PERDIDA // REINICIO EN 4s (R)"
    special_flash_timer = 2.0
    _update_hud()

func add_combo() -> void:'''
    )

# Reemplazar los bloques de muerte existentes por _die_player()
txt = re.sub(r'dead = true\s*\n\s*_export_combat_telemetry\("defeat"\)', '_die_player()', txt)

# Insertar deteccion de caida y logica de auto-reinicio antes del bloque de dead/victory/intro
old = "    if dead or victory or intro_active:"
new = '''    if not dead and not victory and global_position.y < -14.0:
        _die_player()

    if dead:
        defeat_restart_timer -= delta
        velocity = Vector3.ZERO
        move_and_slide()
        if defeat_restart_timer <= 0.0:
            get_tree().reload_current_scene()
        return

    if dead or victory or intro_active:'''

if old in txt and "if not dead and not victory and global_position.y < -14.0" not in txt:
    txt = txt.replace(old, new, 1)

# Overlay de derrota con cuenta atras
old_label = 'victory_label.text = "SENAL PERDIDA\\nTELEMETRIA: user://combat_telemetry_v1.json\\n[R] Reintentar Fase"'
new_label = 'victory_label.text = "SENAL PERDIDA\\nTELEMETRIA: user://combat_telemetry_v1.json\\n[R] Reintentar ahora  |  Auto-reinicio en %.1fs" % maxf(0.0, defeat_restart_timer)'
txt = txt.replace(old_label, new_label)

p.write_text(txt, encoding="utf-8")
print("player.gd parcheado v0.6.2 (caida + auto-reinicio)")