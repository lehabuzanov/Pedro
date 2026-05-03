extends Node2D

const VIEWPORT_SIZE := Vector2(1672.0, 941.0)

const ROOM_ONE := 0
const ROOM_TWO := 1
const ROOM_TWO_OPEN := 2
const ROOM_THREE := 3
const ROOM_FOUR := 4

const ROOM_TEXTURES := [
	preload("res://Фон/1.png"),
	preload("res://Фон/2.png"),
	preload("res://Фон/2.1.png"),
	preload("res://Фон/3.png"),
	preload("res://Фон/4.png"),
]

const SPAWN_ROOM_1 := Vector2(836.0, 610.0)
const SPAWN_ROOM_2 := Vector2(365.0, 625.0)
const SPAWN_ROOM_3 := Vector2(835.0, 700.0)
const ROOM_FOUR_ENTRY_X := 130.0
const RIGHT_EDGE_X := VIEWPORT_SIZE.x - 85.0
const DOOR_RECT := Rect2(Vector2(1450.0, 435.0), Vector2(185.0, 230.0))
const DOOR_APPROACH_POINT := Vector2(1535.0, 615.0)
const DOOR_ENTER_DISTANCE := 260.0
const ROOM2_CLOSED_DOOR_RECT := Rect2(Vector2(210.0, 55.0), Vector2(285.0, 420.0))
const ROOM2_OPEN_PASSAGE_RECT := Rect2(Vector2(220.0, 75.0), Vector2(220.0, 405.0))
const ROOM2_DOOR_APPROACH_POINT := Vector2(360.0, 560.0)
const ROOM2_DOOR_INTERACT_DISTANCE := 175.0
const PORTAL_POSITION := VIEWPORT_SIZE * 0.5
const PORTAL_SCALE := 0.92
const PORTAL_PLAYBACK_SPEED := 18.0
const PORTAL_DURATION := 5.0
const MAX_PORTAL_BLUR := 18.0

const WALK_SPEED := 285.0
const PLAYBACK_SPEED := 8.0
const JUMP_PLAYBACK_SPEED := 9.0
const JUMP_DURATION := 0.58
const JUMP_DISTANCE := 185.0
const JUMP_HEIGHT := 135.0
const JUMP_DIRECTION_GRACE := 0.18
const MIN_WALK_Y := 250.0
const MAX_WALK_Y := 865.0
const FAR_SCALE := 0.34
const NEAR_SCALE := 0.62

const BLUR_SHADER_CODE := """
shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform float blur_amount = 0.0;

void fragment() {
	vec2 step_size = SCREEN_PIXEL_SIZE * blur_amount;
	vec4 color = texture(screen_texture, SCREEN_UV) * 0.18;

	color += texture(screen_texture, SCREEN_UV + vec2(step_size.x, 0.0)) * 0.10;
	color += texture(screen_texture, SCREEN_UV - vec2(step_size.x, 0.0)) * 0.10;
	color += texture(screen_texture, SCREEN_UV + vec2(0.0, step_size.y)) * 0.10;
	color += texture(screen_texture, SCREEN_UV - vec2(0.0, step_size.y)) * 0.10;
	color += texture(screen_texture, SCREEN_UV + step_size) * 0.09;
	color += texture(screen_texture, SCREEN_UV - step_size) * 0.09;
	color += texture(screen_texture, SCREEN_UV + vec2(step_size.x, -step_size.y)) * 0.09;
	color += texture(screen_texture, SCREEN_UV + vec2(-step_size.x, step_size.y)) * 0.09;
	color += texture(screen_texture, SCREEN_UV + step_size * 1.8) * 0.04;
	color += texture(screen_texture, SCREEN_UV - step_size * 1.8) * 0.04;
	color += texture(screen_texture, SCREEN_UV + vec2(step_size.x, -step_size.y) * 1.8) * 0.04;
	color += texture(screen_texture, SCREEN_UV + vec2(-step_size.x, step_size.y) * 1.8) * 0.04;

	COLOR = color;
}
"""

