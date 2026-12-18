import shutil
import argparse
import os
import sys
from pathlib import Path

from config import GODOT_EXE, GODOT_PROJECT_DIR


PROJECT_GODOT = """; Engine configuration file.
config_version=5

[application]

config/name="FREQ_FREAKS"
run/main_scene="res://main_menu.tscn"
config/features=PackedStringArray("4.4", "GL Compatibility")

[autoload]

Sfx="*res://sfx.gd"
RPG="*res://rpg.gd"
Telemetry="*res://telemetry.gd"
RunState="*res://run_state.gd"
PauseUI="*res://pause_ui.gd"
CharacterDB="*res://character_db.gd"

[physics]

3d/physics_engine="Jolt Physics"

[rendering]

renderer/rendering_method="gl_compatibility"
renderer/rendering_method.mobile="gl_compatibility"
"""


MAIN_MENU_TSCN = """[gd_scene format=3]

[ext_resource type="Script" path="res://menu.gd" id="1_menu"]

[sub_resource type="ProceduralSkyMaterial" id="ProceduralSkyMaterial_1"]

[sub_resource type="Sky" id="Sky_1"]
sky_material = SubResource("ProceduralSkyMaterial_1")

[sub_resource type="Environment" id="Environment_1"]
background_mode = 2
sky = SubResource("Sky_1")
ambient_light_source = 3
ambient_light_color = Color(0.12, 0.08, 0.22, 1)
ambient_light_energy = 0.6
tonemap_mode = 2

[sub_resource type="StandardMaterial3D" id="Mat_stage"]
albedo_color = Color(0.12, 0.11, 0.18, 1)
metallic = 0.8
roughness = 0.25

[sub_resource type="BoxMesh" id="BoxMesh_stage"]
material = SubResource("Mat_stage")
size = Vector3(14, 0.5, 14)

[sub_resource type="CylinderMesh" id="CylinderMesh_pillar"]
top_radius = 0.4
bottom_radius = 0.55
height = 2.4

[node name="MainMenu" type="Node3D"]
script = ExtResource("1_menu")

[node name="WorldEnvironment" type="WorldEnvironment" parent="."]
environment = SubResource("Environment_1")

[node name="DirectionalLight3D" type="DirectionalLight3D" parent="."]
position = Vector3(4, 10, 6)
rotation_degrees = Vector3(-50, -25, 0)
shadow_enabled = true

[node name="Escenario" type="MeshInstance3D" parent="."]
position = Vector3(0, -0.25, 0)
mesh = SubResource("BoxMesh_stage")

[node name="PilarRojo" type="MeshInstance3D" parent="."]
position = Vector3(-3.5, 1.2, -2)
mesh = SubResource("CylinderMesh_pillar")

[node name="PilarVioleta" type="MeshInstance3D" parent="."]
position = Vector3(0, 1.2, -3.2)
mesh = SubResource("CylinderMesh_pillar")

[node name="PilarCian" type="MeshInstance3D" parent="."]
position = Vector3(3.5, 1.2, -2)
mesh = SubResource("CylinderMesh_pillar")

[node name="LuzRoja" type="OmniLight3D" parent="."]
position = Vector3(-3.5, 2.2, -1.5)
light_color = Color(1.0, 0.15, 0.25, 1)
omni_range = 8.0
light_energy = 2.5

[node name="LuzVioleta" type="OmniLight3D" parent="."]
position = Vector3(0, 2.2, -2.7)
light_color = Color(0.75, 0.2, 1.0, 1)
omni_range = 8.0
light_energy = 2.5

[node name="LuzCian" type="OmniLight3D" parent="."]
position = Vector3(3.5, 2.2, -1.5)
light_color = Color(0.1, 0.9, 1.0, 1)
omni_range = 8.0
light_energy = 2.5

[node name="Camera3D" type="Camera3D" parent="."]
position = Vector3(0, 5.5, 11.5)
current = true

[node name="UI" type="CanvasLayer" parent="."]

[node name="Title" type="Label" parent="UI"]
offset_left = 60.0
offset_top = 40.0
offset_right = 1200.0
offset_bottom = 130.0
theme_override_font_sizes/font_size = 44
text = "FREQ // FREAKS"

[node name="Subtitle" type="Label" parent="UI"]
offset_left = 60.0
offset_top = 100.0
offset_right = 1200.0
offset_bottom = 140.0
theme_override_font_sizes/font_size = 22
text = "BREAKPOINT - The Afterbeat Circuit"

[node name="RpgLabel" type="Label" parent="UI"]
offset_left = 60.0
offset_top = 150.0
offset_right = 1200.0
offset_bottom = 190.0
theme_override_font_sizes/font_size = 20
text = "RANGO ACTUAL: LV 1  |  BAJAS TOTALES: 0"

[node name="Prompt" type="Label" parent="UI"]
offset_left = 60.0
offset_top = 500.0
offset_right = 1200.0
offset_bottom = 620.0
theme_override_font_sizes/font_size = 22
text = "Pulsa ENTER / ESPACIO / CLIC para entrar al circuito

WASD Mover | Espacio Saltar | Shift Dash | J Punetazo | K Patada (aire = Caida Sismica)
E Pulso/Resonar | Q Sobrecarga/Berserk | F Recoger / Lanzar / Agarrar | 1/2/3 Banda (Roja/Violeta/Cian)"
"""


