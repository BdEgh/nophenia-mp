@tool
class_name GiftInteractable
extends Node3D

var i_scene = load(get_script().resource_path.get_base_dir().path_join("../patches/patched_interactable.tscn"))

@onready var items := [$moving_object/gift_for_u/gift_1, $moving_object/gift_for_u/gift_2, $moving_object/gift_for_u/gift_3, $moving_object/gift_for_u/gift_4, $moving_object/gift_for_u/gift_5]
@onready var gift: Node3D = %gift_for_u
@onready var glow_1: MeshInstance3D = %glow_1
@onready var glow_2: MeshInstance3D = %glow_2
@onready var omni_light_3d: OmniLight3D = %omni_light_3d

@export var contains: Resource
@export var selected := 0:
    set(v):
        selected = v
        if is_node_ready():
            _replace_model()

func _replace_model():
    
    for i in items.size():
        var enabled := (selected == i)
        items[i].visible = enabled
        if enabled:
            add_interactable_to(items[i])
        else:
            var inter = items[i].get_node_or_null("patched_interactable")
            if inter: inter.queue_free()

func add_interactable_to(m: MeshInstance3D):
    if not i_scene: return
    
    var inter: Area3D = i_scene.instantiate()
    inter._id = 67
    inter.voices = false
    inter.gift_root = self
    m.add_child(inter)

func taken():
    var mp = get_tree().get_first_node_in_group("mp")
    var ar: Array = mp.mp_cfg.collected
    if ar.find(contains) == -1: mp.mp_cfg.collected.append(contains)
    
    await create_tween().tween_property(gift,"scale",Vector3.ONE * 0.5,0.2).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_IN).finished
    var t := create_tween()
    t.tween_property(gift,"scale",Vector3.ONE * 0,0.1).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_IN)
    
    glow_1.material_override = glow_1.get_active_material(0).duplicate(true)
    glow_2.material_override = glow_2.get_active_material(0).duplicate(true)
    t.parallel().tween_property(glow_1.material_override,"shader_parameter/albedo",Color("d1c5b300"),0.2)
    t.parallel().tween_property(glow_2.material_override,"shader_parameter/albedo",Color("d1c5b300"),0.2)
    t.parallel().tween_property(omni_light_3d,"light_energy",0.0, 0.2)
    await t.set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN_OUT).finished
    
    self.queue_free()
    mp.collectable.show_counter_temp()

func _ready() -> void:
    _replace_model()
    var mp = get_tree().get_first_node_in_group("mp")
    if not OS.has_feature("editor"):
        var ar: Array = mp.mp_cfg.collected
        if ar.find(contains) != -1:
            self.queue_free()
