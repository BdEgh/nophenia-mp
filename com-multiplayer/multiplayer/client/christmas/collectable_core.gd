extends Control

@onready var item_ui: Node3D = %item_ui
@onready var text: Control = %text

var total_count := 5 # todo
var c_tween: Tween
var cur_idx := 0

func _ready() -> void:
    _calc_total_count()

func iterate(index = null):
    var mp = get_tree().get_first_node_in_group("mp")
    var ar: Array = mp.mp_cfg.collected
    if ar.size() == 0: return
    
    if index != null:
        cur_idx = index
    if cur_idx < 0:
        cur_idx = ar.size() - 1
    if ar.size() <= cur_idx:
        cur_idx = 0
    return ar[cur_idx]

func show_collectable(index = null):
    self.visible = true
    
    var res: Resource = iterate(index)
    item_ui.instantiate_item(res.item)
    await show_text("Author: %s" % res.author)

func prev():
    item_ui.remove(item_ui.current_item, Vector2(15., 0.))
    var res = iterate(cur_idx - 1)
    item_ui.instantiate_item(res.item, Vector2(-15., 0.))

func next():
    item_ui.remove(item_ui.current_item, Vector2(-15., 0.))
    var res = iterate(cur_idx + 1)
    item_ui.instantiate_item(res.item, Vector2(15., 0.))

func show_text(t: String):
    %text.text = t
    %text.visible = true
    await create_tween().tween_property( %text, "modulate:a", 1.0, 0.6).from(0.0).finished

func hide_collectable():
    item_ui.remove(item_ui.current_item)
    await hide_text()
    self.visible = false

func hide_text(time: float = 1.):
    await create_tween().tween_property( %text, "modulate:a", 0.0, time).finished
    %text.visible = false

func show_counter_temp():
    var mp = get_tree().get_first_node_in_group("mp")
    var ar: Array = mp.mp_cfg.collected
    var current_count := ar.size()
    %counter.text = "[shake rate=8.0]%d/%d" % [current_count, total_count]
    %counter.visible = true
    if not c_tween:
        c_tween = create_tween()
        c_tween.tween_property( %counter, "modulate:a", 1.0, 0.6).from(0.0)
        await c_tween.tween_property( %counter, "modulate:a", 0.0, 2.0).set_delay(5.0).finished
        c_tween = null
        %counter.visible = false

var toggling := false
func toggle():
    if toggling: return
    
    toggling = true
    if self.visible:
        await hide_collectable()
    else:
        await show_collectable()
    toggling = false

func _input(event):
    if event is InputEventKey and event.is_pressed():
        if event.keycode == KEY_G:
            toggle()
        if event.keycode == KEY_Q:
            prev()
        if event.keycode == KEY_E:
            next()

func _calc_total_count():
    # todo
    # iterate through all patch scenes, count gift interactable nodes
    pass
