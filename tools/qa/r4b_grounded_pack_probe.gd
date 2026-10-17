extends SceneTree
## Run against --main-pack <staged EXE>; only built-in APIs are used.
var files={}
func _initialize() -> void:
	walk("res://")
	var identity:=FileAccess.get_file_as_string("res://build_identity.json")
	FileAccess.open(OS.get_environment("R4B_GROUNDED_PACK_OUT"),FileAccess.WRITE).store_string(JSON.stringify({"identity":identity,"files":files,"engine":Engine.get_version_info()},"  "))
	print("R4B_GROUNDED_PACK_INSPECTED files=",files.size()," identity=",identity)
	quit(0)
func walk(path: String) -> void:
	var directory:=DirAccess.open(path)
	if directory==null: return
	for name in directory.get_files():
		var file:=path.path_join(name)
		files[file]=FileAccess.get_sha256(file)
	for name in directory.get_directories(): walk(path.path_join(name))
