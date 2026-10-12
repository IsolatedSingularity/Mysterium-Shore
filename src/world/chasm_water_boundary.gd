extends RefCounted
## Read-only adapter of ExcavatedThroat's actual (a,b,c),(b,d,c) triangles.
## No shaft equations, collision, water state or per-frame mesh allocation here.
const INNER_RADIUS := 80.0
const INNER_RINGS := 55
const INNER_SAMPLES := 320
const OUTER_RINGS := 12
const OUTER_SAMPLES := 640
const SEAL := 0.09
var columns: int
var row_height: float
var rows: int
var data: Image
var texture: ImageTexture

func _init(throat: Mesh, segments: int) -> void:
	columns=segments
	var faces := throat.get_faces()
	assert(faces.size()%(columns*6)==0)
	rows=faces.size()/(columns*6)+1
	row_height=faces[0].y-faces[2].y
	data=Image.create(columns+1,rows,false,Image.FORMAT_RGBF)
	for row in rows-1:
		for col in columns:
			var k := (row*columns+col)*6
			var a := faces[k]-ShoreAbyss.CENTER
			var b := faces[k+1]-ShoreAbyss.CENTER
			var c := faces[k+2]-ShoreAbyss.CENTER
			var d := faces[k+4]-ShoreAbyss.CENTER
			assert(faces[k+3]==faces[k+1] and faces[k+5]==faces[k+2])
			data.set_pixel(col,row,Color(a.x,a.y,a.z))
			data.set_pixel(col+1,row,Color(b.x,b.y,b.z))
			data.set_pixel(col,row+1,Color(c.x,c.y,c.z))
			data.set_pixel(col+1,row+1,Color(d.x,d.y,d.z))
	texture=ImageTexture.create_from_image(data)

func bind(material: ShaderMaterial) -> void:
	material.set_shader_parameter("wall_vertices",texture)
	material.set_shader_parameter("wall_columns",columns)
	material.set_shader_parameter("wall_row_height",row_height)
	material.set_shader_parameter("water_inner_radius",INNER_RADIUS)
	material.set_shader_parameter("water_seal",SEAL)
	material.set_shader_parameter("water_base_level",ShoreRedSeaState.LEVEL)

func _point(col: int,row: int) -> Vector3:
	var p := data.get_pixel(col,row)
	return Vector3(p.r,p.g,p.b)

func radius_at(angle: float, height: float) -> float:
	var direction := Vector2(sin(angle),-cos(angle))
	var cell := fposmod(angle,TAU)*columns/TAU
	var col := mini(int(cell),columns-1)
	var row := clampi(int(floor(-height/row_height)),0,rows-2)
	var t := clampf((-height-row*row_height)/row_height,0,1)
	var a := _point(col,row); var b := _point(col+1,row)
	var c := _point(col,row+1); var d := _point(col+1,row+1)
	var diagonal := b.lerp(c,t)
	var first := direction.cross(Vector2(diagonal.x,diagonal.z))>=0.0
	# Intersect the selected TRIANGLE PLANE, avoiding cancellation on a tiny
	# horizontal segment when the water is almost exactly on a mesh row.
	var origin := a if first else b
	var normal := (b-a).cross(c-a) if first else (d-b).cross(c-b)
	return (normal.dot(origin)-normal.y*height)/(normal.x*direction.x+normal.z*direction.y)

func wave_radius(angle: float, clock: float) -> float:
	var direction := Vector3(sin(angle),0,-cos(angle))
	var radius := radius_at(angle,ShoreRedSeaState.LEVEL+ShoreRedSeaState.rise)+SEAL
	# Fixed-point contraction: solve r = wall_radius(height(r)) + seal.
	# Same four iterations in the vertex shader; independently checked in QA.
	for iteration in 4:
		var at := ShoreAbyss.CENTER+direction*radius
		radius=radius_at(angle,ShoreRedSeaState.height(at,clock))+SEAL
	return radius

func make_mesh() -> ArrayMesh:
	var vertices := PackedVector3Array([Vector3.ZERO])
	var normals := PackedVector3Array([Vector3.UP])
	# UV.x is only an annulus blend weight. The material maps in world XZ.
	var uv := PackedVector2Array([Vector2.ZERO])
	var indices := PackedInt32Array()
	for ring in INNER_RINGS:
		for col in INNER_SAMPLES:
			var angle := TAU*col/INNER_SAMPLES
			vertices.append(Vector3(sin(angle),0,-cos(angle))*INNER_RADIUS*(ring+1)/INNER_RINGS)
			normals.append(Vector3.UP); uv.append(Vector2.ZERO)
	for col in INNER_SAMPLES:
		indices.append_array(PackedInt32Array([0,1+col,1+(col+1)%INNER_SAMPLES]))
	for ring in INNER_RINGS-1:
		for col in INNER_SAMPLES:
			var a := 1+ring*INNER_SAMPLES+col
			var b := 1+ring*INNER_SAMPLES+(col+1)%INNER_SAMPLES
			indices.append_array(PackedInt32Array([a,a+INNER_SAMPLES,b,b,a+INNER_SAMPLES,b+INNER_SAMPLES]))
	var outer_start := vertices.size()
	for ring in OUTER_RINGS:
		for col in OUTER_SAMPLES:
			var angle := TAU*col/OUTER_SAMPLES
			var weight := float(ring+1)/OUTER_RINGS
			vertices.append(Vector3(sin(angle),0,-cos(angle))*(INNER_RADIUS+20.0*weight))
			normals.append(Vector3.UP); uv.append(Vector2(weight,0))
	var inner_start := 1+(INNER_RINGS-1)*INNER_SAMPLES
	for col in INNER_SAMPLES:
		var a := inner_start+col
		var b := inner_start+(col+1)%INNER_SAMPLES
		var c := outer_start+2*col
		var d := outer_start+(2*col+2)%OUTER_SAMPLES
		indices.append_array(PackedInt32Array([a,c,c+1,a,c+1,b,b,c+1,d]))
	for ring in OUTER_RINGS-1:
		for col in OUTER_SAMPLES:
			var a := outer_start+ring*OUTER_SAMPLES+col
			var b := outer_start+ring*OUTER_SAMPLES+(col+1)%OUTER_SAMPLES
			indices.append_array(PackedInt32Array([a,a+OUTER_SAMPLES,b,b,a+OUTER_SAMPLES,b+OUTER_SAMPLES]))
	var arrays := []; arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=vertices; arrays[Mesh.ARRAY_NORMAL]=normals
	arrays[Mesh.ARRAY_TEX_UV]=uv; arrays[Mesh.ARRAY_INDEX]=indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	return mesh
