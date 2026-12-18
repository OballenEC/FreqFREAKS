from pathlib import Path

root = Path(__file__).parent
docs = [
    "PROJECT_BIBLE.md",
    "CURRENT_STATE.md",
    "HANDOFF.md",
    "TASK_QUEUE.md",
    "DECISION_LOG.md",
    "ASSET_MANIFEST.md",
    "CHANGELOG.md",
    "PROMPT_CONTINUIDAD_V05.md",
]

out_lines = []
out_lines.append("# HANDOFF_PACK - FREQ//FREAKS (migracion de cuenta DeepSeek)")
out_lines.append("")
out_lines.append("## Archivos clave del workspace")
for p in sorted(root.glob("*.py")):
    out_lines.append(f"- {p.name}")
for p in sorted((root / "templates").glob("*.gd")):
    out_lines.append(f"- templates/{p.name}")
models = root / "assets" / "models"
if models.exists():
    glbs = list(models.glob("*.glb"))
    out_lines.append(f"- assets/models/: {len(glbs)} GLB ({', '.join(g.name for g in glbs) if glbs else 'ninguno aun'})")
out_lines.append("")

for name in docs:
    fp = root / name
    if fp.exists():
        out_lines.append(f"\n===== {name} =====")
        out_lines.append(fp.read_text(encoding="utf-8").strip())

pack = root / "HANDOFF_PACK.txt"
pack.write_text("\n".join(out_lines), encoding="utf-8")
print(f"HANDOFF_PACK.txt generado ({pack.stat().st_size} bytes)")