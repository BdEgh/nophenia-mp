@tool
extends Skeleton3D

@onready var bone_attachment_3d: BoneAttachment3D = %bone_attachment_3d

func _ready() -> void:
    clear_bones()
    add_bone("Root")
    add_bone("Tip")
    set_bone_parent(1, 0)
    set_bone_rest(1, Transform3D(Basis(), Vector3(0, 1, 0)))
    reset_bone_poses()

func add_attachment(node: Node3D):
    bone_attachment_3d.add_child(node)
