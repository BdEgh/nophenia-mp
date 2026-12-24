extends Node

var patched_interactable_res := load(get_script().resource_path.get_base_dir() + "/patched_interactable.gd")

func _ready() -> void:
    _patch_beach()
    _find_interactable(get_tree().root)
    var date = Time.get_date_dict_from_system()
    #if [Time.MONTH_DECEMBER, Time.MONTH_JANUARY].has(date.month):
    #    _add_christmas_stuff()

func _add_christmas_stuff() -> void:
    var current_scene: String = game.active_stage.scene_file_path.get_file()
    var patches_dir: String = get_script().resource_path.get_base_dir().path_join("../christmas/stage_patches/")
    var patched_file_path = patches_dir.path_join(current_scene)
    if FileAccess.file_exists(patched_file_path):
        var overrides = load(patched_file_path).instantiate()
        game.active_stage.add_child(overrides)

# :emiwaHmph:
func _patch_beach():
    if game.active_stage.stage_name == "world_beach":
        var flies = game.active_stage.get_node("particle_flies")
        if flies:
            flies.visible = false
        var bucket = game.active_stage.get_node("beach/bucket")
        if bucket != null:
            var hidden = StandardMaterial3D.new()
            hidden.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
            hidden.albedo_color = Color(0, 0, 0, 0)
            for i in bucket.get_surface_override_material_count():
                if bucket.get_active_material(i).resource_name == "flesh":
                    bucket.set_surface_override_material(i, hidden)

func _find_interactable(node: Node) -> void:
    _try_patch_interactable(node)
    for child in node.get_children():
        _find_interactable(child)

func _try_patch_interactable(node: Node) -> bool:
    if node is interactable:
        var properties_to_keep = [
            "_to_stage", "_to_entrance", "is_trigger",
            "uninteractable", "is_random", "_id",
            "_interact_sfx", "_highlight_mesh", "_offset",
            "_offset_rot", "voices"
        ]
        var backup_data = {}
        for prop in properties_to_keep:
            backup_data[prop] = node.get(prop)
        node.set_script(patched_interactable_res)
        for prop in backup_data:
            node.set(prop, backup_data[prop])
        return true
    return false