const ANIMATION_DATA: Array[Dictionary] = [
	{
		"direction": "down",
		"idle": "res://вниз/На месте вниз.png",
		"walk": [
			"res://вниз/На месте вниз.png",
			"res://вниз/идет вниз 1.png",
			"res://вниз/идет вниз 2.png",
			"res://вниз/идет вниз3.png",
		],
		"jump": [
			"res://вниз/На месте вниз.png",
			"res://вниз/прыжок вниз 1.png",
			"res://вниз/прыжок вниз 2.png",
			"res://вниз/прыжок вниз 3.png",
		],
	},
	{
		"direction": "up",
		"idle": "res://вверх/на месте вверх.png",
		"walk": [
			"res://вверх/на месте вверх.png",
			"res://вверх/идет вверх 1.png",
			"res://вверх/идет вверх 2.png",
			"res://вверх/идет вверх 3.png",
		],
		"jump": [
			"res://вверх/на месте вверх.png",
			"res://вверх/прыжок вверх 1.png",
			"res://вверх/прыжок вверх 2.png",
			"res://вверх/прыжок вверх 3.png",
		],
	},
	{
		"direction": "left",
		"idle": "res://влево/На месте влево.png",
		"walk": [
			"res://влево/На месте влево.png",
			"res://влево/идет влево 1.png",
			"res://влево/идет влево 2.png",
			"res://влево/идет влево 3.png",
		],
		"jump": [
			"res://влево/На месте влево.png",
			"res://влево/прыжок влево 1.png",
			"res://влево/прыжок влево 2.png",
			"res://влево/прыжок влево 3.png",
		],
	},
	{
		"direction": "right",
		"idle": "res://вправо/на месте вправо.png",
		"walk": [
			"res://вправо/на месте вправо.png",
			"res://вправо/идет вправо 1.png",
			"res://вправо/идет вправо 2.png",
			"res://вправо/идет вправо 3.png",
		],
		"jump": [
			"res://вправо/на месте вправо.png",
			"res://вправо/прыжок враво 1.png",
			"res://вправо/прыжок вправо 2.png",
			"res://вправо/прыжок вправо 3.png",
		],
	},
]

var room_index := ROOM_ONE
var facing := "down"
var background: Sprite2D
var cat: AnimatedSprite2D
var blur_rect: ColorRect
var blur_material: ShaderMaterial
var portal: AnimatedSprite2D
var closed_door_outline: Node2D
var open_passage_outline: Node2D
var door_hint: Label
var is_transitioning := false
var portal_elapsed := 0.0
var room_four_spawn_y := 700.0
var is_jumping := false
var was_jump_pressed := false
var jump_elapsed := 0.0
var jump_start_position := Vector2.ZERO
var jump_target_position := Vector2.ZERO
var jump_direction := Vector2.ZERO


func _ready() -> void:
	get_window().size = Vector2i(VIEWPORT_SIZE)
	_setup_input_actions()
	_create_background()
	_create_cat()
	_create_blur_layer()
	_create_portal()
	_create_room_two_interaction_outlines()
	_create_door_hint()
	cat.position = SPAWN_ROOM_1
	_update_cat_scale(1.0)


func _physics_process(delta: float) -> void:
	if is_transitioning:
		_update_portal_blur(delta)
		_play_animation("idle_" + facing)
		_update_cat_scale(delta)
		cat.z_index = int(cat.position.y)
		return

	var input_vector := _get_input_vector()
	var is_moving := input_vector.length_squared() > 0.0
	var walk_in_place := _is_walk_in_place_pressed()
	var jump_pressed := Input.is_action_pressed(&"jump")

	if is_jumping:
		_try_update_jump_direction(input_vector)
		was_jump_pressed = jump_pressed
		_update_jump(delta)
		_update_cat_scale(delta)
		_update_door_hint()
		cat.z_index = int(cat.position.y)
		return

	if jump_pressed and not was_jump_pressed:
		was_jump_pressed = true
		_start_jump(input_vector)
		_update_cat_scale(delta)
		_update_door_hint()
		cat.z_index = int(cat.position.y)
		return

	was_jump_pressed = jump_pressed

	if is_moving:
		facing = _facing_from_input(input_vector)
		_play_animation("walk_" + facing)
		if not walk_in_place:
			cat.position += input_vector.normalized() * WALK_SPEED * delta
			_clamp_cat_position()
			_try_start_room_four_edge_transition(input_vector)
	else:
		_play_animation("idle_" + facing)

	_update_cat_scale(delta)
	_update_door_hint()
	cat.z_index = int(cat.position.y)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			if _can_enter_house() and DOOR_RECT.has_point(event.position):
				_start_portal_transition(ROOM_TWO)
			elif _can_open_room_two_door() and ROOM2_CLOSED_DOOR_RECT.has_point(event.position):
				_open_room_two_door()
			elif _can_enter_room_three() and ROOM2_OPEN_PASSAGE_RECT.has_point(event.position):
				_start_portal_transition(ROOM_THREE)


