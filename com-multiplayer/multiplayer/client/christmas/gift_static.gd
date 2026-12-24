@tool
class_name GiftStatic
extends Node3D

@onready var items := [$gift_for_u/gift_1, $gift_for_u/gift_2, $gift_for_u/gift_3, $gift_for_u/gift_4, $gift_for_u/gift_5]
@export var selected := 0:
    set(v):
        selected = v
        for i in items.size():
            var enabled := (selected == i)
            items[i].visible = enabled
            var col = items[i].get_node("static_body_3d/collision_shape_3d")
            col.disabled = not enabled

func _ready() -> void:
    selected = selected
