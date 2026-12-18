# CURRENT_STATE.md
## v0.7.2 (Pipeline GLB + Normalizacion + Web Export Preset)
- Workspace `assets/models/` creado con `.gitkeep` y `MODELS_README.md`.
- `build_project.py` sincroniza automaticamente `assets/models/*.glb` al proyecto Godot y escribe `export_presets.cfg` (preset Web).
- `templates/player.gd`: helpers `_compute_node_aabb` y `_normalize_glb_avatar` (escala por AABB a 1.75m, grounding Y=0, centrado XZ, rotacion Y configurable).
- `export_web.py` listo para exportacion Web headless hackathon.
- Git remoto activo: https://github.com/OballenEC/FreqFREAKS.git (main + tags v0.7.1 / v0.7.2).
- Resto v0.7.1 intacto: PauseUI, Grade S/A/B/C/D, BGM 120 BPM, Combat Lab, Popups, RunState, Dossier 7 fichas, Remix X, Thermal Lockout, 3 fases.
