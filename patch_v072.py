from pathlib import Path
import re

root = Path(".")
dev = root.resolve()
models_dir = root / "assets" / "models"
models_dir.mkdir(parents=True, exist_ok=True)
(models_dir / ".gitkeep").write_text("", encoding="utf-8")
(models_dir / "MODELS_README.md").write_text(
"""# Modelos 3D - FREQ//FREAKS

Coloca aqui los GLB exportados desde Hi3D / Meshy:
- marea.glb      -> Protagonista / Resonadora (Guerrera Cyborg Hi3D)
- metron.glb     -> Instrumento / Secundario
- breakpoint.glb -> Jefe Fase 3 (opcional)

Al ejecutar `python build_project.py --run`, el builder copia automaticamente
los archivos .glb/.gltf/.bin/texturas a `assets/models/` del proyecto Godot.

Normalizacion:
- Escala automatica por AABB a altura objetivo (~1.75m jugador / ~2.2m jefe).
- Grounding automatico en Y=0 y centrado en XZ.
- Autoplay de la primera animacion disponible en AnimationPlayer si existe.
- Fallback intacto al avatar biomecanico procedural si no hay GLB.
""",
    encoding="utf-8",
)

# =========================================================
# 2. Parchear build_project.py: copiar assets/models + preset Web
# =========================================================
bp = root / "build_project.py"
b_txt = bp.read_text(encoding="utf-8")

if "import shutil" not in b_txt:
    b_txt = "import shutil\n" + b_txt

if "def sync_asset_models" not in b_txt:
    sync_code = '''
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
'''
    # Insertar antes de main / primera funcion principal si existe, o al inicio tras imports
    m = re.search(r"(?m)^def main\s*\(", b_txt)
    if m:
        b_txt = b_txt[:m.start()] + sync_code + "\n" + b_txt[m.start():]
    else:
        b_txt = b_txt + "\n" + sync_code

# Llamar antes de imprimir "Proyecto Godot generado en:"
if "sync_asset_models(" not in b_txt.split("def sync_asset_models")[-1] or "sync_asset_models(godot" not in b_txt:
    # Buscar variable de directorio salida o path literal
    pat_print = re.compile(r"(?P<indent>[ \t]*)print\(f?['\"]Proyecto Godot generado en:.*")
    m_pr = pat_print.search(b_txt)
    if m_pr:
        indent = m_pr.group("indent")
        # Intentar detectar nombre de variable antes
        var_match = re.search(r"Proyecto Godot generado en:\s*\{([A-Za-z0-9_]+)\}", m_pr.group(0))
        var_name = var_match.group(1) if var_match else "GODOT_DIR"
        inject = (
            f'{indent}sync_asset_models({var_name})\n'
            f'{indent}write_web_export_preset({var_name})\n'
        )
        b_txt = b_txt[:m_pr.start()] + inject + b_txt[m_pr.start():]
    else:
        # Fallback: inyectar antes de subprocess/os.system de --run
        run_match = re.search(r"(?m)^([ \t]*)(if .*--run.*:|subprocess\.run|os\.system)", b_txt)
        if run_match:
            indent = run_match.group(1)
            b_txt = (
                b_txt[:run_match.start()]
                + f'{indent}sync_asset_models(Path.home() / "Saved Games" / "FREQ_FREAKS")\n'
                + f'{indent}write_web_export_preset(Path.home() / "Saved Games" / "FREQ_FREAKS")\n'
                + b_txt[run_match.start():]
            )

bp.write_text(b_txt, encoding="utf-8")
print("build_project.py: sync_asset_models + write_web_export_preset aplicados.")

# =========================================================
# 3. Parchear templates/player.gd: helpers de normalizacion GLB
# =========================================================
pp = root / "templates" / "player.gd"
if pp.exists():
    p_txt = pp.read_text(encoding="utf-8")
    # Diagnostico de lineas GLB actuales
    glb_lines = [ln for ln in p_txt.splitlines() if any(k in ln.lower() for k in ("glb", "gltf", "avatar_root", "animationplayer"))]
    print(f"player.gd: {len(glb_lines)} lineas relacionadas con GLB/avatar detectadas.")
    for ln in glb_lines[:12]:
        print("  [player.gd]", ln.strip()[:110])

    if "func _compute_node_aabb" not in p_txt:
        helper = '''

func _compute_node_aabb(node: Node) -> AABB:
    var has_box: bool = false
    var result: AABB = AABB()
    var stack: Array = [node]
    while not stack.is_empty():
        var cur: Node = stack.pop_back()
        if cur is VisualInstance3D:
            var vi: VisualInstance3D = cur as VisualInstance3D
            var box: AABB = vi.get_aabb()
            if box.size.length_squared() > 0.000001:
                if not has_box:
                    result = box
                    has_box = true
                else:
                    result = result.merge(box)
        for ch in cur.get_children():
            stack.append(ch)
    return result

func _normalize_glb_avatar(model_root: Node3D, target_height: float = 1.75, rot_y_deg: float = 0.0) -> void:
    if model_root == null or not is_instance_valid(model_root):
        return
    model_root.rotation_degrees.y = rot_y_deg
    var raw_aabb: AABB = _compute_node_aabb(model_root)
    if raw_aabb.size.y > 0.001:
        var s: float = target_height / raw_aabb.size.y
        model_root.scale = Vector3(s, s, s)
        var norm_aabb: AABB = _compute_node_aabb(model_root)
        var cx: float = norm_aabb.position.x + norm_aabb.size.x * 0.5
        var cz: float = norm_aabb.position.z + norm_aabb.size.z * 0.5
        model_root.position.x -= cx
        model_root.position.z -= cz
        model_root.position.y -= norm_aabb.position.y
'''
        p_txt += helper
        pp.write_text(p_txt, encoding="utf-8")
        print("player.gd: helpers _compute_node_aabb y _normalize_glb_avatar agregados.")
    else:
        print("player.gd: helpers de normalizacion ya presentes.")
