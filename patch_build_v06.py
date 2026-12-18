from pathlib import Path

p = Path("build_project.py")
txt = p.read_text(encoding="utf-8")

if 'RunState="*res://run_state.gd"' not in txt:
    if 'Telemetry="*res://telemetry.gd"' in txt:
        txt = txt.replace(
            'Telemetry="*res://telemetry.gd"',
            'Telemetry="*res://telemetry.gd"\nRunState="*res://run_state.gd"'
        )
    elif 'CharacterDB="*res://character_db.gd"' in txt:
        txt = txt.replace(
            'CharacterDB="*res://character_db.gd"',
            'CharacterDB="*res://character_db.gd"\nRunState="*res://run_state.gd"'
        )
    else:
        txt = txt.replace(
            'RPG="*res://rpg.gd"',
            'RPG="*res://rpg.gd"\nRunState="*res://run_state.gd"'
        )

p.write_text(txt, encoding="utf-8")
print("build_project.py parcheado con RunState.")