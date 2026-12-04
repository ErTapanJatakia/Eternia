extends SceneTree

const REQUIRED_RUNTIME_SCRIPTS := [
	"res://scripts/main.gd",
	"res://scripts/gameplay_systems.gd",
	"res://scripts/save_manager.gd",
	"res://scripts/localization.gd",
	"res://scripts/player.gd",
	"res://scripts/joystick.gd"
]
const FORBIDDEN_RUNTIME_APIS := [
	"HTTPRequest",
	"HTTPClient",
	"WebSocketPeer",
	"TCPServer",
	"TCPClient",
	"PacketPeerUDP",
	"PacketPeerStream",
	"UDPServer",
	"UPNP",
	"ENetMultiplayerPeer",
	"WebRTCPeerConnection",
	"OS.execute",
	"OS.shell_open",
	"JavaClassWrapper",
	"ClassDB.instantiate",
	"Engine.get_singleton"
]
const FORBIDDEN_SERVICE_MARKERS := [
	"Firebase",
	"AdMob",
	"AppsFlyer",
	"Amplitude",
	"Crashlytics",
	"GoogleAnalytics"
]

var failed := false


func _initialize() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	var export_preset := _read_file("res://export_presets.cfg")
	var project_config := _read_file("res://project.godot")
	var project_icon := _read_file("res://assets/eternia_icon.svg")
	_expect(not export_preset.is_empty(), "Android export preset is readable")
	_expect(export_preset.contains("permissions/internet=false"), "Android Internet permission remains disabled")
	_expect(not export_preset.contains("permissions/internet=true"), "Android Internet permission is not enabled elsewhere")
	_expect(export_preset.contains('package/unique_name="com.eternia.game"'), "Android package identity remains stable")
	_expect(export_preset.contains("package/app_category=2"), "Android package is explicitly classified as a game for large-screen compatibility")
	_expect(export_preset.contains("architectures/arm64-v8a=true"), "arm64-v8a Android architecture remains enabled")
	_expect(export_preset.contains("screen/orientation=1"), "Android orientation remains landscape")
	_expect(not project_config.contains("[autoload]"), "No global autoload service is configured")
	_expect(project_config.contains('config/icon="res://assets/eternia_icon.svg"'), "Project registers the bundled ETERNIA icon")
	_expect(not project_icon.is_empty() and project_icon.contains("<svg") and project_icon.contains("</svg>"), "Bundled ETERNIA SVG icon is present and structurally delimited")

	var runtime_scripts: Array[String] = []
	_collect_runtime_scripts("res://scripts", runtime_scripts)
	runtime_scripts.sort()
	_expect(not runtime_scripts.is_empty(), "runtime script directory contains discoverable GDScript files")
	for required_script in REQUIRED_RUNTIME_SCRIPTS:
		_expect(runtime_scripts.has(required_script), "required runtime script is included in offline-policy scan: " + required_script)

	_expect(_contains_marker("httpclient", "HTTPClient"), "Offline-policy detector catches lowercase network API markers")
	_expect(_contains_marker("aDmOb", "AdMob"), "Offline-policy detector catches mixed-case service markers")
	_expect(_contains_marker("os.ExEcUtE", "OS.execute"), "Offline-policy detector catches mixed-case process execution markers")
	_expect(_contains_marker("os.ShElL_OpEn", "OS.shell_open"), "Offline-policy detector catches mixed-case external shell-launch markers")
	_expect(_contains_marker("javaclasswrapper", "JavaClassWrapper"), "Offline-policy detector catches Android Java bridge markers")

	for script_path in runtime_scripts:
		var source := _read_file(script_path)
		_expect(not source.is_empty(), "Runtime source is readable: " + script_path)
		for api_name in FORBIDDEN_RUNTIME_APIS:
			_expect(not _contains_marker(source, api_name), "Offline runtime excludes network API " + api_name + " in " + script_path)
		for service_marker in FORBIDDEN_SERVICE_MARKERS:
			_expect(not _contains_marker(source, service_marker), "Runtime excludes third-party tracking/advertising marker " + service_marker + " in " + script_path)

	print("ETERNIA offline and privacy policy tests completed.")
	quit(1 if failed else 0)


func _collect_runtime_scripts(directory_path: String, results: Array[String]) -> void:
	var directory := DirAccess.open(directory_path)
	if directory == null:
		_expect(false, "Runtime script directory opens: " + directory_path)
		return
	for file_name in directory.get_files():
		if file_name.ends_with(".gd"):
			results.append(directory_path.path_join(file_name))
	for child_directory in directory.get_directories():
		_collect_runtime_scripts(directory_path.path_join(child_directory), results)


func _contains_marker(source_text: String, marker: String) -> bool:
	return source_text.to_lower().contains(marker.to_lower())


func _read_file(path: String) -> String:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return ""
	return file.get_as_text()


func _expect(condition: bool, description: String) -> void:
	if not condition:
		failed = true
		push_error("Offline-policy test failed: " + description)
