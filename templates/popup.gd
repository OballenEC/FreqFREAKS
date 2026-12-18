extends Label3D

var life: float = 0.75
var rise_speed: float = 1.8

static func spawn(parent: Node, world_pos: Vector3, txt: String, col: Color, fsize: int = 40) -> void:
    if parent == null or not is_instance_valid(parent):
        return
    var script := load("res://popup.gd")
    if script == null:
        return
    var p := Label3D.new()
    p.set_script(script)
    p.text = txt
    p.modulate = col
    p.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    p.no_depth_test = true
    p.outline_size = 10
    p.font_size = fsize
    p.pixel_size = 0.0052
    parent.add_child(p)
    p.global_position = world_pos

func _ready() -> void:
    add_to_group("popups")
    if modulate.a <= 0.01:
        modulate = Color(1, 1, 1, 1)

func _process(delta: float) -> void:
    life -= delta
    global_position.y += rise_speed * delta
    var k: float = clampf(life / 0.75, 0.0, 1.0)
    modulate.a = k
    if life <= 0.0:
        queue_free()