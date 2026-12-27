extends Control

@onready var chat_container = %ChatContainer
@onready var message_input = %MessageInput
@onready var scroll_container = %ScrollContainer

var chat_bubble_scene = load(get_script().resource_path.get_base_dir() + "/chat_bubble.tscn")
var emoji_scene = load(get_script().resource_path.get_base_dir() + "/emoji.tscn")
var emoji_button_scene = load(get_script().resource_path.get_base_dir() + "/emoji_button.tscn")
@export var client: Node:
    set(value):
        if value == client:
            return
        _disconnect_client()
        client = value
        _connect_client()

var toggling := false
var emoji_prefix_regex := RegEx.new()
var emoji_dir: String = get_script().resource_path.get_base_dir() + "/emoji"
var emoji = load(emoji_dir.get_base_dir() + "/chat_emoji.gd").get_shared(emoji_dir)
var emoji_popup: Control = null
var emoji_prefix = null
var emoji_timer: Timer

func _ready() -> void:
    %ClearButton.modulate.a = 0.5
    emoji_timer = Timer.new()
    emoji_timer.wait_time = 0.3
    emoji_timer.one_shot = true
    emoji_timer.timeout.connect(_on_emoji_timer_timeout)
    add_child(emoji_timer)
    emoji_prefix_regex.compile(":([a-z0-9_]*)$")
    message_input.text_changed.connect(_on_input_changed)
    visible = false

func _connect_client() -> void:
    if client == null or client.player_message.is_connected(_on_player_message):
        return
    client.player_message.connect(_on_player_message)

func _disconnect_client() -> void:
    if client == null or not client.player_message.is_connected(_on_player_message):
        return
    client.player_message.disconnect(_on_player_message)

func _trailing_prefix():
    var m = emoji_prefix_regex.search(message_input.text)
    @warning_ignore("incompatible_ternary")
    return m.get_string(1) if m != null else null

func _on_emoji_timer_timeout() -> void:
    if _trailing_prefix() == emoji_prefix:
        _open_emoji_window(emoji_prefix)

func _on_input_changed(_text: String) -> void:
    var prefix = _trailing_prefix()
    if prefix == null:
        emoji_prefix = null
        emoji_timer.stop()
        _close_emoji_window()
    elif prefix != emoji_prefix:
        emoji_prefix = prefix
        emoji_timer.start()
        _close_emoji_window()

func _pick_emoji(emoji_name: String) -> void:
    var m = emoji_prefix_regex.search(message_input.text)
    var text = message_input.text.substr(0, m.get_start()) if m else message_input.text
    text += ":%s:" % emoji_name
    message_input.text = text
    message_input.caret_column = text.length()
    emoji_prefix = null
    _close_emoji_window()
    message_input.grab_focus()

func _open_emoji_window(prefix: String) -> void:
    var paths = emoji.paths
    var names := []
    for emoji_name in paths:
        if emoji_name.contains(prefix) or prefix.length() == 0:
            names.append(emoji_name)
    if names.is_empty():
        return
    names.sort()
    _close_emoji_window()
    emoji_popup = emoji_scene.instantiate()
    add_child(emoji_popup)
    var v_box = emoji_popup.get_node("scroll_container/v_box_container")
    for emoji_name in names:
        var button = emoji_button_scene.instantiate()
        button.get_node("emoji/icon").texture = load(paths[emoji_name])
        button.get_node("emoji/name").text = ":%s:" % emoji_name
        button.pressed.connect(_pick_emoji.bind(emoji_name))
        v_box.add_child(button)
    if emoji_popup:
        var rect = message_input.get_global_rect()
        var font = message_input.get_theme_font("font")
        var font_size = message_input.get_theme_font_size("font_size")
        var caret_x = min(font.get_string_size(message_input.text, 0, -1, font_size).x, 128)
        emoji_popup.global_position = Vector2(rect.position.x + caret_x, rect.position.y - emoji_popup.size.y - 15)

func _close_emoji_window() -> void:
    if emoji_popup:
        emoji_popup.queue_free()
        emoji_popup = null

func _input(event):
    if event is InputEventKey and event.pressed and !event.echo:
        if !visible and (event.keycode == KEY_T or event.keycode == KEY_ENTER):
            var nia: player = get_tree().get_first_node_in_group("player")
            if not nia or nia.is_paused:
                return
            toggle_chat()
        elif visible and event.keycode == KEY_ESCAPE:
            toggle_chat()
            get_viewport().set_input_as_handled()

