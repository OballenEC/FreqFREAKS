from pathlib import Path
import subprocess, sys

godot_exe = Path(r"C:\Godot\Godot_v4.4\Godot_v4.4-stable_win64.exe")
project_dir = Path.home() / "Saved Games" / "FREQ_FREAKS"
out_html = project_dir / "build" / "web" / "index.html"
out_html.parent.mkdir(parents=True, exist_ok=True)

if not godot_exe.exists():
    print(f"ERROR: No existe {godot_exe}")
    sys.exit(1)

print(f"Exportando Web a {out_html} ...")
cmd = [
    str(godot_exe),
    "--headless",
    "--path", str(project_dir),
    "--export-release", "Web", str(out_html)
]
r = subprocess.run(cmd)
sys.exit(r.returncode)
