extends CharacterBody3D
class_name NovaAgent

signal activity_changed(text: String)
signal goal_reached(position: Vector3)

@export var move_speed := 2.1
@export var decision_seconds := 3.0
@export var roam_radius := 38.0

var current_goal := Vector3.ZERO
var activity := "Observing"
var timer := 0.0
var rng := RandomNumberGenerator.new()

func _ready() -> void:
    rng.randomize()
    _make_visual()
    _choose_goal()

func _physics_process(delta: float) -> void:
    timer += delta
    var direction := current_goal - global_position
    direction.y = 0.0
    if direction.length() < 1.1:
        velocity = Vector3.ZERO
        move_and_slide()
        if timer >= decision_seconds:
            timer = 0.0
            goal_reached.emit(global_position)
            _choose_goal()
        return

    direction = direction.normalized()
    velocity.x = direction.x * move_speed
    velocity.z = direction.z * move_speed
    move_and_slide()
    rotation.y = atan2(direction.x, direction.z)

func _choose_goal() -> void:
    var angle := rng.randf_range(0.0, TAU)
    var radius := rng.randf_range(7.0, roam_radius)
    current_goal = Vector3(cos(angle) * radius, 0.0, sin(angle) * radius)
    activity = "Exploring"
    activity_changed.emit(activity)

func _make_visual() -> void:
    var body := MeshInstance3D.new()
    var capsule := CapsuleMesh.new()
    capsule.radius = 0.42
    capsule.height = 1.55
    body.mesh = capsule
    body.position.y = 0.82
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color("#4E7B67")
    mat.roughness = 0.42
    body.material_override = mat
    add_child(body)

    var eye := MeshInstance3D.new()
    var eye_mesh := SphereMesh.new()
    eye_mesh.radius = 0.075
    eye_mesh.height = 0.15
    eye.mesh = eye_mesh
    eye.position = Vector3(0, 1.12, -0.39)
    var eye_mat := StandardMaterial3D.new()
    eye_mat.albedo_color = Color(0.015, 0.025, 0.025)
    eye.material_override = eye_mat
    add_child(eye)

    var collider := CollisionShape3D.new()
    var shape := CapsuleShape3D.new()
    shape.radius = 0.4
    shape.height = 1.6
    collider.shape = shape
    collider.position.y = 0.8
    add_child(collider)
