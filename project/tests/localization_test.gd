extends SceneTree

const LOCALE_FILES := {
	"en-IN": "res://localization/en-IN.csv",
	"ru-RU": "res://localization/ru-RU.csv"
}

var failed := false


func _initialize() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	var dictionaries: Dictionary = {}
	for locale in LOCALE_FILES:
		dictionaries[locale] = _read_locale(locale, LOCALE_FILES[locale])
	var english: Dictionary = dictionaries.get("en-IN", {})
	var russian: Dictionary = dictionaries.get("ru-RU", {})
	_expect(not english.is_empty(), "English locale contains translation entries")
	_expect(not russian.is_empty(), "Russian locale contains translation entries")
	if not english.is_empty() and not russian.is_empty():
		var english_keys := english.keys()
		var russian_keys := russian.keys()
		english_keys.sort()
		russian_keys.sort()
		_expect(english_keys == russian_keys, "English and Russian translation keys remain in parity")
		for key in english_keys:
			var english_value := str(english[key])
			var russian_value := str(russian.get(key, ""))
			_expect(not english_value.strip_edges().is_empty(), "English translation is non-empty: " + str(key))
			_expect(not russian_value.strip_edges().is_empty(), "Russian translation is non-empty: " + str(key))
			_expect(english_value.count("%") == russian_value.count("%"), "Format placeholder count matches across locales: " + str(key))
	var localization = preload("res://scripts/localization.gd").new()
	localization.load_locale("fr-FR")
	_expect(localization.current_locale == "en-IN", "Unsupported locale request safely falls back to English (India)")
	_expect(not localization.strings.is_empty(), "Fallback locale loads usable translation strings")
	_expect(localization.text_for("__missing_localization_key__") == "__missing_localization_key__", "Unknown translation keys return the key instead of an empty string")
	localization.toggle_locale()
	_expect(localization.current_locale == "ru-RU", "Locale toggle switches from English (India) to Russian")
	_expect(not localization.strings.is_empty(), "Russian locale toggle loads usable translation strings")
	localization.toggle_locale()
	_expect(localization.current_locale == "en-IN", "Locale toggle returns from Russian to English (India)")

	print("ETERNIA localization parity tests completed.")
	quit(1 if failed else 0)


func _read_locale(locale: String, path: String) -> Dictionary:
	var result: Dictionary = {}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		_expect(false, "Locale file opens: " + path)
		return result
	var header := file.get_csv_line()
	_expect(header.size() >= 2 and header[0] == "key" and header[1] == locale, "Locale CSV header matches " + locale)
	while not file.eof_reached():
		var row := file.get_csv_line()
		if row.is_empty() or row[0].is_empty():
			continue
		_expect(row.size() == 2, "CSV entry has exactly two parsed columns: " + locale + "/" + row[0])
		if row.size() < 2:
			continue
		_expect(not result.has(row[0]), "Locale key is unique: " + locale + "/" + row[0])
		result[row[0]] = row[1]
	return result


func _expect(condition: bool, description: String) -> void:
	if not condition:
		failed = true
		push_error("Localization test failed: " + description)
