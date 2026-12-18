from pathlib import Path
import re

root = Path(".")

# ---------------------------------------------------------
# 1. templates/freak.gd: sacar del grupo antes de avisar al jugador
# ---------------------------------------------------------
fp = root / "templates" / "freak.gd"
f_txt = fp.read_text(encoding="utf-8")

# Quitar remove_from_group del final si existe y ponerlo al inicio de _die
f_txt = f_txt.replace(
    '    if sfx:\n        sfx.play("overdrive", 1.35)\n    remove_from_group("freaks")\n',
    '    if sfx:\n        sfx.play("overdrive", 1.35)\n'
)

if '    dying = true\n    remove_from_group("freaks")\n' not in f_txt:
    f_txt = f_txt.replace(
        '    dying = true\n',
        '    dying = true\n    remove_from_group("freaks")\n',
        1
    )

# ---------------------------------------------------------
# 2. templates/player.gd: check_phase_end + objetivo + on_freak_defeated
# ---------------------------------------------------------
pp = root / "templates" / "player.gd"
p_txt = pp.read_text(encoding="utf-8")

# on_freak_defeated: llamar a _check_phase_end
p_txt = p_txt.replace(
    '    if current_freq == fweak:\n        special_flash = "FIRMA RESONANTE ABSORBIDA // REMIX +60%"\n        special_flash_timer = 1.1\n    _update_hud()\n',
    '    if current_freq == fweak:\n        special_flash = "FIRMA RESONANTE ABSORBIDA // REMIX +60%"\n        special_flash_timer = 1.1\n    _check_phase_end()\n    _update_hud()\n'
)

# _check_phase_end: victoria directa en fase final (next_scene == "") cuando no quedan freaks
old_check = '''func _check_phase_end() -> void:
    var freaks_left: int = get_tree().get_nodes_in_group("freaks").size()
    if synced and next_scene == "" and freaks_left == 0:
        victory = true
        _export_combat_telemetry("victory")
    elif synced and next_scene != "" and (not requires_clear or freaks_left == 0) and not transitioning:
        _start_transition()'''

new_check = '''func _check_phase_end() -> void:
    var freaks_left: int = get_tree().get_nodes_in_group("freaks").size()
    if next_scene == "":
        if freaks_left == 0 and not victory:
            victory = true
            _export_combat_telemetry("victory")
        return
    if synced and (not requires_clear or freaks_left == 0) and not transitioning:
        _start_transition()'''

p_txt = p_txt.replace(old_check, new_check)

# Añadir OBJETIVO al HUD
if "var objective_txt" not in p_txt:
    p_txt = p_txt.replace(
        '    var status: String = "[%s]\\n" % phase_title\n',
        '    var objective_txt: String = "OBJETIVO: "\n    if next_scene == "":\n        objective_txt += "DERROTA AL JEFE BREAKPOINT"\n    elif requires_clear:\n        objective_txt += "SINCRONIZA 3 PILARES (E / 1-2-3) Y ELIMINA A LOS FREAKS"\n    else:\n        objective_txt += "SINCRONIZA 3 PILARES (E / 1-2-3) O COLAPSA LA ESTRUCTURA"\n\n    var status: String = "[%s]\\n" % phase_title\n    status += objective_txt + "\\n"\n',
        1
    )

fp.write_text(f_txt, encoding="utf-8")
pp.write_text(p_txt, encoding="utf-8")

# ---------------------------------------------------------
# 3. build_project.py: inyectar LimitesArena (paredes invisibles)
# ---------------------------------------------------------
bp = root / "build_project.py"
b_txt = bp.read_text(encoding="utf-8")

if "def _inject_walls" not in b_txt:
    helper = '''
def _inject_walls(tscn_text: str, half_x: float, half_z: float, wall_h: float = 5.0) -> str:
    if "LimitesArena" in tscn_text:
        return tscn_text
    sub = f"""
[sub_resource type="BoxShape3D" id="BoxShape3D_wall_x"]
size = Vector3(0.6, {wall_h}, {half_z * 2.0 + 1.2})

[sub_resource type="BoxShape3D" id="BoxShape3D_wall_z"]
size = Vector3({half_x * 2.0 + 1.2}, {wall_h}, 0.6)
"""
    nodes = f"""
[node name="LimitesArena" type="StaticBody3D" parent="."]

[node name="WallIzq" type="CollisionShape3D" parent="LimitesArena"]
position = Vector3({-half_x - 0.3}, {wall_h * 0.5}, 0)
shape = SubResource("BoxShape3D_wall_x")

[node name="WallDer" type="CollisionShape3D" parent="LimitesArena"]
position = Vector3({half_x + 0.3}, {wall_h * 0.5}, 0)
shape = SubResource("BoxShape3D_wall_x")

[node name="WallFondo" type="CollisionShape3D" parent="LimitesArena"]
position = Vector3(0, {wall_h * 0.5}, {-half_z - 0.3})
shape = SubResource("BoxShape3D_wall_z")

[node name="WallFrente" type="CollisionShape3D" parent="LimitesArena"]
position = Vector3(0, {wall_h * 0.5}, {half_z + 0.3})
shape = SubResource("BoxShape3D_wall_z")
"""
    first_node = tscn_text.find("[node ")
    if first_node == -1:
        return tscn_text + sub + nodes
    with_sub = tscn_text[:first_node] + sub + "\\n" + tscn_text[first_node:]
    cam_idx = with_sub.rfind('[node name="Camera3D"')
    if cam_idx == -1:
        return with_sub + "\\n" + nodes
    return with_sub[:cam_idx] + nodes + "\\n" + with_sub[cam_idx:]


'''
    b_txt = b_txt.replace("def build() -> None:", helper + "def build() -> None:", 1)

b_txt = b_txt.replace(
    '(root / "camara_cero.tscn").write_text(CAMARA_CERO_TSCN, encoding="utf-8")',
    '(root / "camara_cero.tscn").write_text(_inject_walls(CAMARA_CERO_TSCN, 9.2, 9.2), encoding="utf-8")'
)
b_txt = b_txt.replace(
    '(root / "pozo_de_fase.tscn").write_text(POZO_DE_FASE_TSCN, encoding="utf-8")',
    '(root / "pozo_de_fase.tscn").write_text(_inject_walls(POZO_DE_FASE_TSCN, 10.5, 9.5), encoding="utf-8")'
)
b_txt = b_txt.replace(
    '(root / "breakpoint.tscn").write_text(BREAKPOINT_TSCN, encoding="utf-8")',
    '(root / "breakpoint.tscn").write_text(_inject_walls(BREAKPOINT_TSCN, 11.2, 9.2), encoding="utf-8")'
)

bp.write_text(b_txt, encoding="utf-8")
print("Patch v0.6.3 aplicado (fix victoria/DoT, objetivo HUD, límites de arena).")