func _setup_input_actions() -> void:
	_ensure_key_action(&"move_left", [KEY_LEFT, KEY_A])
	_ensure_key_action(&"move_right", [KEY_RIGHT, KEY_D])
	_ensure_key_action(&"move_up", [KEY_UP, KEY_W])
	_ensure_key_action(&"move_down", [KEY_DOWN, KEY_S])
	_ensure_key_action(&"jump", [KEY_SPACE])
	_ensure_key_action(&"walk_in_place", [KEY_CTRL])


func _ensure_key_action(action_name: StringName, keycodes: Array[int]) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name)

	for keycode: int in keycodes:
		var has_key := false
		for event: InputEvent in InputMap.action_get_events(action_name):
			if event is InputEventKey and event.keycode == keycode:
				has_key = true
				break

		if not has_key:
			var key_event := InputEventKey.new()
			key_event.keycode = keycode
			InputMap.action_add_event(action_name, key_event)


func _create_background() -> void:
	background = Sprite2D.new()
	background.name = "Background"
	background.centered = false
	background.texture = ROOM_TEXTURES[0]
	background.z_index = -100
	add_child(background)


func _create_cat() -> void:
	cat = AnimatedSprite2D.new()
	cat.name = "Cat"
	cat.sprite_frames = _build_sprite_frames()
	cat.animation = "idle_down"
	cat.play()
	add_child(cat)


func _create_blur_layer() -> void:
	var shader := Shader.new()
	shader.code = BLUR_SHADER_CODE

	blur_material = ShaderMaterial.new()
	blur_material.shader = shader
	blur_material.set_shader_parameter("blur_amount", 0.0)

	blur_rect = ColorRect.new()
	blur_rect.name = "PortalBlur"
	blur_rect.position = Vector2.ZERO
	blur_rect.size = VIEWPORT_SIZE
	blur_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	blur_rect.material = blur_material
	blur_rect.visible = false
	blur_rect.z_index = 850
	add_child(blur_rect)


func _create_portal() -> void:
	portal = AnimatedSprite2D.new()
	portal.name = "Portal"
	portal.sprite_frames = _build_portal_frames()
	portal.animation = "open"
	portal.position = PORTAL_POSITION
	portal.scale = Vector2.ONE * PORTAL_SCALE
	portal.visible = false
	portal.z_index = 900
	add_child(portal)


func _create_room_two_interaction_outlines() -> void:
	closed_door_outline = _build_outline_node(
		"ClosedDoorOutline",
		_build_arch_points(Vector2(221.0, 461.0), Vector2(481.0, 461.0), 181.0, 35.0, 18),
		true
	)
	open_passage_outline = _build_outline_node(
		"OpenPassageOutline",
		_build_arch_points(Vector2(226.0, 458.0), Vector2(428.0, 458.0), 186.0, 82.0, 18),
		false
	)
	add_child(closed_door_outline)
	add_child(open_passage_outline)
	_set_room_two_outlines_visible(false, false)


func _build_outline_node(node_name: String, points: PackedVector2Array, close_shape: bool) -> Node2D:
	var container := Node2D.new()
	container.name = node_name
	container.z_index = 820

	var glow := Line2D.new()
	glow.name = "Glow"
	glow.points = points
	glow.closed = close_shape
	glow.width = 12.0
	glow.default_color = Color(1.0, 1.0, 1.0, 0.24)
	glow.joint_mode = Line2D.LINE_JOINT_ROUND
	glow.begin_cap_mode = Line2D.LINE_CAP_ROUND
	glow.end_cap_mode = Line2D.LINE_CAP_ROUND
	container.add_child(glow)

	var line := Line2D.new()
	line.name = "Line"
	line.points = points
	line.closed = close_shape
	line.width = 3.0
	line.default_color = Color(1.0, 1.0, 1.0, 0.82)
	line.joint_mode = Line2D.LINE_JOINT_ROUND
	line.begin_cap_mode = Line2D.LINE_CAP_ROUND
	line.end_cap_mode = Line2D.LINE_CAP_ROUND
	container.add_child(line)

	return container


