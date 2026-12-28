extends Node3D

const CITY_RADIUS := 5
const BUILDING_SPACING := 8.0

var player: CharacterBody3D
var camera: Camera3D
var city: Array[Node3D] = []
var score := 0
var stamina := 100.0
var growth := 1.0
var move_input := Vector2.ZERO
var held := {"up": false, "down": false, "left": false, "right": false}
var hud_label: Label
var stamina_bar: ProgressBar
var growth_label: Label
var message_label: Label

func _ready() -> void:
    _make_world()
    _make_city()
    _make_player()
    _make_camera()
    _make_hud()

func _process(delta: float) -> void:
    if is_instance_valid(player) and is_instance_valid(camera):
        var target := player.global_position + Vector3(0, 8.0 * growth + 4.0, 12.0 * growth + 5.0)
        camera.global_position = camera.global_position.lerp(target, min(delta * 5.0, 1.0))
        camera.look_at(player.global_position + Vector3(0, 1.2 * growth, 0), Vector3.UP)
    stamina = min(100.0, stamina + delta * 5.0)
    if is_instance_valid(hud_label):
        hud_label.text = "РАЗРУШЕНИЯ: %d" % score
        stamina_bar.value = stamina
        growth_label.text = "РОСТ: x%.1f" % growth

func _physics_process(_delta: float) -> void:
    if not is_instance_valid(player):
        return
    var keyboard := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
    var touch := Vector2(
        float(held["right"]) - float(held["left"]),
        float(held["down"]) - float(held["up"])
    )
    move_input = (keyboard + touch).limit_length(1.0)
    var direction := Vector3(move_input.x, 0, move_input.y)
    player.velocity.x = direction.x * 8.0 * min(growth, 2.0)
    player.velocity.z = direction.z * 8.0 * min(growth, 2.0)
    if not player.is_on_floor():
        player.velocity.y -= 24.0 * get_physics_process_delta_time()
    else:
        player.velocity.y = -0.5
    player.move_and_slide()
    if direction.length() > 0.1:
        player.rotation.y = lerp_angle(player.rotation.y, atan2(direction.x, direction.z), 0.18)

func _make_world() -> void:
    var env := WorldEnvironment.new()
    var environment := Environment.new()
    environment.background_mode = Environment.BG_SKY
    environment.sky = Sky.new()
    environment.sky.sky_material = ProceduralSkyMaterial.new()
    environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    environment.ambient_light_color = Color(0.72, 0.8, 0.92)
    environment.ambient_light_energy = 0.7
    env.environment = environment
    add_child(env)

    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-52, -28, 0)
    sun.light_energy = 1.25
    add_child(sun)

    var ground := StaticBody3D.new()
    ground.name = "Ground"
    var ground_mesh := MeshInstance3D.new()
    var plane := BoxMesh.new()
    plane.size = Vector3(120, 1, 120)
    ground_mesh.mesh = plane
    var grass := StandardMaterial3D.new()
    grass.albedo_color = Color(0.24, 0.48, 0.28)
    ground_mesh.material_override = grass
    ground.add_child(ground_mesh)
    var ground_shape := CollisionShape3D.new()
    var box := BoxShape3D.new()
    box.size = Vector3(120, 1, 120)
    ground_shape.shape = box
    ground.add_child(ground_shape)
    ground.position.y = -0.5
    add_child(ground)

func _make_city() -> void:
    var colors := [
        Color(0.9, 0.36, 0.29), Color(0.95, 0.68, 0.25),
        Color(0.32, 0.62, 0.88), Color(0.55, 0.42, 0.72),
        Color(0.35, 0.72, 0.58), Color(0.88, 0.52, 0.68)
    ]
    for x in range(-CITY_RADIUS, CITY_RADIUS + 1):
        for z in range(-CITY_RADIUS, CITY_RADIUS + 1):
            if abs(x) < 2 and abs(z) < 2:
                continue
            if (x + z) % 3 == 0:
                continue
            var height := randf_range(3.0, 10.0)
            var building := StaticBody3D.new()
            building.name = "Building"
            building.position = Vector3(x * BUILDING_SPACING, height / 2.0, z * BUILDING_SPACING)
            var mesh_instance := MeshInstance3D.new()
            var mesh := BoxMesh.new()
            mesh.size = Vector3(randf_range(3.0, 5.0), height, randf_range(3.0, 5.0))
            mesh_instance.mesh = mesh
            var material := StandardMaterial3D.new()
            material.albedo_color = colors[randi() % colors.size()]
            material.roughness = 0.82
            mesh_instance.material_override = material
            building.add_child(mesh_instance)
            var collision := CollisionShape3D.new()
            var shape := BoxShape3D.new()
            shape.size = mesh.size
            collision.shape = shape
            building.add_child(collision)
            add_child(building)
            city.append(building)

