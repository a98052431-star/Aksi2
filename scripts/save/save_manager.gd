extends RefCounted
class_name AkaiSaveManager

const SAVE_PATH := "user://akai_save.json"
var data: Dictionary = {"language":"en", "progress":0, "x":0.0, "horse":false, "master_volume":0.8, "graphics":"medium", "mission_done":false}
func load_game() -> void:
 if not FileAccess.file_exists(SAVE_PATH): return
 var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
 if f == null: return
 var parsed = JSON.parse_string(f.get_as_text())
 if parsed is Dictionary:
  for key in parsed: data[key] = parsed[key]
func save_game() -> void:
 var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
 if f: f.store_string(JSON.stringify(data, "\t"))
