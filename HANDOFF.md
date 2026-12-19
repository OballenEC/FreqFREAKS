# HANDOFF.md
## Estado al cierre (v0.7.3)
- Implementada camara Arena Brawler y vestidor industrial/oculto (`arena_dressing.gd`) alineado al documento de direccion de arte.
- `marea.glb` (Guerrera Cyborg Hi3D) listo para colocarse en `assets/models/marea.glb` y ser copiado por `build_project.py`.
- Repositorio remoto actualizado con tag `v0.7.3`.

## Pruebas
- `python build_project.py --run` ejecutado.
- Validar en pantalla: camara sigue al Freak mas cercano, FOV punch en golpes, ambiente industrial con luces ambar/cian/magenta y anillos de anomalia, y carga de `marea.glb` si esta presente.

## Siguiente tarea exacta
1. Confirmar `marea.glb` descargado en `assets/models/marea.glb` y ajustar `GLB_ROT_Y_DEG` (0 o 180) y escala si Hi3D exporta en T-pose.
2. Exportar/descargar `metron.glb` y colocarlo en `assets/models/metron.glb`.
3. Probar flujo completo Fase 1 -> 2 -> 3 y ejecutar `python export_web.py`.