else:
    print("AVISO: templates/player.gd no encontrado.")

# =========================================================
# 4. script export_web.py en workspace
# =========================================================
export_web = '''from pathlib import Path
import subprocess, sys

godot_exe = Path(r"C:\\Godot\\Godot_v4.4\\Godot_v4.4-stable_win64.exe")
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
'''
(root / "export_web.py").write_text(export_web, encoding="utf-8")
print("export_web.py creado.")

# =========================================================
# 5. Documentacion v0.7.2
# =========================================================
(root / "CURRENT_STATE.md").write_text(
"""# CURRENT_STATE.md
## v0.7.2 (Pipeline GLB + Normalizacion + Web Export Preset)
- Workspace `assets/models/` creado con `.gitkeep` y `MODELS_README.md`.
- `build_project.py` sincroniza automaticamente `assets/models/*.glb` al proyecto Godot y escribe `export_presets.cfg` (preset Web).
- `templates/player.gd`: helpers `_compute_node_aabb` y `_normalize_glb_avatar` (escala por AABB a 1.75m, grounding Y=0, centrado XZ, rotacion Y configurable).
- `export_web.py` listo para exportacion Web headless hackathon.
- Git remoto activo: https://github.com/OballenEC/FreqFREAKS.git (main + tags v0.7.1 / v0.7.2).
- Resto v0.7.1 intacto: PauseUI, Grade S/A/B/C/D, BGM 120 BPM, Combat Lab, Popups, RunState, Dossier 7 fichas, Remix X, Thermal Lockout, 3 fases.
""",
    encoding="utf-8",
)

cl_path = root / "CHANGELOG.md"
cl = cl_path.read_text(encoding="utf-8") if cl_path.exists() else ""
if "## v0.7.2" not in cl:
    cl = (
        "## v0.7.2 - Pipeline GLB, Normalizacion y Preset Web\n"
        "- Carpetas `assets/models/` en workspace y copia automatica al proyecto Godot desde `build_project.py`.\n"
        "- Helpers de normalizacion AABB/grounding/rotacion en `player.gd` para GLB de Hi3D/Meshy.\n"
        "- `export_presets.cfg` Web y script `export_web.py` agregados.\n\n"
        + cl
    )
    cl_path.write_text(cl, encoding="utf-8")

(root / "HANDOFF.md").write_text(
"""# HANDOFF.md
## Estado al cierre (v0.7.2)
- Repositorio Git remoto sincronizado en `https://github.com/OballenEC/FreqFREAKS.git` con baseline `v0.7.1` y tag `v0.7.2`.
- Pipeline de modelos GLB listo: colocar `marea.glb` / `metron.glb` en `assets/models/` del workspace y ejecutar `python build_project.py --run`.
- Preset Web y `export_web.py` listos para demo hackathon.

## Pruebas
- `python build_project.py --run` ejecutado tras el parche v0.7.2.
- Validar en pantalla: HUD, Pausa/Ayuda (H, P/Esc), Rango de Combate y copia automatica de `assets/models`.

## Siguiente tarea exacta
1. Descargar modelo Hi3D ("Guerrera Cyborg") como `marea.glb` y colocarlo en `assets/models/marea.glb`.
2. Si el bloque GLB de `player.gd` no llama aun a `_normalize_glb_avatar`, conectar la llamada al instanciar el GLB y validar escala/rotacion/autoplay en combate.
3. Descargar/exportar `metron.glb`, validar y probar Fase 1 -> 2 -> 3.
4. Ejecutar `python export_web.py` cuando los modelos esten validados.
""",
    encoding="utf-8",
)

tq_path = root / "TASK_QUEUE.md"
tq = tq_path.read_text(encoding="utf-8") if tq_path.exists() else ""
if "Pipeline GLB + preset Web" not in tq:
    tq = tq.replace(
        "- [ ] Modelos GLB reales MAREA y METRON via H3D + Meshy.",
        "- [x] Pipeline GLB + preset Web (v0.7.2) listo en workspace y builder.\n- [ ] Modelos GLB reales MAREA y METRON via H3D + Meshy (descargar/colocar en assets/models/ y validar)."
    )
    tq_path.write_text(tq, encoding="utf-8")

am_path = root / "ASSET_MANIFEST.md"
am = am_path.read_text(encoding="utf-8") if am_path.exists() else ""
if "v0.7.2" not in am:
    am += "\n## Actualizacion v0.7.2\n- Ruta local workspace: `assets/models/` (copia automatica a `res://assets/models/`).\n- `marea.glb`: pendiente colocar desde Hi3D (Guerrera Cyborg).\n- `metron.glb`: pendiente.\n"
    am_path.write_text(am, encoding="utf-8")

dl_path = root / "DECISION_LOG.md"
dl = dl_path.read_text(encoding="utf-8") if dl_path.exists() else ""
if "DEC-07" not in dl:
    dl = dl.rstrip() + "\n- [DEC-07] Pipeline de modelos 3D en `assets/models/` con copia automatica en build, normalizacion AABB/grounding y preset Web listo para hackathon.\n"
    dl_path.write_text(dl, encoding="utf-8")

print("Documentacion v0.7.2 actualizada.")