func _build_arch_points(left_bottom: Vector2, right_bottom: Vector2, side_top_y: float, arch_top_y: float, arc_steps: int) -> PackedVector2Array:
	var points := PackedVector2Array()
	var center_x := (left_bottom.x + right_bottom.x) * 0.5
	var radius_x := absf(right_bottom.x - left_bottom.x) * 0.5
	var radius_y := side_top_y - arch_top_y

	points.append(left_bottom)
	points.append(Vector2(left_bottom.x, side_top_y))

	for index: int in range(arc_steps + 1):
		var t := PI - (PI * float(index) / float(arc_steps))
		points.append(Vector2(center_x + cos(t) * radius_x, side_top_y - sin(t) * radius_y))

	points.append(Vector2(right_bottom.x, side_top_y))
	points.append(right_bottom)
	return points


func _set_room_two_outlines_visible(show_closed_door: bool, show_open_passage: bool) -> void:
	closed_door_outline.visible = show_closed_door
	open_passage_outline.visible = show_open_passage


func _build_sprite_frames() -> SpriteFrames:
	var sprite_frames := SpriteFrames.new()
	if sprite_frames.has_animation("default"):
		sprite_frames.remove_animation("default")

	for animation_info: Dictionary in ANIMATION_DATA:
		var direction: String = String(animation_info["direction"])
		var idle_path: String = String(animation_info["idle"])
		var walk_paths: Array = animation_info["walk"]
		var jump_paths: Array = animation_info["jump"]
		var idle_animation: StringName = StringName("idle_" + direction)
		var walk_animation: StringName = StringName("walk_" + direction)
		var jump_animation: StringName = StringName("jump_" + direction)

		sprite_frames.add_animation(idle_animation)
		sprite_frames.add_frame(idle_animation, load(idle_path))
		sprite_frames.set_animation_loop(idle_animation, true)
		sprite_frames.set_animation_speed(idle_animation, 1.0)

		sprite_frames.add_animation(walk_animation)
		for frame_path: String in walk_paths:
			sprite_frames.add_frame(walk_animation, load(frame_path))
		sprite_frames.set_animation_loop(walk_animation, true)
		sprite_frames.set_animation_speed(walk_animation, PLAYBACK_SPEED)

		sprite_frames.add_animation(jump_animation)
		for frame_path: String in jump_paths:
			sprite_frames.add_frame(jump_animation, load(frame_path))
		sprite_frames.set_animation_loop(jump_animation, false)
		sprite_frames.set_animation_speed(jump_animation, JUMP_PLAYBACK_SPEED)

	return sprite_frames


func _build_portal_frames() -> SpriteFrames:
	var sprite_frames := SpriteFrames.new()
	if sprite_frames.has_animation("default"):
		sprite_frames.remove_animation("default")

	var animation_name := StringName("open")
	var frame_paths: Array[String] = [
		"res://Портал/портал 1.png",
		"res://Портал/портал 2.png",
		"res://Портал/портал 3.png",
		"res://Портал/портал 4.png",
	]

	sprite_frames.add_animation(animation_name)
	for frame_path: String in frame_paths:
		sprite_frames.add_frame(animation_name, load(frame_path))
	sprite_frames.set_animation_loop(animation_name, true)
	sprite_frames.set_animation_speed(animation_name, PORTAL_PLAYBACK_SPEED)
	return sprite_frames


func _create_door_hint() -> void:
	door_hint = Label.new()
	door_hint.name = "DoorHint"
	door_hint.text = "Войти"
	door_hint.position = Vector2(1422.0, 388.0)
	door_hint.size = Vector2(230.0, 62.0)
	door_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	door_hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	door_hint.visible = false
	door_hint.z_index = 1000
	door_hint.add_theme_font_size_override("font_size", 42)
	door_hint.add_theme_color_override("font_color", Color(0.55, 0.31, 0.13))
	door_hint.add_theme_color_override("font_outline_color", Color(1.0, 0.91, 0.72, 0.95))
	door_hint.add_theme_constant_override("outline_size", 8)
	door_hint.add_theme_color_override("font_shadow_color", Color(0.32, 0.18, 0.08, 0.35))
	door_hint.add_theme_constant_override("shadow_offset_x", 2)
	door_hint.add_theme_constant_override("shadow_offset_y", 2)
	add_child(door_hint)


