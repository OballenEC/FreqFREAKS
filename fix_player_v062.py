from pathlib import Path
import re

p = Path("templates/player.gd")
txt = p.read_text(encoding="utf-8").replace("\r\n", "\n").replace("\r", "\n")

if "defeat_restart_timer" not in txt:
    txt = txt.replace(
        'var telemetry_export_path: String = ""',
        'var telemetry_export_path: String = ""\nvar defeat_restart_timer: float = 0.0'
    )

die_func = '''func _die_player() -> void:
\tif dead:
\t\treturn
\tdead = true
\tcombo_count = 0
\tdefeat_restart_timer = 4.0
\t_export_combat_telemetry("defeat")
\tspecial_flash = "SENAL PERDIDA // REINICIO EN 4s (R)"
\tspecial_flash_timer = 2.0
\t_update_hud()
'''

pattern_die = re.compile(r"func _die_player\(\) -> void:.*?(?=\nfunc )", re.S)
if pattern_die.search(txt):
    txt = pattern_die.sub(die_func + "\n", txt, count=1)
else:
    txt = txt.replace("func add_combo() -> void:", die_func + "\nfunc add_combo() -> void:", 1)

# Corregir muertes dentro de take_damage / otros: solo bloques if hp <= 0.0
txt = re.sub(
    r"if hp <= 0\.0:\n[ \t]*dead = true\n[ \t]*_export_combat_telemetry\(\"defeat\"\)",
    "if hp <= 0.0:\n\t\t_die_player()",
    txt
)
# Por si quedó algún dead = true / export suelto dentro de ramas con más indentación
txt = re.sub(
    r"([ \t]*)dead = true\n[ \t]*_export_combat_telemetry\(\"defeat\"\)",
    r"\1_die_player()",
    txt
)

# Limpiar cualquier bloque de auto-reinicio mal insertado y reinsertarlo limpio
clean_phys = '''\tif not dead and not victory and global_position.y < -14.0:
\t\t_die_player()

\tif dead:
\t\tdefeat_restart_timer -= delta
\t\tvelocity = Vector3.ZERO
\t\tmove_and_slide()
\t\tif defeat_restart_timer <= 0.0:
\t\t\tget_tree().reload_current_scene()
\t\treturn

\tif dead or victory or intro_active:'''

pattern_phys = re.compile(
    r"[ \t]*if not dead and not victory and global_position\.y < -14\.0:.*?[ \t]*if dead or victory or intro_active:",
    re.S
)
if pattern_phys.search(txt):
    txt = pattern_phys.sub(clean_phys, txt, count=1)
else:
    if "global_position.y < -14.0" not in txt:
        txt = txt.replace("\tif dead or victory or intro_active:", clean_phys, 1)
    else:
        # Reinsertar si hay restos sin bloque completo
        txt = re.sub(
            r"[ \t]*if dead:\n[ \t]*defeat_restart_timer -= delta.*?[ \t]*return\n",
            clean_phys.split("\tif dead or victory or intro_active:")[0],
            txt,
            count=1,
            flags=re.S
        )

# Cartel de derrota con cuenta atrás
txt = txt.replace(
    'victory_label.text = "SENAL PERDIDA\\nTELEMETRIA: user://combat_telemetry_v1.json\\n[R] Reintentar Fase"',
    'victory_label.text = "SENAL PERDIDA\\nTELEMETRIA: user://combat_telemetry_v1.json\\n[R] Reintentar ahora  |  Auto-reinicio en %.1fs" % maxf(0.0, defeat_restart_timer)'
)
txt = txt.replace(
    'victory_label.text = "SENAL PERDIDA\\nTELEMETRIA: user://combat_telemetry_v1.json\\n[R] Reintentar ahora  |  Auto-reinicio en %.1fs" % maxf(0.0, defeat_restart_timer)',
    'victory_label.text = "SENAL PERDIDA\\nTELEMETRIA: user://combat_telemetry_v1.json\\n[R] Reintentar ahora  |  Auto-reinicio en %.1fs" % maxf(0.0, defeat_restart_timer)'
)

p.write_text(txt, encoding="utf-8")
print("player.gd reparado v0.6.2 (sin recursion y con indentacion correcta)")