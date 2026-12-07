@tool

# Made using help of ChatGPT for fixing upload issue on itch io, 
# converts the shelves into multimesh
extends EditorScript

const FOLDER = "res://scenes/inside_store_scene/items_for_sale/stack_or_shelf_of_items/"

func _run() -> void:
	var dir := DirAccess.open(FOLDER)

	if dir == null:
		push_error("Could not open stack folder.")
		return

	var converted := 0

	for file in dir.get_files():
		if not file.ends_with(".tscn"):
			continue

		if convert_scene(FOLDER + file):
			converted += 1

	print("Finished converting ", converted, " stack scenes.")
	EditorInterface.get_resource_filesystem().scan()


func convert_scene(path: String) -> bool:
	var scene := load(path) as PackedScene

	if scene == null:
		return false

	var root := scene.instantiate(
		PackedScene.GEN_EDIT_STATE_INSTANCE
	) as Node3D

	if root == null:
		return false

	if root.has_node("ProductVisuals"):
		root.free()
		return false

	var meshes := root.find_children(
		"*", "MeshInstance3D", true, false
	)

	if meshes.size() < 2:
		root.free()
		return false

	var first := meshes[0] as MeshInstance3D
	var product_mesh := first.mesh
	var product_material := first.material_override

	var transforms: Array[Transform3D] = []

	for node in meshes:
		var mesh_node := node as MeshInstance3D

		if mesh_node.mesh != product_mesh:
			print("Skipped mixed meshes: ", path)
			root.free()
			return false

		if mesh_node.material_override != product_material:
			print("Skipped mixed materials: ", path)
			root.free()
			return false

		if mesh_node.get_surface_override_material_count() > 0:
			for i in range(mesh_node.get_surface_override_material_count()):
				if mesh_node.get_surface_override_material(i) != null:
					print("Skipped surface overrides: ", path)
					root.free()
					return false

		transforms.append(
			get_relative_transform(mesh_node, root)
		)

	var mm := MultiMesh.new()
	mm.resource_local_to_scene = true
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = product_mesh
	mm.instance_count = transforms.size()

	for i in range(transforms.size()):
		mm.set_instance_transform(i, transforms[i])

	var visuals := MultiMeshInstance3D.new()
	visuals.name = "ProductVisuals"
	visuals.multimesh = mm
	visuals.material_override = product_material

	root.add_child(visuals)
	visuals.owner = root

	# Identify the branches containing product models.
	var branches: Array[Node] = []

	for mesh_node in meshes:
		var branch: Node = mesh_node

		while branch.get_parent() != root:
			branch = branch.get_parent()

		if not branches.has(branch):
			branches.append(branch)

	# Do not remove branches containing gameplay components.
	for branch in branches:
		if branch.get_script() != null \
		or branch is CollisionObject3D \
		or branch is CollisionShape3D \
		or not branch.find_children(
			"*", "CollisionObject3D", true, false
		).is_empty() \
		or not branch.find_children(
			"*", "CollisionShape3D", true, false
		).is_empty():

			print("Skipped unsafe branch: ", path)
			root.free()
			return false

		for descendant in branch.find_children(
			"*", "Node", true, false
		):
			if descendant.get_script() != null:
				print("Skipped scripted product: ", path)
				root.free()
				return false

	# Remove the old product hierarchy.
	for branch in branches:
		branch.free()

	var packed := PackedScene.new()

	if packed.pack(root) != OK:
		root.free()
		return false

	var result := ResourceSaver.save(packed, path)

	root.free()

	if result != OK:
		push_error("Failed to save: " + path)
		return false

	print("Converted: ", path, " | Products: ", transforms.size())
	return true


func get_relative_transform(
	node: Node3D,
	root: Node3D
) -> Transform3D:

	var result := node.transform
	var parent := node.get_parent()

	while parent != root:
		if parent is Node3D:
			result = parent.transform * result

		parent = parent.get_parent()

	return result