func _get_input_vector() -> Vector2:
	return Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")


func _is_walk_in_place_pressed() -> bool:
	return Input.is_action_pressed(&"walk_in_place")


func _facing_from_input(input_vector: Vector2) -> String:
	if input_vector.x > 0.0:
		return "right"
	if input_vector.x < 0.0:
		return "left"
	if input_vector.y < 0.0:
		return "up"
	return "down"


func _play_animation(animation_name: String) -> void:
	if cat.animation != animation_name:
		cat.play(animation_name)


func _clamp_cat_position() -> void:
	cat.position.x = clampf(cat.position.x, 85.0, RIGHT_EDGE_X)
	cat.position.y = clampf(cat.position.y, MIN_WALK_Y, MAX_WALK_Y)


func _clamped_cat_position(position: Vector2) -> Vector2:
	return Vector2(
		clampf(position.x, 85.0, RIGHT_EDGE_X),
		clampf(position.y, MIN_WALK_Y, MAX_WALK_Y)
	)


func _update_cat_scale(delta: float) -> void:
	var depth := inverse_lerp(MIN_WALK_Y, MAX_WALK_Y, cat.position.y)
	var target_scale := lerpf(FAR_SCALE, NEAR_SCALE, clampf(depth, 0.0, 1.0))
	var smooth_factor := 1.0 if delta <= 0.0 else minf(delta * 12.0, 1.0)
	cat.scale = cat.scale.lerp(Vector2.ONE * target_scale, smooth_factor)


func _update_door_hint() -> void:
	if is_transitioning:
		door_hint.visible = false
		_set_room_two_outlines_visible(false, false)
		Input.set_default_cursor_shape(Input.CURSOR_ARROW)
		return

	var show_room_one_hint := _can_enter_house()
	var show_closed_door_outline := _can_open_room_two_door()
	var show_open_passage_outline := _can_enter_room_three()
	door_hint.visible = show_room_one_hint
	_set_room_two_outlines_visible(show_closed_door_outline, show_open_passage_outline)

	var mouse_in_door := DOOR_RECT.has_point(get_viewport().get_mouse_position())
	var mouse_in_closed_room_two_door := ROOM2_CLOSED_DOOR_RECT.has_point(get_viewport().get_mouse_position())
	var mouse_in_open_room_two_passage := ROOM2_OPEN_PASSAGE_RECT.has_point(get_viewport().get_mouse_position())

	if (show_room_one_hint and mouse_in_door) or (show_closed_door_outline and mouse_in_closed_room_two_door) or (show_open_passage_outline and mouse_in_open_room_two_passage):
		Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND)
	else:
		Input.set_default_cursor_shape(Input.CURSOR_ARROW)


func _can_enter_house() -> bool:
	return not is_transitioning and room_index == ROOM_ONE and cat.position.distance_to(DOOR_APPROACH_POINT) <= DOOR_ENTER_DISTANCE


func _try_start_room_four_edge_transition(input_vector: Vector2) -> void:
	if is_transitioning:
		return
	if room_index != ROOM_THREE:
		return
	if input_vector.x <= 0.0:
		return
	if cat.position.x < RIGHT_EDGE_X - 0.5:
		return

	room_four_spawn_y = cat.position.y
	_start_portal_transition(ROOM_FOUR)


func _can_open_room_two_door() -> bool:
	return not is_transitioning and room_index == ROOM_TWO and cat.position.distance_to(ROOM2_DOOR_APPROACH_POINT) <= ROOM2_DOOR_INTERACT_DISTANCE


func _can_enter_room_three() -> bool:
	return not is_transitioning and room_index == ROOM_TWO_OPEN and cat.position.distance_to(ROOM2_DOOR_APPROACH_POINT) <= ROOM2_DOOR_INTERACT_DISTANCE


func _open_room_two_door() -> void:
	room_index = ROOM_TWO_OPEN
	background.texture = ROOM_TEXTURES[ROOM_TWO_OPEN]
	_set_room_two_outlines_visible(false, _can_enter_room_three())


