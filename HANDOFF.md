# HANDOFF.md
## Estado al cierre (v0.7.1)
- Implementados pausa tactica (autoload PauseUI), ayuda rapida H y rango de combate S/A/B/C/D en Combat Lab y JSON v1.
- Archivos nuevos/modificados: templates/pause_ui.gd, templates/telemetry.gd, templates/hud_telemetry.gd, build_project.py, docs.

## Pruebas
- python build_project.py --run ejecutado.
- Validar: P/Esc pausa solo en combate; R reinicia, M vuelve a menu; H muestra ayuda; Combat Lab muestra RANGO DE COMBATE; JSON incluye combat_grade y combat_score.

## Siguiente tarea exacta
1. Colocar marea.glb / metron.glb en assets/models/ y validar escala/rotacion/autoplay.
2. Probar Fase 1 -> 2 -> 3 completo con Pausa/Ayuda/Combat Lab.
3. Preparar build/export web hackathon y actualizar HANDOFF_PACK.txt.