func _make_player() -> void:
    player = CharacterBody3D.new()
    player.name = "Player"
    player.position = Vector3(0, 0.2, 0)
    var body_shape := CollisionShape3D.new()
    var capsule := CapsuleShape3D.new()
    capsule.radius = 0.65
    capsule.height = 2.5
    body_shape.shape = capsule
    body_shape.position.y = 1.25
    player.add_child(body_shape)

    var body_mesh := MeshInstance3D.new()
    var body := CapsuleMesh.new()
    body.radius = 0.65
    body.height = 2.5
    body_mesh.mesh = body
    body_mesh.position.y = 1.25
    var fur := StandardMaterial3D.new()
    fur.albedo_color = Color(0.95, 0.48, 0.22)
    fur.roughness = 0.9
    body_mesh.material_override = fur
    player.add_child(body_mesh)

    var head := MeshInstance3D.new()
    var head_mesh := SphereMesh.new()
    head_mesh.radius = 0.72
    head_mesh.height = 1.35
    head.mesh = head_mesh
    head.position = Vector3(0, 2.45, -0.12)
    head.material_override = fur
    player.add_child(head)

    var ear_material := StandardMaterial3D.new()
    ear_material.albedo_color = Color(0.35, 0.18, 0.16)
    for side in [-1.0, 1.0]:
        var ear := MeshInstance3D.new()
        var ear_mesh := BoxMesh.new()
        ear_mesh.size = Vector3(0.28, 0.72, 0.25)
        ear.mesh = ear_mesh
        ear.position = Vector3(side * 0.48, 3.05, -0.12)
        ear.rotation.z = -side * 0.22
        ear.material_override = ear_material
        player.add_child(ear)
    add_child(player)

func _make_camera() -> void:
    camera = Camera3D.new()
    camera.current = true
    camera.fov = 68
    camera.position = Vector3(0, 12, 18)
    add_child(camera)
    camera.look_at(Vector3.ZERO, Vector3.UP)

func _make_hud() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    var root := Control.new()
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    layer.add_child(root)

    hud_label = Label.new()
    hud_label.position = Vector2(22, 18)
    hud_label.add_theme_font_size_override("font_size", 28)
    hud_label.add_theme_color_override("font_color", Color.WHITE)
    root.add_child(hud_label)

    growth_label = Label.new()
    growth_label.position = Vector2(22, 55)
    growth_label.add_theme_font_size_override("font_size", 21)
    growth_label.add_theme_color_override("font_color", Color(1.0, 0.88, 0.42))
    root.add_child(growth_label)

    stamina_bar = ProgressBar.new()
    stamina_bar.position = Vector2(22, 88)
    stamina_bar.size = Vector2(210, 18)
    stamina_bar.max_value = 100
    stamina_bar.show_percentage = false
    root.add_child(stamina_bar)

    message_label = Label.new()
    message_label.text = "РАЗРУШАЙ ГОРОД И РАСТИ!"
    message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    message_label.anchor_left = 0.25
    message_label.anchor_right = 0.75
    message_label.offset_top = 18
    message_label.add_theme_font_size_override("font_size", 20)
    root.add_child(message_label)

    _add_hold_button(root, "▲", Vector2(92, -174), "up")
    _add_hold_button(root, "▼", Vector2(92, -72), "down")
    _add_hold_button(root, "◀", Vector2(22, -123), "left")
    _add_hold_button(root, "▶", Vector2(162, -123), "right")
    _add_action_button(root, "ТОПОТ", Vector2(-152, -92), Vector2(130, 70), _stomp)
    _add_action_button(root, "УДАР", Vector2(-152, -174), Vector2(130, 70), _punch)
    _add_action_button(root, "БРОСОК", Vector2(-292, -92), Vector2(120, 70), _throw)

func _add_hold_button(root: Control, caption: String, offset: Vector2, key: String) -> void:
    var button := Button.new()
    button.text = caption
    button.size = Vector2(62, 62)
    button.anchor_top = 1.0
    button.anchor_bottom = 1.0
    button.position = offset
    button.add_theme_font_size_override("font_size", 26)
    button.modulate = Color(1, 1, 1, 0.88)
    root.add_child(button)
    button.button_down.connect(func(): held[key] = true)
    button.button_up.connect(func(): held[key] = false)

func _add_action_button(root: Control, caption: String, offset: Vector2, button_size: Vector2, action: Callable) -> void:
    var button := Button.new()
    button.text = caption
    button.size = button_size
    button.anchor_left = 1.0
    button.anchor_right = 1.0
    button.anchor_top = 1.0
    button.anchor_bottom = 1.0
    button.position = offset
    button.add_theme_font_size_override("font_size", 19)
    button.modulate = Color(1.0, 0.78, 0.56, 0.95)
    root.add_child(button)
    button.pressed.connect(action)

func _stomp() -> void:
    _damage_nearby(7.5 * growth, 30)
    stamina = max(0.0, stamina - 18.0)
    _show_message("БА-БАХ! ТОПОТ!")

func _punch() -> void:
    _damage_nearby(5.0 * growth, 18)
    stamina = max(0.0, stamina - 10.0)
    _show_message("МОЩНЫЙ УДАР!")

func _throw() -> void:
    _damage_nearby(11.0 * growth, 45)
    stamina = max(0.0, stamina - 25.0)
    _show_message("БРОСОК!")

func _damage_nearby(radius: float, points: int) -> void:
    if stamina <= 1.0:
        _show_message("НЕТ ВЫНОСЛИВОСТИ!")
        return
    var destroyed := 0
    for building in city.duplicate():
        if is_instance_valid(building) and player.global_position.distance_to(building.global_position) <= radius:
            city.erase(building)
            building.queue_free()
            destroyed += 1
    if destroyed > 0:
        score += destroyed * points
        growth = min(3.5, 1.0 + float(score) / 650.0)
        player.scale = Vector3.ONE * growth
        _show_message("РАЗРУШЕНО: %d" % destroyed)
    else:
        _show_message("ПОДОЙДИ БЛИЖЕ К ЗДАНИЮ!")

func _show_message(text: String) -> void:
    if is_instance_valid(message_label):
        message_label.text = text
