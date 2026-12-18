extends Node

var active_id: String = "marea"
var order: Array[String] = ["marea", "metron", "el_nudo", "lastre", "glitch", "dr_overlock", "vanta"]

var fighters: Dictionary = {
    "marea": {
        "name": "MAREA",
        "alias": "THE HUMAN RESONATOR",
        "playable": true,
        "empathy": 3,
        "style": "Defensivo y reactivo. Amortigua impactos y almacena inercia para devolverla.",
        "special": "INERTIA BLOOM",
        "special_desc": "Bloquea con C para acumular INERCIA; con 45+ pulsa E para detonar INERTIA BLOOM en area.",
        "physics": "Inercia, amortiguamiento, transferencia de energia, elasticidad.",
        "materials": "Ceramica oscura, caucho gastado, metal oxidado, articulaciones expuestas.",
        "model": "res://models/marea.glb",
        "stats": {"velocidad": 6.0, "alcance": 2.8, "defensa": 1.25, "potencia": 1.0}
    },
    "metron": {
        "name": "METRON",
        "alias": "THE HUMAN INSTRUMENT",
        "playable": true,
        "empathy": -3,
        "style": "Tecnico y preciso. Castiga errores y sincroniza contraataques letales.",
        "special": "DEAD TIMING",
        "special_desc": "Haz PARADA PERFECTA con C justo al recibir el golpe; tu siguiente J/K multiplica dano x2.4.",
        "physics": "Fase, sincronizacion, periodicidad, interferencia.",
        "materials": "Columna mecanica, caja toracica tipo metronomo, soportes asimetricos.",
        "model": "res://models/metron.glb",
        "stats": {"velocidad": 6.8, "alcance": 3.1, "defensa": 0.95, "potencia": 1.15}
    },
    "el_nudo": {
        "name": "EL NUDO",
        "alias": "THE TENSION SAINT",
        "playable": false,
        "empathy": 0,
        "style": "Control espacial mediante tension, fibras y conexiones. Agarre, trampas y movimientos retardados.",
        "special": "NODO CIEGO",
        "special_desc": "Crea conexiones con fibras y libera energia elastica para controlar distancias.",
        "physics": "Tension, elasticidad y deformacion.",
        "materials": "Cuerpo extremadamente delgado, fibras negras tensadas, articulaciones deformadas, abrazaderas industriales.",
        "model": "",
        "stats": {"velocidad": 5.6, "alcance": 3.6, "defensa": 1.0, "potencia": 1.05}
    },
    "lastre": {
        "name": "LASTRE",
        "alias": "THE WEIGHT THAT REMAINED",
        "playable": false,
        "empathy": 2,
        "style": "Combate pesado basado en centro de masa, equilibrio, impulso y transferencia de momento.",
        "special": "PUNTO MUERTO",
        "special_desc": "Transferencia de impulso y cambios de apoyo para desplazar violentamente al adversario.",
        "physics": "Centro de masa, impulso, torque, equilibrio.",
        "materials": "Masa central suspendida en contrapesos articulados, fragmentos de identidad humana entre material industrial.",
        "model": "",
        "stats": {"velocidad": 4.8, "alcance": 2.9, "defensa": 1.4, "potencia": 1.35}
    },
    "glitch": {
        "name": "GLITCH",
        "alias": "THE MISSING FRAME",
        "playable": false,
        "empathy": 1,
        "style": "Desfase temporal aparente, interferencia, enganos, ecos de movimiento y alteracion del ritmo.",
        "special": "FRAME EATER",
        "special_desc": "Movimientos retardados y ataques de eco con ventanas temporales identificables.",
        "physics": "Retardo, interferencia, diferencia de fase, superposicion.",
        "materials": "Silueta humanoide, capas semitransparentes, imagenes residuales, rostro desplazado, fragmentos fotoquimicos.",
        "model": "",
        "stats": {"velocidad": 7.2, "alcance": 2.6, "defensa": 0.9, "potencia": 1.0}
    },
    "dr_overlock": {
        "name": "DR. OVERLOCK",
        "alias": "THE BROKEN ENGINEER",
        "playable": false,
        "empathy": -1,
        "style": "Combate experimental y adaptativo utilizando instrumentos, actuadores y sistemas mecanicos.",
        "special": "CLOSED LOOP",
        "special_desc": "Analiza patrones del adversario y adapta temporalmente sus propios mecanismos.",
        "physics": "Retroalimentacion, control, actuadores, disipacion termica.",
        "materials": "Ingeniero de campo, mecanismos usados, herramientas y actuadores expuestos.",
        "model": "",
        "stats": {"velocidad": 5.8, "alcance": 3.0, "defensa": 1.1, "potencia": 1.1}
    },
    "vanta": {
        "name": "MAESTRO VANTA",
        "alias": "ANTAGONISTA // NULL CHOIR",
        "playable": false,
        "empathy": -5,
        "style": "Obsesivo y calculador. Cancela respuestas resonantes y altera condiciones del combate.",
        "special": "NULL CHOIR",
        "special_desc": "Reduce respuestas resonantes en rangos especificos mediante senales de fase opuesta.",
        "physics": "Cancelacion de fase e interferencia.",
        "materials": "Arquitecto del experimento Harmonic Resonance, presencia precisa y fria.",
        "model": "",
        "stats": {"velocidad": 6.2, "alcance": 3.2, "defensa": 1.15, "potencia": 1.25}
    }
}

func get_fighter(id: String) -> Dictionary:
    if fighters.has(id):
        return fighters[id]
    return fighters["marea"]

func get_active() -> Dictionary:
    return get_fighter(active_id)

func cycle_active() -> String:
    if active_id == "marea":
        active_id = "metron"
    else:
        active_id = "marea"
    return active_id

func index_of(id: String) -> int:
    return order.find(id)