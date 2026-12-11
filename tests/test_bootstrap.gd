extends SceneTree
## F05: run with Godot 4.5.1 --headless --path . --script tests/test_bootstrap.gd.

func _initialize() -> void:
	_verify.call_deferred()

func _verify() -> void:
	var version := Engine.get_version_info()
	if version.major != 4 or version.minor != 5 or version.patch != 1:
		_fail("Run this proof with Godot 4.5.1.")
		return
	var main_path := str(ProjectSettings.get_setting("application/run/main_scene", ""))
	if main_path.is_empty() or not ResourceLoader.exists(main_path, "PackedScene"):
		_fail("Project does not point to a loadable main scene.")
		return
	if int(ProjectSettings.get_setting("display/window/handheld/orientation", -1)) != 0:
		_fail("The handheld orientation must be landscape.")
		return
	if int(ProjectSettings.get_setting("display/window/size/viewport_width", 0)) <= int(ProjectSettings.get_setting("display/window/size/viewport_height", 0)):
		_fail("The viewport must be wider than tall.")
		return
	if change_scene_to_file(main_path) != OK:
		_fail("Could not instantiate the configured main scene.")
		return
	await scene_changed
	if not current_scene is Node3D:
		_fail("The main root is not native Node3D.")
		return
	var camera := root.get_camera_3d()
	if camera == null or not current_scene.is_ancestor_of(camera) or not camera.is_current():
		_fail("No active native Camera3D under the main scene.")
		return
	if camera.projection != Camera3D.PROJECTION_ORTHOGONAL:
		_fail("The bootstrap camera must use the tactical orthographic projection.")
		return
	print("F05 PASS: Godot ", version.string, "; landscape viewport, native Node3D, active orthographic Camera3D.")
	quit(0)

func _fail(message: String) -> void:
	printerr("F05 FAIL: ", message)
	quit(1)
