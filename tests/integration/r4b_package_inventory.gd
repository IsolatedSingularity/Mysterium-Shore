extends SceneTree
## Run externally against the exported embedded PCK; never included in export.
var files: Dictionary={}
func scan(folder: String) -> void:
	var dir:=DirAccess.open(folder)
	for name in dir.get_files():
		var path:=folder.path_join(name)
		files[path]=FileAccess.get_sha256(path)
	for name in dir.get_directories(): scan(folder.path_join(name))
func _initialize() -> void:
	scan("res://")
	FileAccess.open(OS.get_environment("R4B_PACKAGE_OUT"),FileAccess.WRITE).store_string(JSON.stringify({"identity":FileAccess.get_file_as_string("res://build_identity.json"),"files":files},"  "))
	print("R4B_PACKAGE_INVENTORY ",files.size())
	quit()
