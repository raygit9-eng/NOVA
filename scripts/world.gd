extends Node3D

const CHUNK_RADIUS := 2
const CHUNK_UPDATE_RATE := 0.45

var memory := WorldMemory.new()
var agent: NovaAgent
var loaded_chunks: Dictionary = {}
var chunk_timer := 0.0
var hud: Label
var camera: Camera3D

func _ready() -> void:
    memory.load_state()
    _build_environment()
    _spawn_agent()
    _build_hud()
    _refresh_chunks()
    memory.log_event("world", "NOVA world started", agent.global_position)

func _process(delta: float) -> void:
    chunk_timer += delta
    if chunk_timer >= CHUNK_UPDATE_RATE:
        chunk_timer = 0.0
        _refresh_chunks()
    memory.save_agent_position(agent.global_position)
    hud.text = "N O V A     /     A WORLD OF ITS OWN\\n%s\\nPosition  %.1f  %.1f  %.1f\\nLoaded regions  %d" % [
        agent.activity, agent.global_position.x, agent.global_position.y,
        agent.global_position.z, loaded_chunks.size()
    ]

func _exit_tree() -> void:
    if is_instance_valid(agent):
        memory.save_agent_position(agent.global_position)
        memory.save_state()

func _build_environment() -> void:
    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-52, -28, 0)
    sun.light_energy = 1.0
    add_child(sun)

    var env_node := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_SKY
    env.sky = Sky.new()
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.38, 0.48, 0.58)
    env.ambient_light_energy = 0.55
    env_node.environment = env
    add_child(env_node)

    camera = Camera3D.new()
    camera.position = Vector3(25, 23, 25)
    camera.look_at(Vector3.ZERO)
    camera.current = true
    add_child(camera)

func _spawn_agent() -> void:
    agent = NovaAgent.new()
    agent.name = "NOVA"
    agent.position = memory.get_agent_position()
    add_child(agent)
    agent.activity_changed.connect(_on_agent_activity)
    agent.goal_reached.connect(_on_agent_goal)

func _build_hud() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    hud = Label.new()
    hud.position = Vector2(22, 18)
    hud.add_theme_font_size_override("font_size", 17)
    hud.add_theme_color_override("font_color", Color("#8CE8D0"))
    layer.add_child(hud)

func _refresh_chunks() -> void:
    var center := Vector2i(
        floori(agent.global_position.x / WorldChunk.SIZE),
        floori(agent.global_position.z / WorldChunk.SIZE)
    )
    var needed: Dictionary = {}
    for x in range(center.x - CHUNK_RADIUS, center.x + CHUNK_RADIUS + 1):
        for z in range(center.y - CHUNK_RADIUS, center.y + CHUNK_RADIUS + 1):
            var coord := Vector2i(x, z)
            needed[coord] = true
            if not loaded_chunks.has(coord):
                var chunk := WorldChunk.new()
                chunk.build(coord)
                add_child(chunk)
                loaded_chunks[coord] = chunk
    for coord in loaded_chunks.keys():
        if not needed.has(coord):
            loaded_chunks[coord].queue_free()
            loaded_chunks.erase(coord)

func _on_agent_activity(value: String) -> void:
    memory.log_event("activity", value, agent.global_position)

func _on_agent_goal(_position: Vector3) -> void:
    memory.log_event("exploration", "Reached a destination", agent.global_position)
    memory.save_state()
