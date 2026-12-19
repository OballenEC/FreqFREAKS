## v0.7.3 - Camara Arena Brawler, Vestidor Industrial/Oculto e Integracion GLB
- Camara brawler dinamica (Def Jam / Tom & Jerry Xbox style) con zoom, seguimiento y FOV punch.
- `templates/arena_dressing.gd` con arquitectura industrial, diagramas ocultos y paleta funcional.
- Preparado `assets/models/marea.glb` con normalizacion AABB y respaldo procedural.

## v0.7.2 - Pipeline GLB, Normalizacion y Preset Web
- Carpetas `assets/models/` en workspace y copia automatica al proyecto Godot desde `build_project.py`.
- Helpers de normalizacion AABB/grounding/rotacion en `player.gd` para GLB de Hi3D/Meshy.
- `export_presets.cfg` Web y script `export_web.py` agregados.

## v0.7.1 - Pausa tactica, Ayuda y Rango de combate
- Autoload PauseUI: pausa con P/Esc, reinicio con R, menu con M, overlay de ayuda con H.
- Telemetry: compute_combat_grade() y campos combat_grade / combat_score en JSON v1.
- Combat Lab: muestra RANGO DE COMBATE y consejos de Pausa/Ayuda.
## v0.7.0 - Impacto Hackathon: BGM Industrial, Combat Lab y Popups
- BGM procedural 120 BPM con capa reactiva a RESONANCIA/BERSERK (sfx.gd).
- Panel COMBAT LAB // POST-MATCH ANALYSIS con metricas y ADAPTIVE TRAINING determinista (hud_telemetry.gd).
- JSON v1 incluye training_notes.
- Popups flotantes de combate (popup.gd) en jugador y Freaks.
- Avatar biomecanico procedural si no hay GLB + autoplay de animacion en GLB cargado.
## v0.6.3 - Fix victoria por DoT/objetos + Limites de Arena + Objetivos
- remove_from_group antes de on_freak_defeated + _check_phase_end en on_freak_defeated.
- Victoria directa en Fase 3 al morir el Jefe.
- Objetivo visible en HUD por fase.
- Paredes invisibles LimitesArena en las 3 arenas.

## v0.6.2 - Reparacion player.gd y derrota por caida
- Reemplazo completo de templates/player.gd con indentacion limpia (fix parse error linea 602).
- Deteccion de caida (y < -14) como derrota + auto-reinicio en 4s.
- Cartel de derrota con cuenta atras.

## v0.6.1 - Polish visual y legibilidad de combate
- Fix solape HUD superior con Resonance Scanner (autowrap y ancho 790px).
- Overlay Victoria/Derrota con contorno, autowrap y ruta corta.
- Anillos ambientales alejados al perimetro de la arena.
- Apendices biomecanicos por clase de Freak (aletas, hombreras, orbe orbital, halo/espinas).
- BlockFX visible al bloquear con C y destello dorado en Parada Perfecta.
# CHANGELOG.md
## v0.6.0 - Continuidad estructural, stats reales, Resonance Remix y cierre limpio
- Fix add_child en _ready (setup visual diferido) y limpieza _exit_tree.
- Autoload RunState: conserva INTEGRIDAD, RESONANCIA, INERCIA y Combo max entre fases.
- CharacterDB aplicado a combate (velocidad, alcance, defensa, potencia).
- Dossier ampliado a 7 personajes con navegacion <- / ->.
- Resonance Remix (X): absorbe firma de Freaks y ejecuta Eco Cinetico / Ancla de Masa / Orbes Armonicos.
- Thermal Lockout 2.5s al sobrecalentar 100%.
- Cierre de ventana controlado (NOTIFICATION_WM_CLOSE_REQUEST).

## v0.5.2 - Defensa, estilos MAREA/METRON y ambiente
- Bloqueo C, Parada Perfecta, Inertia Bloom, Dead Timing, aura y anillos ambientales.