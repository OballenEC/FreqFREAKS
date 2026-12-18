from pathlib import Path
import re

p = Path("build_project.py")
txt = p.read_text(encoding="utf-8")

# Ajustar Label de HUD en las 3 escenas: ancho 800, autowrap, tamano 13
txt = re.sub(
    r'\[node name="Label" type="Label" parent="UI"\]\noffset_left = 20\.0\noffset_top = 12\.0\noffset_right = \d+\.0\noffset_bottom = 80\.0',
    '[node name="Label" type="Label" parent="UI"]\noffset_left = 20.0\noffset_top = 12.0\noffset_right = 790.0\noffset_bottom = 110.0\nautowrap_mode = 2\ntheme_override_font_sizes/font_size = 13',
    txt
)

# VictoryLabel: contorno + autowrap + ancho centrado
txt = re.sub(
    r'\[node name="VictoryLabel" type="Label" parent="UI"\]\nvisible = false\nanchor_left = 0\.0\nanchor_right = 1\.0\nanchor_top = 0\.38\nanchor_bottom = 0\.62\nhorizontal_alignment = 1\nvertical_alignment = 1\ntheme_override_font_sizes/font_size = \d+\ntext = ""',
    '[node name="VictoryLabel" type="Label" parent="UI"]\nvisible = false\nanchor_left = 0.12\nanchor_right = 0.88\nanchor_top = 0.36\nanchor_bottom = 0.66\nhorizontal_alignment = 1\nvertical_alignment = 1\nautowrap_mode = 2\ntheme_override_font_sizes/font_size = 24\ntheme_override_colors/font_outline_color = Color(0, 0, 0, 1)\ntheme_override_constants/outline_size = 10\ntext = ""',
    txt
)

p.write_text(txt, encoding="utf-8")
print("build_project.py parcheado v0.6.1 (layout HUD y VictoryLabel).")