var toggled_from_ui := false
func toggle_chat(from_ui: bool = false):
    if toggling:
        return
    
    toggling = true
    var camera = get_tree().get_first_node_in_group("player").get_node("cam_box/cam_arm/cam_arm_fix/view")
    
    if !visible:
        toggled_from_ui = from_ui
        if not toggled_from_ui:
            _set_player_input_enabled(false)
            game.find("pause_menu")._open_cooldown = true
            Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
        visible = true
        if not toggled_from_ui:
            var cam_arm = get_tree().get_first_node_in_group("player").get_node("cam_box/cam_arm")
            var move_multiplier = (cam_arm.spring_length - 1.2) / 2 + 1.0
            _animate_camera(camera, -0.65 * move_multiplier)
        await create_tween().tween_property(self, "modulate:a", 1.0, 0.2).from(0.0).set_trans(Tween.TRANS_CIRC).finished
        message_input.grab_focus()
    else:
        if not toggled_from_ui:
            game.find("pause_menu")._open_cooldown = false
            Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
        if not toggled_from_ui:
            _animate_camera(camera, 0.0)
        await close_chat()
        if not toggled_from_ui:
            _set_player_input_enabled(true)
    
    toggling = false
    %ClearContainer.visible = false

func close_chat():
    emoji_prefix = null
    _close_emoji_window()
    message_input.release_focus()
    await create_tween().tween_property(self, "modulate:a", 0.0, 0.2).from(1.0).set_trans(Tween.TRANS_CIRC).finished
    visible = false

func _set_player_input_enabled(enabled: bool) -> void:
    get_tree().get_first_node_in_group("player").set_process_unhandled_input(enabled)
    get_tree().get_first_node_in_group("player").is_paused = not enabled
    if !enabled:
        get_tree().get_first_node_in_group("player").velocity = Vector3.ZERO
        var anim_tree = get_tree().get_first_node_in_group("player").get_node_or_null("anim_tree")
        if anim_tree:
            anim_tree.set("parameters/idle_walk_run/blend_position", Vector2.ZERO)

func _animate_camera(camera: Node3D, target_x: float):
    create_tween().tween_property(camera, "position:x", target_x, 0.4).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)

func add_message(text: String, sender: String = "You"):
    if sender == "You":
        audio.play_snd(game.loadres("phone_keypad_short"), -1, 0.6, "snd")
    var bubble = chat_bubble_scene.instantiate()
    
    chat_container.add_child(bubble)
    bubble.set_message(emoji.unwrap(text), sender)

func _on_player_message(player_id: int, message: String, player_name: String) -> void:
    if message.begins_with("DO:"):
        return
    
    var sender_name = player_name if player_name != "" else str(player_id)
    var was_at_bottom = _is_scrolled_to_bottom()
    add_message(message, sender_name)
    if was_at_bottom:
        _scroll_to_bottom()

func _is_scrolled_to_bottom() -> bool:
    var v_scroll = scroll_container.get_v_scroll_bar()
    return scroll_container.scroll_vertical >= int(v_scroll.max_value - v_scroll.page) - 4

func _scroll_to_bottom() -> void:
    await get_tree().create_timer(0.1).timeout
    scroll_container.scroll_vertical = int(scroll_container.get_v_scroll_bar().max_value)

func _replace_here_tag(text):
    var active = game.active_stage
    if not active:
        return null
    var _stage = get_tree().current_scene.scene_file_path.get_file().get_basename()
    return text.replace("[here]", "[url=s=%s]%s[/url]" % [_stage, game.active_stage.name])

func _send_message():
    var text: String = message_input.text.strip_edges()
    text = _replace_here_tag(text)
    if text.is_empty():
        return
    
    message_input.text = ""
    if client:
        client.send_chat_message(text)
        add_message(text, "You")
    else:
        print("cannot send message - client not found")
    
    _scroll_to_bottom()
    _close_emoji_window()

func _on_send_button_pressed() -> void:
    _send_message()

func _on_message_input_text_submitted(_new_text: String) -> void:
    _send_message()

func _on_clear_button_pressed() -> void:
    %ClearContainer.visible = not %ClearContainer.visible

func _on_clear_yes_pressed() -> void:
    for child: Node in chat_container.get_children():
        child.queue_free()
    %ClearContainer.visible = false

func _on_clear_no_pressed() -> void:
    %ClearContainer.visible = false

func _on_clear_button_mouse_entered() -> void:
    %ClearButton.modulate.a = 1.0

func _on_clear_button_mouse_exited() -> void:
    %ClearButton.modulate.a = 0.5
