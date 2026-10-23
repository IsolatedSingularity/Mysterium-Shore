extends SceneTree
func _initialize() -> void:run.call_deferred()
func run() -> void:
 var game=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate();root.add_child(game)
 var terrain=game.get_node("ShoreWorld/Terrain")
 var heights={}
 for x in [-26,-23,-19,-17,-15,-13,-11]:heights[str(x)]=terrain.ground.height(x,28)
 var brain=game.get_node("ShoreWorld/Ocean").signals.green.node.get_node("LivingBrain")
 var triangles=[]
 for x in [-1,0]:
  for z in [1,2]:
   for tri in terrain.ground.cells.get(Vector2i(x,z),[]):
    triangles.append([[tri[0].x,tri[0].y,tri[0].z],[tri[1].x,tri[1].y,tri[1].z],[tri[2].x,tri[2].y,tri[2].z]])
 var b:Basis=brain.global_basis
 var report={"heights":heights,"triangles":triangles,"basis_columns":[[b.x.x,b.x.y,b.x.z],[b.y.x,b.y.y,b.y.z],[b.z.x,b.z.y,b.z.z]],"anchor_xz":[-11,28]}
 FileAccess.open("res://artifacts/r5a-final/terrain-fit-input.json",FileAccess.WRITE).store_string(JSON.stringify(report))
 print("SHORE_SITE_HEIGHTS ",JSON.stringify(heights))
 quit()
