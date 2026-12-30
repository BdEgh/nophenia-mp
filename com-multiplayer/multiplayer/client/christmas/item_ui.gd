extends Node3D

var skeleton_scene = load(get_script().resource_path.get_base_dir().path_join("skeleton_3d.tscn"))

@onready var light: OmniLight3D = %light
@onready var cam: Camera3D = %cam
@onready var item_holder: Node3D = %item_holder
var current_item: Node3D

func instantiate_item(i_raw: PackedScene, dir: Vector2 = Vector2(0., -12.)) -> void:
    var cur = skeleton_scene.instantiate()
    current_item = cur
    item_holder.add_child(cur)
    motion_from(cur, dir)
    cur.add_attachment(i_raw.instantiate())

func remove(item, dir: Vector2 = Vector2(0., 12.)):
    if item: await motion_to(item, dir)
    if item: item.queue_free()

func motion_from(item: Node3D, dir: Vector2):
    var rand_offset = randf_range(-3., 3.)
    if dir.x == 0: dir.x = rand_offset
    if dir.y == 0: dir.y = rand_offset
    await create_tween().tween_property(item, "global_position", Vector3.ZERO, 0.3) \
        .from(Vector3(dir.x, dir.y, randf_range(-5., 0.))).set_trans(Tween.TRANS_SINE).finished

func motion_to(item: Node3D, dir: Vector2):
    var rand_offset = randf_range(-3., 3.)
    if dir.x == 0: dir.x = rand_offset
    if dir.y == 0: dir.y = rand_offset
    await create_tween().tween_property(item, "global_position", Vector3(dir.x, dir.y, randf_range(-5., 0.)), 0.3) \
        .set_trans(Tween.TRANS_SINE).finished

func _physics_process(_delta: float) -> void:
    var proj = cam.project_position(game.mouse_position(), 10)
    light.position.x = proj.x
    light.position.y = proj.y
    
    var _sens: Vector2 = Vector2(0.04, 0.03)
    var _mouse: Vector2 = game.mouse_position()
    var _cam_project: Vector2 = cam.unproject_position(%center.global_position)
    item_holder.rotation_degrees = lerp(item_holder.rotation_degrees,
        Vector3(
            84 + (((_mouse.y) * _sens.y) - _cam_project.y * _sens.y),
            (((_mouse.x) * _sens.x) - _cam_project.x * _sens.x),
            0
        ), 0.18)
    item_holder.rotation_degrees.y = clamp(item_holder.rotation_degrees.y, -24.0, 24.0)