func _start_jump(input_vector: Vector2) -> void:
	is_jumping = true
	jump_elapsed = 0.0
	jump_start_position = cat.position
	jump_target_position = jump_start_position
	cat.offset = Vector2.ZERO
	_set_jump_direction(input_vector)
	_play_animation("jump_" + facing)


func _try_update_jump_direction(input_vector: Vector2) -> void:
	if jump_direction.length_squared() > 0.0:
		return
	if jump_elapsed > JUMP_DIRECTION_GRACE:
		return

	_set_jump_direction(input_vector)


func _set_jump_direction(input_vector: Vector2) -> void:
	jump_direction = input_vector.normalized() if input_vector.length_squared() > 0.0 else Vector2.ZERO

	if jump_direction.length_squared() > 0.0:
		facing = _facing_from_input(jump_direction)
		jump_target_position = _clamped_cat_position(jump_start_position + jump_direction * JUMP_DISTANCE)
	else:
		jump_target_position = jump_start_position


func _update_jump(delta: float) -> void:
	jump_elapsed += delta
	var progress := clampf(jump_elapsed / JUMP_DURATION, 0.0, 1.0)
	var smooth_progress := progress * progress * (3.0 - 2.0 * progress)
	var arc_height := sin(progress * PI) * JUMP_HEIGHT

	cat.position = jump_start_position.lerp(jump_target_position, smooth_progress)
	cat.offset = Vector2(0.0, -arc_height / maxf(cat.scale.y, 0.001))

	if progress >= 1.0:
		is_jumping = false
		cat.position = jump_target_position
		cat.offset = Vector2.ZERO
		_play_animation("idle_" + facing)


func _update_portal_blur(delta: float) -> void:
	portal_elapsed = minf(portal_elapsed + delta, PORTAL_DURATION)
	var progress := clampf(portal_elapsed / PORTAL_DURATION, 0.0, 1.0)
	var eased_progress := progress * progress
	blur_material.set_shader_parameter("blur_amount", lerpf(0.0, MAX_PORTAL_BLUR, eased_progress))


func _start_portal_transition(target_room: int) -> void:
	if is_transitioning:
		return

	is_transitioning = true
	portal_elapsed = 0.0
	is_jumping = false
	cat.offset = Vector2.ZERO
	door_hint.visible = false
	_set_room_two_outlines_visible(false, false)
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)
	_play_animation("idle_" + facing)

	blur_rect.visible = true
	blur_material.set_shader_parameter("blur_amount", 0.0)
	portal.visible = true
	portal.frame = 0
	portal.play("open")

	await get_tree().create_timer(PORTAL_DURATION).timeout
	portal.stop()
	portal.visible = false
	blur_rect.visible = false
	blur_material.set_shader_parameter("blur_amount", 0.0)
	match target_room:
		ROOM_THREE:
			_go_to_room_three()
		ROOM_FOUR:
			_go_to_room_four()
		_:
			_go_to_room_two()


func _start_room_transition() -> void:
	_start_portal_transition(ROOM_TWO)


func _go_to_room_two() -> void:
	room_index = ROOM_TWO
	background.texture = ROOM_TEXTURES[ROOM_TWO]
	cat.position = SPAWN_ROOM_2
	facing = "down"
	_play_animation("idle_down")
	door_hint.visible = false
	_set_room_two_outlines_visible(false, false)
	is_transitioning = false
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)


func _go_to_room_three() -> void:
	room_index = ROOM_THREE
	background.texture = ROOM_TEXTURES[ROOM_THREE]
	cat.position = SPAWN_ROOM_3
	facing = "down"
	_play_animation("idle_down")
	door_hint.visible = false
	_set_room_two_outlines_visible(false, false)
	is_transitioning = false
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)


func _go_to_room_four() -> void:
	room_index = ROOM_FOUR
	background.texture = ROOM_TEXTURES[ROOM_FOUR]
	cat.position = Vector2(ROOM_FOUR_ENTRY_X, clampf(room_four_spawn_y, MIN_WALK_Y, MAX_WALK_Y))
	facing = "right"
	_play_animation("idle_right")
	door_hint.visible = false
	_set_room_two_outlines_visible(false, false)
	is_transitioning = false
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)