CAMARA_CERO_TSCN = """[gd_scene format=3]

[ext_resource type="Script" path="res://player.gd" id="1_player"]
[ext_resource type="Script" path="res://resonator.gd" id="2_resonator"]
[ext_resource type="Script" path="res://freak.gd" id="3_freak"]
[ext_resource type="Script" path="res://pickup.gd" id="4_pickup"]
[ext_resource type="Script" path="res://hud_telemetry.gd" id="6_hud"]

[sub_resource type="ProceduralSkyMaterial" id="ProceduralSkyMaterial_1"]

[sub_resource type="Sky" id="Sky_1"]
sky_material = SubResource("ProceduralSkyMaterial_1")

[sub_resource type="Environment" id="Environment_1"]
background_mode = 2
sky = SubResource("Sky_1")
ambient_light_source = 3
ambient_light_color = Color(0.18, 0.18, 0.28, 1)
ambient_light_energy = 0.5
tonemap_mode = 2

[sub_resource type="StandardMaterial3D" id="Mat_floor"]
albedo_color = Color(0.14, 0.16, 0.22, 1)
metallic = 0.7
roughness = 0.3

[sub_resource type="StandardMaterial3D" id="Mat_neon_pink"]
albedo_color = Color(1.0, 0.1, 0.65, 1)
emission_enabled = true
emission = Color(1.0, 0.15, 0.75, 1)
emission_energy_multiplier = 2.4

[sub_resource type="StandardMaterial3D" id="Mat_neon_cyan"]
albedo_color = Color(0.1, 0.9, 1.0, 1)
emission_enabled = true
emission = Color(0.1, 0.9, 1.0, 1)
emission_energy_multiplier = 2.4

[sub_resource type="BoxMesh" id="BoxMesh_floor"]
material = SubResource("Mat_floor")
size = Vector3(18, 0.5, 18)

[sub_resource type="BoxShape3D" id="BoxShape3D_floor"]
size = Vector3(18, 0.5, 18)

[sub_resource type="BoxMesh" id="BoxMesh_strip"]
size = Vector3(18, 0.12, 0.25)

[sub_resource type="CapsuleMesh" id="CapsuleMesh_player"]

[sub_resource type="CapsuleShape3D" id="CapsuleShape3D_player"]

[sub_resource type="BoxMesh" id="BoxMesh_ataque"]
size = Vector3(1, 1, 1)

[sub_resource type="CapsuleMesh" id="CapsuleMesh_freak"]
radius = 0.6
height = 2.2

[sub_resource type="CapsuleShape3D" id="CapsuleShape3D_freak"]
radius = 0.6
height = 2.2

[sub_resource type="CylinderMesh" id="CylinderMesh_res"]
top_radius = 0.32
bottom_radius = 0.45
height = 1.4

[sub_resource type="CylinderShape3D" id="CylinderShape3D_res"]
radius = 0.45
height = 1.4

[node name="CamaraCero" type="Node3D"]

[node name="WorldEnvironment" type="WorldEnvironment" parent="."]
environment = SubResource("Environment_1")

[node name="DirectionalLight3D" type="DirectionalLight3D" parent="."]
position = Vector3(0, 12, 0)
rotation_degrees = Vector3(-55, -35, 0)
shadow_enabled = true

[node name="Suelo" type="StaticBody3D" parent="."]

[node name="MeshInstance3D" type="MeshInstance3D" parent="Suelo"]
mesh = SubResource("BoxMesh_floor")

[node name="CollisionShape3D" type="CollisionShape3D" parent="Suelo"]
shape = SubResource("BoxShape3D_floor")

[node name="NeonFrente" type="MeshInstance3D" parent="Suelo"]
position = Vector3(0, 0.3, 8.6)
material_override = SubResource("Mat_neon_pink")
mesh = SubResource("BoxMesh_strip")

[node name="NeonAtras" type="MeshInstance3D" parent="Suelo"]
position = Vector3(0, 0.3, -8.6)
material_override = SubResource("Mat_neon_cyan")
mesh = SubResource("BoxMesh_strip")

[node name="Player" type="CharacterBody3D" parent="."]
position = Vector3(0, 1.5, 3.5)
script = ExtResource("1_player")
fighter_id = "marea"
phase_title = "FASE 1 - CAMARA CERO"
next_scene = "res://pozo_de_fase.tscn"
requires_clear = false

[node name="MeshInstance3D" type="MeshInstance3D" parent="Player"]
mesh = SubResource("CapsuleMesh_player")

[node name="CollisionShape3D" type="CollisionShape3D" parent="Player"]
shape = SubResource("CapsuleShape3D_player")

[node name="AtaqueFX" type="MeshInstance3D" parent="Player"]
visible = false
mesh = SubResource("BoxMesh_ataque")

[node name="Freak" type="RigidBody3D" parent="." groups=["freaks"]]
position = Vector3(0.0, 2.0, -3.5)
mass = 2.0
script = ExtResource("3_freak")
weakness_freq = 0
freak_class = 0

[node name="MeshInstance3D" type="MeshInstance3D" parent="Freak"]
mesh = SubResource("CapsuleMesh_freak")

[node name="CollisionShape3D" type="CollisionShape3D" parent="Freak"]
shape = SubResource("CapsuleShape3D_freak")

[node name="Resonador_0" type="StaticBody3D" parent="." groups=["resonators"]]
position = Vector3(-5, 0.95, -2.5)
script = ExtResource("2_resonator")
freq_id = 0

[node name="MeshInstance3D" type="MeshInstance3D" parent="Resonador_0"]
mesh = SubResource("CylinderMesh_res")

[node name="CollisionShape3D" type="CollisionShape3D" parent="Resonador_0"]
shape = SubResource("CylinderShape3D_res")

[node name="OmniLight3D" type="OmniLight3D" parent="Resonador_0"]
position = Vector3(0, 0.8, 0)
omni_range = 6.0
light_energy = 1.5

[node name="Resonador_1" type="StaticBody3D" parent="." groups=["resonators"]]
position = Vector3(0, 0.95, -5)
script = ExtResource("2_resonator")
freq_id = 1

[node name="MeshInstance3D" type="MeshInstance3D" parent="Resonador_1"]
mesh = SubResource("CylinderMesh_res")

[node name="CollisionShape3D" type="CollisionShape3D" parent="Resonador_1"]
shape = SubResource("CylinderShape3D_res")

[node name="OmniLight3D" type="OmniLight3D" parent="Resonador_1"]
position = Vector3(0, 0.8, 0)
omni_range = 6.0
light_energy = 1.5

[node name="Resonador_2" type="StaticBody3D" parent="." groups=["resonators"]]
position = Vector3(5, 0.95, -2.5)
script = ExtResource("2_resonator")
freq_id = 2

[node name="MeshInstance3D" type="MeshInstance3D" parent="Resonador_2"]
mesh = SubResource("CylinderMesh_res")

[node name="CollisionShape3D" type="CollisionShape3D" parent="Resonador_2"]
shape = SubResource("CylinderShape3D_res")

[node name="OmniLight3D" type="OmniLight3D" parent="Resonador_2"]
position = Vector3(0, 0.8, 0)
omni_range = 6.0
light_energy = 1.5

[node name="PickupCrate1" type="RigidBody3D" parent="." groups=["pickups"]]
position = Vector3(-3.0, 1.0, 2.0)
mass = 1.5
script = ExtResource("4_pickup")
pickup_type = "crate"

[node name="PickupCrate2" type="RigidBody3D" parent="." groups=["pickups"]]
position = Vector3(3.2, 1.0, 2.2)
mass = 1.5
script = ExtResource("4_pickup")
pickup_type = "crate"

[node name="PickupCore1" type="RigidBody3D" parent="." groups=["pickups"]]
position = Vector3(0.0, 1.2, 4.8)
mass = 1.0
script = ExtResource("4_pickup")
pickup_type = "core"

[node name="Camera3D" type="Camera3D" parent="."]
position = Vector3(0, 9.5, 11.5)
rotation_degrees = Vector3(-38, 0, 0)
current = true

[node name="UI" type="CanvasLayer" parent="."]

[node name="TelemetryHud" type="Control" parent="UI"]
anchor_right = 1.0
anchor_bottom = 1.0
mouse_filter = 2
script = ExtResource("6_hud")

[node name="Label" type="Label" parent="UI"]
offset_left = 20.0
offset_top = 12.0
offset_right = 790.0
offset_bottom = 110.0
autowrap_mode = 2
theme_override_font_sizes/font_size = 13
text = "FASE 1 - CAMARA CERO"

[node name="HPBar" type="ProgressBar" parent="UI"]
offset_left = 20.0
offset_top = 96.0
offset_right = 340.0
offset_bottom = 112.0
modulate = Color(1, 0.25, 0.35, 1)
max_value = 100.0
value = 100.0
show_percentage = false

[node name="EnergyBar" type="ProgressBar" parent="UI"]
offset_left = 20.0
offset_top = 116.0
offset_right = 340.0
offset_bottom = 132.0
modulate = Color(0.2, 0.9, 1, 1)
max_value = 100.0
value = 0.0
show_percentage = false

[node name="VictoryLabel" type="Label" parent="UI"]
visible = false
anchor_left = 0.12
anchor_right = 0.88
anchor_top = 0.36
anchor_bottom = 0.66
horizontal_alignment = 1
vertical_alignment = 1
autowrap_mode = 2
theme_override_font_sizes/font_size = 24
theme_override_colors/font_outline_color = Color(0, 0, 0, 1)
theme_override_constants/outline_size = 10
text = ""
"""


