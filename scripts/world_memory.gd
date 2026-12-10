extends RefCounted
class_name WorldMemory

const SAVE_PATH := "user://nova_world.json"
const MAX_EVENTS := 1000

var state: Dictionary = {
    "schema": 1,
    "agent_position": [0.0, 0.0, 0.0],
    "objects": [],
    "events": [],
    "notes": []
}

func load_state() -> void:
    if not FileAccess.file_exists(SAVE_PATH):
        return
    var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
    if file == null:
        push_warning("NOVA: memory file could not be opened.")
        return
    var parsed: Variant = JSON.parse_string(file.get_as_text())
    if parsed is Dictionary and int(parsed.get("schema", 0)) == 1:
        state = parsed

func save_state() -> bool:
    var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
    if file == null:
        push_error("NOVA: could not save world memory.")
        return false
    file.store_string(JSON.stringify(state, "\t"))
    return true

func log_event(kind: String, detail: String, position: Vector3) -> void:
    var events: Array = state.get("events", [])
    events.append({
        "at": Time.get_datetime_string_from_system(),
        "kind": kind,
        "detail": detail,
        "position": [position.x, position.y, position.z]
    })
    if events.size() > MAX_EVENTS:
        events = events.slice(events.size() - MAX_EVENTS)
    state["events"] = events

func save_agent_position(position: Vector3) -> void:
    state["agent_position"] = [position.x, position.y, position.z]

func get_agent_position() -> Vector3:
    var p: Array = state.get("agent_position", [0.0, 0.0, 0.0])
    if p.size() < 3:
        return Vector3.ZERO
    return Vector3(float(p[0]), float(p[1]), float(p[2]))

func add_object(object_data: Dictionary) -> void:
    var objects: Array = state.get("objects", [])
    objects.append(object_data)
    state["objects"] = objects
