extends RefCounted
## Builds the simple 3D objects in the maze out of basic shapes, so no model files are needed.

const Config := preload("res://scripts/config.gd")


static func material(color: Color) -> StandardMaterial3D:
	var result := StandardMaterial3D.new()
	result.albedo_color = color
	result.roughness = 1.0
	return result


static func add(parent: Node3D, mesh: Mesh, look: Material, position := Vector3.ZERO) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = look
	instance.position = position
	parent.add_child(instance)
	return instance


static func box(size: Vector3) -> BoxMesh:
	var mesh := BoxMesh.new()
	mesh.size = size
	return mesh


static func ball(radius: float) -> SphereMesh:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2
	mesh.radial_segments = 28  # Round enough, and light enough for tablets.
	mesh.rings = 14
	return mesh


static func cylinder(radius: float, height: float) -> CylinderMesh:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	return mesh


## Objects that stand in the maze and are also on the map, to help children remember the way.
static func landmark(kind: int) -> Node3D:
	var root := Node3D.new()
	var white := material(Color("fffaf0"))
	match kind:
		0:  # Mushroom
			add(root, cylinder(0.13, 0.5), white, Vector3(0, 0.25, 0))
			var cap := add(root, ball(0.38), material(Color("e8433f")), Vector3(0, 0.5, 0))
			cap.scale.y = 0.7
			for i in 5:
				var around := Vector3.FORWARD.rotated(Vector3.UP, TAU * i / 5) * 0.25
				add(root, ball(0.07), white, around + Vector3(0, 0.69, 0))
			add(root, ball(0.09), white, Vector3(0, 0.74, 0))
		1:  # Beach ball
			for i in 6:
				var slice := add(root, ball(0.36), material(Config.RAINBOW[i]), Vector3(0, 0.36, 0))
				slice.scale = Vector3(1.0, 1.0, 0.28)
				slice.rotation.y = PI * i / 6
		2:  # Snowman
			add(root, ball(0.34), white, Vector3(0, 0.3, 0))
			add(root, ball(0.24), white, Vector3(0, 0.76, 0))
			add(root, cylinder(0.25, 0.04), material(Color("34405c")), Vector3(0, 0.96, 0))
			add(root, cylinder(0.16, 0.24), material(Color("34405c")), Vector3(0, 1.08, 0))
		3:  # Flower
			add(root, cylinder(0.04, 0.7), material(Config.HEDGE_COLOR), Vector3(0, 0.35, 0))
			for i in 7:
				var petal := Vector3.FORWARD.rotated(Vector3.UP, TAU * i / 7) * 0.24
				add(root, ball(0.14), material(Color("ff6fae")), petal + Vector3(0, 0.74, 0))
			add(root, ball(0.17), material(Config.STAR_COLOR), Vector3(0, 0.78, 0))
		4:  # Present
			add(root, box(Vector3(0.56, 0.5, 0.56)), material(Color("3f8fe0")), Vector3(0, 0.25, 0))
			add(root, box(Vector3(0.14, 0.52, 0.58)), material(Config.STAR_COLOR), Vector3(0, 0.26, 0))
			add(root, box(Vector3(0.58, 0.52, 0.14)), material(Config.STAR_COLOR), Vector3(0, 0.26, 0))
			add(root, ball(0.1), material(Config.STAR_COLOR), Vector3(-0.09, 0.58, 0))
			add(root, ball(0.1), material(Config.STAR_COLOR), Vector3(0.09, 0.58, 0))
	return root


## The child on the map. The peak of the cap points the way they are looking.
static func child() -> Node3D:
	var root := Node3D.new()
	var red := material(Color("e8433f"))
	add(root, cylinder(0.3, 0.7), material(Color("3f8fe0")), Vector3(0, 0.35, 0))
	add(root, ball(0.36), material(Color("e9b58c")), Vector3(0, 0.95, 0))
	add(root, ball(0.4), red, Vector3(0, 1.06, 0))
	var peak := PrismMesh.new()
	peak.size = Vector3(0.7, 0.5, 0.08)
	add(root, peak, red, Vector3(0, 1.1, -0.55)).rotation.x = -PI / 2
	return root


## A rainbow to walk through, wide enough for one maze square.
static func rainbow(width: float) -> Node3D:
	var root := Node3D.new()
	var band := 0.06
	for i in Config.RAINBOW.size():
		var ring := TorusMesh.new()
		ring.outer_radius = width / 2 - i * band
		ring.inner_radius = ring.outer_radius - band
		add(root, ring, material(Config.RAINBOW[i])).rotation.x = PI / 2
	for ring: MeshInstance3D in root.get_children():
		ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.scale.y = 2.3
	return root


## A flat star that always faces the camera, so it looks the same on the map and in 3D.
static func star(radius: float) -> MeshInstance3D:
	var points: Array[Vector3] = []
	for i in 10:
		var length := radius if i % 2 == 0 else radius * 0.5
		points.append(Vector3.UP.rotated(Vector3.BACK, -TAU * i / 10) * length)
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 10:
		for point: Vector3 in [Vector3.ZERO, points[i], points[(i + 1) % 10]]:
			tool.add_vertex(point)
	var look := material(Config.STAR_COLOR)
	look.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	look.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	look.billboard_keep_scale = true
	look.cull_mode = BaseMaterial3D.CULL_DISABLED
	var instance := MeshInstance3D.new()
	instance.mesh = tool.commit()
	instance.material_override = look
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return instance
