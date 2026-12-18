from pathlib import Path
import re

p = Path("build_project.py")
txt = p.read_text(encoding="utf-8")

# Autoloads
if 'Telemetry="*res://telemetry.gd"' not in txt:
    txt = txt.replace(
        'RPG="*res://rpg.gd"',
        'RPG="*res://rpg.gd"\nTelemetry="*res://telemetry.gd"\nCharacterDB="*res://character_db.gd"'
    )

# Añadir ext_resource hud_telemetry.gd y TelemetryHud + fighter_id a cada escena de juego
scenes = ["CAMARA_CERO_TSCN", "POZO_DE_FASE_TSCN", "BREAKPOINT_TSCN"]
for sc in scenes:
    start = txt.find(sc + ' = """')
    if start == -1:
        continue
    end = txt.find('"""', start + len(sc) + 6)
    if end == -1:
        continue
    block = txt[start:end]
    if 'hud_telemetry.gd' not in block:
        if 'id="5_hazard"' in block:
            block = block.replace(
                '[ext_resource type="Script" path="res://hazard_zone.gd" id="5_hazard"]',
                '[ext_resource type="Script" path="res://hazard_zone.gd" id="5_hazard"]\n[ext_resource type="Script" path="res://hud_telemetry.gd" id="6_hud"]'
            )
        else:
            block = block.replace(
                '[ext_resource type="Script" path="res://pickup.gd" id="4_pickup"]',
                '[ext_resource type="Script" path="res://pickup.gd" id="4_pickup"]\n[ext_resource type="Script" path="res://hud_telemetry.gd" id="6_hud"]'
            )
    if '[node name="TelemetryHud"' not in block:
        block = block.replace(
            '[node name="UI" type="CanvasLayer" parent="."]',
            '[node name="UI" type="CanvasLayer" parent="."]\n\n[node name="TelemetryHud" type="Control" parent="UI"]\nanchor_right = 1.0\nanchor_bottom = 1.0\nmouse_filter = 2\nscript = ExtResource("6_hud")'
        )
    if 'fighter_id = "marea"' not in block:
        block = block.replace(
            'script = ExtResource("1_player")',
            'script = ExtResource("1_player")\nfighter_id = "marea"'
        )
    txt = txt[:start] + block + txt[end:]

p.write_text(txt, encoding="utf-8")
print("build_project.py parcheado con TelemetryHud, autoloads y fighter_id.")