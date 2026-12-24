extends Control

var total_count := 5 # todo
var tween: Tween

func _ready() -> void:
    _calc_total_count()

func show_collectables():
    var mp = get_tree().get_first_node_in_group("mp")
    var ar: Array = mp.mp_cfg.collected
    # todo

func show_counter():
    var mp = get_tree().get_first_node_in_group("mp")
    var ar: Array = mp.mp_cfg.collected
    var current_count := ar.size()
    for c in %counter.get_children():
        c.text = "[shake rate=8.0]%d/%d" % [current_count, total_count]
    %counter.visible = true
    if not tween:
        tween = create_tween()
        tween.tween_property( %counter, "modulate:a", 1.0, 0.6).from(0.0)
        await tween.tween_property( %counter, "modulate:a", 0.0, 2.0).set_delay(5.0).finished
        tween = null
        %counter.visible = false

#func _input(event):
#    if event is InputEventKey and event.is_pressed() and event.keycode == KEY_L:
#        await create_tween().tween_property(%texts, "modulate:a", 0.7, 0.75).set_trans(Tween.TRANS_SINE).finished
#        await create_tween().tween_property(%texts, "modulate:a", 0., 0.75).set_delay(5).set_trans(Tween.TRANS_SINE).finished

func _calc_total_count():
    # todo
    # iterate through all patch scenes, count gift interactable nodes
    pass
