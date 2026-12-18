# Modelos 3D - FREQ//FREAKS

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
