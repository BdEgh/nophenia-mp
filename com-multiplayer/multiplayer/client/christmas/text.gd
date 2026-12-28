extends Control

@export var text: String :
    set(t):
        text = t
        if is_node_ready():
            set_text(t)
        
func set_text(t: String) -> void:
    for c in get_children():
        c.text = t

func _ready() -> void:
    set_text(text)
