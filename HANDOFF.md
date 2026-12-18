# HANDOFF.md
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
