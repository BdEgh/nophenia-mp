extends Node3D

@onready var light: OmniLight3D = $flame/light
@onready var noise := FastNoiseLite.new()
@onready var flame: MeshInstance3D = $flame

func _ready() -> void:
    noise.seed = randi()

func _process(_d: float) -> void:
    var value := noise.get_noise_1d(Time.get_ticks_msec() * 0.01 + 0.5)
    var energy_remapped = clamp(remap(value, -0.2, 0.6, 0.2, 0.5), 0.2, 0.6)
    var alpha_remapped = remap(value, -0.2, 0.6, 0.5, 0.9)
    light.light_energy = energy_remapped
    flame.get_active_material(0).set_shader_parameter("alpha", alpha_remapped)
    #print(light.light_energy)
    #print("alpha: ", alpha_remapped)