POZO_DE_FASE_TSCN = """[gd_scene format=3]

[ext_resource type="Script" path="res://player.gd" id="1_player"]
[ext_resource type="Script" path="res://resonator.gd" id="2_resonator"]
[ext_resource type="Script" path="res://freak.gd" id="3_freak"]
[ext_resource type="Script" path="res://pickup.gd" id="4_pickup"]
[ext_resource type="Script" path="res://hazard_zone.gd" id="5_hazard"]
[ext_resource type="Script" path="res://hud_telemetry.gd" id="6_hud"]

[sub_resource type="ProceduralSkyMaterial" id="ProceduralSkyMaterial_1"]

[sub_resource type="Sky" id="Sky_1"]
sky_material = SubResource("ProceduralSkyMaterial_1")

[sub_resource type="Environment" id="Environment_1"]
background_mode = 2
sky = SubResource("Sky_1")
ambient_light_source = 3
ambient_light_color = Color(0.25, 0.12, 0.12, 1)
ambient_light_energy = 0.55
tonemap_mode = 2

[sub_resource type="StandardMaterial3D" id="Mat_floor"]
albedo_color = Color(0.22, 0.12, 0.14, 1)
metallic = 0.75
roughness = 0.3

[sub_resource type="StandardMaterial3D" id="Mat_core"]
albedo_color = Color(0.9, 0.25, 0.1, 1)
emission_enabled = true
emission = Color(1.0, 0.35, 0.1, 1)
emission_energy_multiplier = 2.0

[sub_resource type="BoxMesh" id="BoxMesh_main"]
material = SubResource("Mat_floor")
size = Vector3(20, 0.5, 16)

[sub_resource type="BoxShape3D" id="BoxShape3D_main"]
size = Vector3(20, 0.5, 16)

[sub_resource type="BoxMesh" id="BoxMesh_entry"]
material = SubResource("Mat_floor")
size = Vector3(10, 0.5, 5)

[sub_resource type="BoxShape3D" id="BoxShape3D_entry"]
size = Vector3(10, 0.5, 5)

[sub_resource type="BoxMesh" id="BoxMesh_side"]
material = SubResource("Mat_floor")
size = Vector3(4, 0.4, 4)

[sub_resource type="BoxShape3D" id="BoxShape3D_side"]
size = Vector3(4, 0.4, 4)

[sub_resource type="CylinderMesh" id="CylinderMesh_core"]
material = SubResource("Mat_core")
top_radius = 1.1
bottom_radius = 1.4
height = 4.0

[sub_resource type="CylinderShape3D" id="CylinderShape3D_core"]
radius = 1.2
height = 4.0

[sub_resource type="CapsuleMesh" id="CapsuleMesh_player"]

[sub_resource type="CapsuleShape3D" id="CapsuleShape3D_player"]

[sub_resource type="BoxMesh" id="BoxMesh_ataque"]
size = Vector3(1, 1, 1)

[sub_resource type="CapsuleMesh" id="CapsuleMesh_freak"]
radius = 0.6
height = 2.2

[sub_resource type="CapsuleShape3D" id="CapsuleShape3D_freak"]
radius = 0.6
height = 2.2

[sub_resource type="CylinderMesh" id="CylinderMesh_res"]
top_radius = 0.32
bottom_radius = 0.45
height = 1.4

[sub_resource type="CylinderShape3D" id="CylinderShape3D_res"]
radius = 0.45
height = 1.4

[node name="PozoDeFase" type="Node3D"]

[node name="WorldEnvironment" type="WorldEnvironment" parent="."]
environment = SubResource("Environment_1")

[node name="DirectionalLight3D" type="DirectionalLight3D" parent="."]
position = Vector3(0, 14, 4)
rotation_degrees = Vector3(-60, -25, 0)
shadow_enabled = true

[node name="CamaraInferior" type="StaticBody3D" parent="."]
position = Vector3(0, -3.0, -1)

[node name="MeshInstance3D" type="MeshInstance3D" parent="CamaraInferior"]
mesh = SubResource("BoxMesh_main")

[node name="CollisionShape3D" type="CollisionShape3D" parent="CamaraInferior"]
shape = SubResource("BoxShape3D_main")

[node name="PlataformaEntrada" type="StaticBody3D" parent="."]
position = Vector3(0, -1.0, 6)

[node name="MeshInstance3D" type="MeshInstance3D" parent="PlataformaEntrada"]
mesh = SubResource("BoxMesh_entry")

[node name="CollisionShape3D" type="CollisionShape3D" parent="PlataformaEntrada"]
shape = SubResource("BoxShape3D_entry")

[node name="PlataformaMecanicaIzq" type="StaticBody3D" parent="."]
position = Vector3(-5.5, -1.8, -2)

[node name="MeshInstance3D" type="MeshInstance3D" parent="PlataformaMecanicaIzq"]
mesh = SubResource("BoxMesh_side")

[node name="CollisionShape3D" type="CollisionShape3D" parent="PlataformaMecanicaIzq"]
shape = SubResource("BoxShape3D_side")

[node name="PlataformaMecanicaDer" type="StaticBody3D" parent="."]
position = Vector3(5.5, -1.8, -2)

[node name="MeshInstance3D" type="MeshInstance3D" parent="PlataformaMecanicaDer"]
mesh = SubResource("BoxMesh_side")

[node name="CollisionShape3D" type="CollisionShape3D" parent="PlataformaMecanicaDer"]
shape = SubResource("BoxShape3D_side")

[node name="ReactorCentral" type="StaticBody3D" parent="."]
position = Vector3(0, -1.0, -5.5)

[node name="MeshInstance3D" type="MeshInstance3D" parent="ReactorCentral"]
mesh = SubResource("CylinderMesh_core")

[node name="CollisionShape3D" type="CollisionShape3D" parent="ReactorCentral"]
shape = SubResource("CylinderShape3D_core")

[node name="OmniLight3D" type="OmniLight3D" parent="ReactorCentral"]
position = Vector3(0, 0.5, 0.8)
omni_range = 12.0
light_color = Color(1.0, 0.35, 0.1, 1)
light_energy = 2.5

[node name="Player" type="CharacterBody3D" parent="."]
position = Vector3(0, 0.4, 6.5)
script = ExtResource("1_player")
fighter_id = "marea"
phase_title = "FASE 2 - POZO DE FASE"
next_scene = "res://breakpoint.tscn"
requires_clear = true

[node name="MeshInstance3D" type="MeshInstance3D" parent="Player"]
mesh = SubResource("CapsuleMesh_player")

[node name="CollisionShape3D" type="CollisionShape3D" parent="Player"]
shape = SubResource("CapsuleShape3D_player")

[node name="AtaqueFX" type="MeshInstance3D" parent="Player"]
visible = false
mesh = SubResource("BoxMesh_ataque")

[node name="Freak_A" type="RigidBody3D" parent="." groups=["freaks"]]
position = Vector3(-3.8, -1.5, 0.5)
mass = 2.0
script = ExtResource("3_freak")
weakness_freq = 1
freak_class = 1

[node name="MeshInstance3D" type="MeshInstance3D" parent="Freak_A"]
mesh = SubResource("CapsuleMesh_freak")

[node name="CollisionShape3D" type="CollisionShape3D" parent="Freak_A"]
shape = SubResource("CapsuleShape3D_freak")

[node name="Freak_B" type="RigidBody3D" parent="." groups=["freaks"]]
position = Vector3(3.8, -1.5, 0.5)
mass = 2.0
script = ExtResource("3_freak")
weakness_freq = 2
freak_class = 2

[node name="MeshInstance3D" type="MeshInstance3D" parent="Freak_B"]
mesh = SubResource("CapsuleMesh_freak")

[node name="CollisionShape3D" type="CollisionShape3D" parent="Freak_B"]
shape = SubResource("CapsuleShape3D_freak")

[node name="Resonador_0" type="StaticBody3D" parent="." groups=["resonators"]]
position = Vector3(-7.5, -2.0, -4.5)
script = ExtResource("2_resonator")
freq_id = 0

[node name="MeshInstance3D" type="MeshInstance3D" parent="Resonador_0"]
mesh = SubResource("CylinderMesh_res")

[node name="CollisionShape3D" type="CollisionShape3D" parent="Resonador_0"]
shape = SubResource("CylinderShape3D_res")

[node name="OmniLight3D" type="OmniLight3D" parent="Resonador_0"]
position = Vector3(0, 0.8, 0)
omni_range = 6.0
light_energy = 1.5

[node name="Resonador_1" type="StaticBody3D" parent="." groups=["resonators"]]
position = Vector3(0, -2.0, -7.0)
script = ExtResource("2_resonator")
freq_id = 1

[node name="MeshInstance3D" type="MeshInstance3D" parent="Resonador_1"]
mesh = SubResource("CylinderMesh_res")

[node name="CollisionShape3D" type="CollisionShape3D" parent="Resonador_1"]
shape = SubResource("CylinderShape3D_res")

[node name="OmniLight3D" type="OmniLight3D" parent="Resonador_1"]
position = Vector3(0, 0.8, 0)
omni_range = 6.0
light_energy = 1.5

[node name="Resonador_2" type="StaticBody3D" parent="." groups=["resonators"]]
position = Vector3(7.5, -2.0, -4.5)
script = ExtResource("2_resonator")
freq_id = 2

[node name="MeshInstance3D" type="MeshInstance3D" parent="Resonador_2"]
mesh = SubResource("CylinderMesh_res")

[node name="CollisionShape3D" type="CollisionShape3D" parent="Resonador_2"]
shape = SubResource("CylinderShape3D_res")

[node name="OmniLight3D" type="OmniLight3D" parent="Resonador_2"]
position = Vector3(0, 0.8, 0)
omni_range = 6.0
light_energy = 1.5

[node name="HazardFosoRojo" type="Area3D" parent="." groups=["hazards"]]
position = Vector3(-4.5, 0.2, 3.8)
script = ExtResource("5_hazard")
hazard_freq = 0
damage = 9.0
size = Vector3(3.2, 0.4, 2.4)

[node name="HazardPisoCian" type="Area3D" parent="." groups=["hazards"]]
position = Vector3(4.5, 0.2, 3.8)
script = ExtResource("5_hazard")
hazard_freq = 2
damage = 7.0
size = Vector3(3.2, 0.4, 2.4)

[node name="PickupCrate1" type="RigidBody3D" parent="." groups=["pickups"]]
position = Vector3(-2.8, -0.3, 2.2)
mass = 1.5
script = ExtResource("4_pickup")
pickup_type = "crate"

[node name="PickupCrate2" type="RigidBody3D" parent="." groups=["pickups"]]
position = Vector3(2.8, -0.3, 2.2)
mass = 1.5
script = ExtResource("4_pickup")
pickup_type = "crate"

[node name="PickupCore1" type="RigidBody3D" parent="." groups=["pickups"]]
position = Vector3(0.0, 0.4, 1.5)
mass = 1.0
script = ExtResource("4_pickup")
pickup_type = "core"

[node name="Camera3D" type="Camera3D" parent="."]
position = Vector3(0, 8.5, 14)
rotation_degrees = Vector3(-40, 0, 0)
current = true

[node name="UI" type="CanvasLayer" parent="."]

[node name="TelemetryHud" type="Control" parent="UI"]
anchor_right = 1.0
anchor_bottom = 1.0
mouse_filter = 2
script = ExtResource("6_hud")

[node name="Label" type="Label" parent="UI"]
offset_left = 20.0
offset_top = 12.0
offset_right = 790.0
offset_bottom = 110.0
autowrap_mode = 2
theme_override_font_sizes/font_size = 13
text = "FASE 2 - POZO DE FASE"

[node name="HPBar" type="ProgressBar" parent="UI"]
offset_left = 20.0
offset_top = 96.0
offset_right = 340.0
offset_bottom = 112.0
modulate = Color(1, 0.25, 0.35, 1)
max_value = 100.0
value = 100.0
show_percentage = false

[node name="EnergyBar" type="ProgressBar" parent="UI"]
offset_left = 20.0
offset_top = 116.0
offset_right = 340.0
offset_bottom = 132.0
modulate = Color(0.2, 0.9, 1, 1)
max_value = 100.0
value = 0.0
show_percentage = false

[node name="VictoryLabel" type="Label" parent="UI"]
visible = false
anchor_left = 0.12
anchor_right = 0.88
anchor_top = 0.36
anchor_bottom = 0.66
horizontal_alignment = 1
vertical_alignment = 1
autowrap_mode = 2
theme_override_font_sizes/font_size = 24
theme_override_colors/font_outline_color = Color(0, 0, 0, 1)
theme_override_constants/outline_size = 10
text = ""
"""


