extends Node3D
class_name WorldChunk

const SIZE := 24.0

func build(chunk_coord: Vector2i) -> void:
    name = "Chunk_%d_%d" % [chunk_coord.x, chunk_coord.y]
    position = Vector3(chunk_coord.x * SIZE, -0.15, chunk_coord.y * SIZE)

    var floor_mesh := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = Vector3(SIZE, 0.3, SIZE)
    floor_mesh.mesh = box
    var mat := StandardMaterial3D.new()
    var tint := float(abs(chunk_coord.x * 13 + chunk_coord.y * 29) % 6) * 0.008
    mat.albedo_color = Color(0.055 + tint, 0.105 + tint, 0.125 + tint)
    mat.roughness = 0.95
    floor_mesh.material_override = mat
    add_child(floor_mesh)

    # Deterministic decorative stones: same coordinates regenerate the same chunk.
    var rng := RandomNumberGenerator.new()
    rng.seed = hash(chunk_coord)
    for i in range(3):
        var stone := MeshInstance3D.new()
        var stone_mesh := SphereMesh.new()
        stone_mesh.radius = rng.randf_range(0.18, 0.42)
        stone_mesh.height = stone_mesh.radius * 1.2
        stone.mesh = stone_mesh
        stone.position = Vector3(
            rng.randf_range(-SIZE * 0.42, SIZE * 0.42),
            0.05,
            rng.randf_range(-SIZE * 0.42, SIZE * 0.42)
        )
        var stone_mat := StandardMaterial3D.new()
        stone_mat.albedo_color = Color(0.15, 0.22, 0.24)
        stone.material_override = stone_mat
        add_child(stone)
