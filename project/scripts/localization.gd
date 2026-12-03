extends RefCounted

const SUPPORTED_LOCALES := ["en-IN", "ru-RU"]
static var current_locale: String = "en-IN"
static var strings: Dictionary = {}


static func load_locale(requested_locale: String = "") -> void:
	var locale := requested_locale
	if locale.is_empty():
		locale = "ru-RU" if OS.get_locale().to_lower().begins_with("ru") else "en-IN"
	if not SUPPORTED_LOCALES.has(locale):
		locale = "en-IN"
	current_locale = locale
	strings.clear()

	var path := "res://localization/%s.csv" % current_locale
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("Unable to load localization file: %s" % path)
		return

	file.get_csv_line()
	while not file.eof_reached():
		var row := file.get_csv_line()
		if row.size() >= 2 and not row[0].is_empty():
			strings[row[0]] = row[1]


static func tr(key: String) -> String:
	return str(strings.get(key, key))


static func toggle_locale() -> void:
	load_locale("ru-RU" if current_locale == "en-IN" else "en-IN")