BREAKPOINT_TSCN = """[gd_scene format=3]

[ext_resource type="Script" path="res://player.gd" id="1_player"]
[ext_resource type="Script" path="res://resonator.gd" id="2_resonator"]
[ext_resource type="Script" path="res://freak.gd" id="3_freak"]
[ext_resource type="Script" path="res://pickup.gd" id="4_pickup"]
[ext_resource type="Script" path="res://hazard_zone.gd" id="5_hazard"]
[ext_resource type="Script" path="res://hud_telemetry.gd" id="6_hud"]

[sub_resource type="ProceduralSkyMaterial" id="ProceduralSkyMaterial_1"]

[sub_resource type="Sky" id="Sky_1"]
sky_material = SubResource("ProceduralSkyMaterial_1")

[sub_resource type="Environment" id="Environment_1"]
background_mode = 2
sky = SubResource("Sky_1")
ambient_light_source = 3
ambient_light_color = Color(0.22, 0.1, 0.28, 1)
ambient_light_energy = 0.65
tonemap_mode = 2

[sub_resource type="StandardMaterial3D" id="Mat_stage"]
albedo_color = Color(0.12, 0.1, 0.18, 1)
metallic = 0.8
roughness = 0.25

[sub_resource type="StandardMaterial3D" id="Mat_neon_pink"]
albedo_color = Color(1.0, 0.1, 0.65, 1)
emission_enabled = true
emission = Color(1.0, 0.15, 0.75, 1)
emission_energy_multiplier = 2.8

[sub_resource type="StandardMaterial3D" id="Mat_neon_cyan"]
albedo_color = Color(0.1, 0.9, 1.0, 1)
emission_enabled = true
emission = Color(0.1, 0.9, 1.0, 1)
emission_energy_multiplier = 2.8

[sub_resource type="BoxMesh" id="BoxMesh_stage"]
material = SubResource("Mat_stage")
size = Vector3(22, 0.6, 18)

[sub_resource type="BoxShape3D" id="BoxShape3D_stage"]
size = Vector3(22, 0.6, 18)

[sub_resource type="BoxMesh" id="BoxMesh_strip"]
size = Vector3(22, 0.35, 0.45)

[sub_resource type="BoxMesh" id="BoxMesh_pillar"]
material = SubResource("Mat_stage")
size = Vector3(1.2, 4.5, 1.2)

[sub_resource type="BoxShape3D" id="BoxShape3D_pillar"]
size = Vector3(1.2, 4.5, 1.2)

[sub_resource type="CapsuleMesh" id="CapsuleMesh_player"]

[sub_resource type="CapsuleShape3D" id="CapsuleShape3D_player"]

[sub_resource type="BoxMesh" id="BoxMesh_ataque"]
size = Vector3(1, 1, 1)

[sub_resource type="CapsuleMesh" id="CapsuleMesh_boss"]
radius = 1.05
height = 3.2

[sub_resource type="CapsuleShape3D" id="CapsuleShape3D_boss"]
radius = 1.05
height = 3.2

[sub_resource type="CylinderMesh" id="CylinderMesh_res"]
top_radius = 0.32
bottom_radius = 0.45
height = 1.4

[sub_resource type="CylinderShape3D" id="CylinderShape3D_res"]
radius = 0.45
height = 1.4

[node name="Breakpoint" type="Node3D"]

[node name="WorldEnvironment" type="WorldEnvironment" parent="."]
environment = SubResource("Environment_1")

[node name="DirectionalLight3D" type="DirectionalLight3D" parent="."]
position = Vector3(0, 14, 6)
rotation_degrees = Vector3(-52, -25, 0)
shadow_enabled = true

[node name="Escenario" type="StaticBody3D" parent="."]

[node name="MeshInstance3D" type="MeshInstance3D" parent="Escenario"]
mesh = SubResource("BoxMesh_stage")

[node name="CollisionShape3D" type="CollisionShape3D" parent="Escenario"]
shape = SubResource("BoxShape3D_stage")

[node name="NeonFrente" type="MeshInstance3D" parent="Escenario"]
position = Vector3(0, 0.45, 8.7)
material_override = SubResource("Mat_neon_pink")
mesh = SubResource("BoxMesh_strip")

[node name="NeonAtras" type="MeshInstance3D" parent="Escenario"]
position = Vector3(0, 0.45, -8.7)
material_override = SubResource("Mat_neon_cyan")
mesh = SubResource("BoxMesh_strip")

[node name="PilarIzq" type="StaticBody3D" parent="."]
position = Vector3(-10.2, 2.4, -6)

[node name="MeshInstance3D" type="MeshInstance3D" parent="PilarIzq"]
mesh = SubResource("BoxMesh_pillar")

[node name="CollisionShape3D" type="CollisionShape3D" parent="PilarIzq"]
shape = SubResource("BoxShape3D_pillar")

[node name="PilarDer" type="StaticBody3D" parent="."]
position = Vector3(10.2, 2.4, -6)

[node name="MeshInstance3D" type="MeshInstance3D" parent="PilarDer"]
mesh = SubResource("BoxMesh_pillar")

[node name="CollisionShape3D" type="CollisionShape3D" parent="PilarDer"]
shape = SubResource("BoxShape3D_pillar")

[node name="LightPink" type="OmniLight3D" parent="."]
position = Vector3(-6, 5.5, 4)
light_color = Color(1.0, 0.15, 0.75, 1)
omni_range = 16.0
light_energy = 2.5

[node name="LightCyan" type="OmniLight3D" parent="."]
position = Vector3(6, 5.5, 4)
light_color = Color(0.1, 0.9, 1.0, 1)
omni_range = 16.0
light_energy = 2.5

[node name="LightViolet" type="OmniLight3D" parent="."]
position = Vector3(0, 6.5, -5)
light_color = Color(0.75, 0.2, 1.0, 1)
omni_range = 16.0
light_energy = 2.5

[node name="Player" type="CharacterBody3D" parent="."]
position = Vector3(0, 1.5, 5.5)
script = ExtResource("1_player")
fighter_id = "marea"
phase_title = "FASE 3 - BREAKPOINT (THE AFTERBEAT CIRCUIT)"
next_scene = ""
requires_clear = false

[node name="MeshInstance3D" type="MeshInstance3D" parent="Player"]
mesh = SubResource("CapsuleMesh_player")

[node name="CollisionShape3D" type="CollisionShape3D" parent="Player"]
shape = SubResource("CapsuleShape3D_player")

[node name="AtaqueFX" type="MeshInstance3D" parent="Player"]
visible = false
mesh = SubResource("BoxMesh_ataque")

[node name="Freak_Boss" type="RigidBody3D" parent="." groups=["freaks"]]
position = Vector3(0, 2.2, -2.5)
mass = 7.0
script = ExtResource("3_freak")
weakness_freq = 0
freak_class = 3

[node name="MeshInstance3D" type="MeshInstance3D" parent="Freak_Boss"]
mesh = SubResource("CapsuleMesh_boss")

[node name="CollisionShape3D" type="CollisionShape3D" parent="Freak_Boss"]
shape = SubResource("CapsuleShape3D_boss")

[node name="Resonador_0" type="StaticBody3D" parent="." groups=["resonators"]]
position = Vector3(-8.5, 0.95, -6.5)
script = ExtResource("2_resonator")
freq_id = 0

[node name="MeshInstance3D" type="MeshInstance3D" parent="Resonador_0"]
mesh = SubResource("CylinderMesh_res")

[node name="CollisionShape3D" type="CollisionShape3D" parent="Resonador_0"]
shape = SubResource("CylinderShape3D_res")

[node name="OmniLight3D" type="OmniLight3D" parent="Resonador_0"]
position = Vector3(0, 0.8, 0)
omni_range = 6.0
light_energy = 1.5

[node name="Resonador_1" type="StaticBody3D" parent="." groups=["resonators"]]
position = Vector3(0, 0.95, -7.2)
script = ExtResource("2_resonator")
freq_id = 1

[node name="MeshInstance3D" type="MeshInstance3D" parent="Resonador_1"]
mesh = SubResource("CylinderMesh_res")

[node name="CollisionShape3D" type="CollisionShape3D" parent="Resonador_1"]
shape = SubResource("CylinderShape3D_res")

[node name="OmniLight3D" type="OmniLight3D" parent="Resonador_1"]
position = Vector3(0, 0.8, 0)
omni_range = 6.0
light_energy = 1.5

[node name="Resonador_2" type="StaticBody3D" parent="." groups=["resonators"]]
position = Vector3(8.5, 0.95, -6.5)
script = ExtResource("2_resonator")
freq_id = 2

[node name="MeshInstance3D" type="MeshInstance3D" parent="Resonador_2"]
mesh = SubResource("CylinderMesh_res")

[node name="CollisionShape3D" type="CollisionShape3D" parent="Resonador_2"]
shape = SubResource("CylinderShape3D_res")

[node name="OmniLight3D" type="OmniLight3D" parent="Resonador_2"]
position = Vector3(0, 0.8, 0)
omni_range = 6.0
light_energy = 1.5

[node name="HazardFosoRojo" type="Area3D" parent="." groups=["hazards"]]
position = Vector3(-6.0, 0.35, 4.0)
script = ExtResource("5_hazard")
hazard_freq = 0
damage = 10.0
size = Vector3(3.6, 0.4, 2.4)

[node name="HazardPisoCian" type="Area3D" parent="." groups=["hazards"]]
position = Vector3(6.0, 0.35, 4.0)
script = ExtResource("5_hazard")
hazard_freq = 2
damage = 8.0
size = Vector3(3.6, 0.4, 2.4)

[node name="PickupCrate1" type="RigidBody3D" parent="." groups=["pickups"]]
position = Vector3(-3.6, 1.0, 3.2)
mass = 1.5
script = ExtResource("4_pickup")
pickup_type = "crate"

[node name="PickupCrate2" type="RigidBody3D" parent="." groups=["pickups"]]
position = Vector3(3.6, 1.0, 3.2)
mass = 1.5
script = ExtResource("4_pickup")
pickup_type = "crate"

[node name="PickupCore1" type="RigidBody3D" parent="." groups=["pickups"]]
position = Vector3(0.0, 1.3, 4.8)
mass = 1.0
script = ExtResource("4_pickup")
pickup_type = "core"

[node name="Camera3D" type="Camera3D" parent="."]
position = Vector3(0, 10.5, 13.5)
rotation_degrees = Vector3(-39, 0, 0)
current = true

[node name="UI" type="CanvasLayer" parent="."]

[node name="TelemetryHud" type="Control" parent="UI"]
anchor_right = 1.0
anchor_bottom = 1.0
mouse_filter = 2
script = ExtResource("6_hud")

[node name="Label" type="Label" parent="UI"]
offset_left = 20.0
offset_top = 12.0
offset_right = 790.0
offset_bottom = 110.0
autowrap_mode = 2
theme_override_font_sizes/font_size = 13
text = "FASE 3 - BREAKPOINT"

[node name="HPBar" type="ProgressBar" parent="UI"]
offset_left = 20.0
offset_top = 96.0
offset_right = 340.0
offset_bottom = 112.0
modulate = Color(1, 0.25, 0.35, 1)
max_value = 100.0
value = 100.0
show_percentage = false

[node name="EnergyBar" type="ProgressBar" parent="UI"]
offset_left = 20.0
offset_top = 116.0
offset_right = 340.0
offset_bottom = 132.0
modulate = Color(0.2, 0.9, 1, 1)
max_value = 100.0
value = 0.0
show_percentage = false

[node name="VictoryLabel" type="Label" parent="UI"]
visible = false
anchor_left = 0.12
anchor_right = 0.88
anchor_top = 0.36
anchor_bottom = 0.66
horizontal_alignment = 1
vertical_alignment = 1
autowrap_mode = 2
theme_override_font_sizes/font_size = 24
theme_override_colors/font_outline_color = Color(0, 0, 0, 1)
theme_override_constants/outline_size = 10
text = ""
"""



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
    with_sub = tscn_text[:first_node] + sub + "\n" + tscn_text[first_node:]
    cam_idx = with_sub.rfind('[node name="Camera3D"')
    if cam_idx == -1:
        return with_sub + "\n" + nodes
    return with_sub[:cam_idx] + nodes + "\n" + with_sub[cam_idx:]


def build() -> None:
    root = GODOT_PROJECT_DIR
    root.mkdir(parents=True, exist_ok=True)

    (root / "project.godot").write_text(PROJECT_GODOT, encoding="utf-8")
    (root / "main_menu.tscn").write_text(MAIN_MENU_TSCN, encoding="utf-8")
    (root / "camara_cero.tscn").write_text(_inject_walls(CAMARA_CERO_TSCN, 9.2, 9.2), encoding="utf-8")
    (root / "pozo_de_fase.tscn").write_text(_inject_walls(POZO_DE_FASE_TSCN, 10.5, 9.5), encoding="utf-8")
    (root / "breakpoint.tscn").write_text(_inject_walls(BREAKPOINT_TSCN, 11.2, 9.2), encoding="utf-8")

    templates_dir = Path(__file__).parent / "templates"
    for src in templates_dir.glob("*.gd"):
        raw_txt = src.read_text(encoding="utf-8").replace("\r\n", "\n").replace("\r", "\n")
        norm_lines = []
        for ln in raw_txt.split("\n"):
            stripped = ln.lstrip(" ")
            lead = len(ln) - len(stripped)
            if lead > 0 and stripped != "":
                ln = ("\t" * ((lead + 3) // 4)) + stripped
            norm_lines.append(ln)
        (root / src.name).write_text("\n".join(norm_lines), encoding="utf-8")

    sync_asset_models(root)
    write_web_export_preset(root)
    print(f"Proyecto Godot generado en: {root}")


def run_godot(editor: bool = False) -> None:
    if not GODOT_EXE.exists():
        print(f"[ERROR] No se encontro Godot en: {GODOT_EXE}")
        sys.exit(1)

    args = f'--path "{GODOT_PROJECT_DIR}"'
    if editor:
        args += " -e"

    print(f"Ejecutando: {GODOT_EXE} {args}")
    os.startfile(str(GODOT_EXE), arguments=args)



# --- v0.7.2: Sincronizar assets/models y preset Web ---
def sync_asset_models(project_dir: Path) -> None:
    src_dir = Path(__file__).resolve().parent / "assets" / "models"
    dst_dir = Path(project_dir) / "assets" / "models"
    dst_dir.mkdir(parents=True, exist_ok=True)
    copied = 0
    if src_dir.exists():
        for f in src_dir.iterdir():
            if f.is_file() and f.suffix.lower() in (".glb", ".gltf", ".bin", ".png", ".jpg", ".jpeg", ".webp", ".tres"):
                shutil.copy2(f, dst_dir / f.name)
                copied += 1
    if copied > 0:
        print(f"Assets 3D copiados a {dst_dir}: {copied} archivo(s)")
    else:
        print(f"assets/models listo en {dst_dir} (sin GLB nuevos aun)")

def write_web_export_preset(project_dir: Path) -> None:
    cfg_path = Path(project_dir) / "export_presets.cfg"
    web_preset = """[preset.0]

name="Web"
platform="Web"
runnable=true
advanced_options=false
dedicated_server=false
custom_features=""
export_filter="all_resources"
include_filter=""
exclude_filter=""
export_path="build/web/index.html"

[preset.0.options]

custom_template/debug=""
custom_template/release=""
variant/extensions_support=false
variant/thread_support=false
vram_texture_compression/for_desktop=true
vram_texture_compression/for_mobile=false
html/export_icon=true
html/custom_html_shell=""
html/head_include=""
html/canvas_resize_policy=2
html/focus_canvas_on_start=true
html/experimental_virtual_keyboard=false
progressive_web_app/enabled=false
"""
    cfg_path.write_text(web_preset, encoding="utf-8")
    (Path(project_dir) / "build" / "web").mkdir(parents=True, exist_ok=True)
    print(f"Preset Web actualizado en {cfg_path}")

def main() -> None:
    parser = argparse.ArgumentParser(description="Builder de FREQ/FREAKS para Godot 4.4")
    parser.add_argument("--run", action="store_true", help="Ejecutar el juego tras generar")
    parser.add_argument("--editor", action="store_true", help="Abrir el editor tras generar")
    args = parser.parse_args()

    build()

    if args.run:
        run_godot(editor=False)
    elif args.editor:
        run_godot(editor=True)


if __name__ == "__main__":
    main()