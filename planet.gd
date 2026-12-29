extends Node3D
const R := 56.0
const CENTER := Vector3.DOWN*R
var rng := RandomNumberGenerator.new()
var batches := {}

func layer(mesh: Mesh,material: Material):
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = material
	add_child(node)

func part(kind: String, pose: Transform3D, size: Vector3, color: Color):
	if not batches.has(kind): batches[kind]=[]
	batches[kind].append([pose.scaled_local(size),color])

func build(stage: int):
	rng.seed = 5729
	var ground := SphereMesh.new()
	ground.radius = R-.74
	ground.height = ground.radius*2
	ground.radial_segments = 200
	ground.rings = 112
	var fx := ShaderMaterial.new()
	fx.shader = preload("res://land.gdshader")
	fx.set_shader_parameter("era",stage)
	layer(ground,fx)
	for i in 11500:
		var y := rng.randf_range(-1,1)
		var a := rng.randf()*TAU
		var n := Vector3(cos(a)*sqrt(1-y*y),y,sin(a)*sqrt(1-y*y))
		if absf(n.z+.092*sin(n.x*14.0)+.044*cos(n.y*18.))<.047: continue
		var axis := Basis(Quaternion(Vector3.UP,n))*Basis(Vector3.UP,a)
		var p := n*(R-.82)
		var h := rng.randf_range(.62,1.3)
		var base := Transform3D(axis,p)
		var gold := n.x+n.y*.25<-.2 or stage==2
		if i%13==0:
			var stone := Color("555272") if gold else Color("476676")
			part("cone",base,Vector3(1.7,2.1,1.9)*h,stone)
			part("cone",base.translated_local(Vector3(.5,0,.5)),Vector3(.88,1.45,.85)*h,stone.lightened(.18))
		elif i%5==0:
			if stage==3 and i%3==0:
				part("box",base,Vector3(.66,1.8,.66)*h,Color("3d436b"))
				part("box",base.translated_local(Vector3.UP*1.6*h),Vector3(.7,.12,.7)*h,Color("76fff5"))
			else:
				part("box",base,Vector3(.19,1.65,.19)*h,Color("654138"))
				var shade := Color("bd5036") if gold else Color("0d635d")
				if n.x>.56: shade = Color("764cc6")
				for k in 3:
					var v := Vector3(1.13-.19*k,1.72-.11*k,1.13-.19*k)
					part("cone",base.translated_local(Vector3.UP*h*(.8+.51*k)),v*h,shade.lightened(.115*k))
		else:
			var bloom := Color("ff9cb2") if gold else Color("85f8d6")
			for k in 3:
				var pos := Vector3(.16*cos(k*TAU/3),0,.16*sin(k*TAU/3))
				part("cone",base.translated_local(pos),Vector3(.13,.41+.07*k,.14)*h,bloom.darkened(.44))
			if i%3==0: part("bud",base.translated_local(Vector3.UP*.47*h),Vector3.ONE*.28*h,bloom)
	for key in batches:
		var mesh: PrimitiveMesh
		if key=="cone":
			var cone := CylinderMesh.new()
			cone.radial_segments = 7
			cone.top_radius = .012
			cone.bottom_radius = 1
			cone.height = 1
			mesh = cone
		elif key=="box": mesh = BoxMesh.new()
		else:
			var bud := SphereMesh.new()
			bud.radial_segments = 8
			bud.rings = 4
			mesh = bud
		var mat := StandardMaterial3D.new()
		mat.vertex_color_use_as_albedo = true
		mat.roughness = .85
		mesh.material = mat
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = mesh
		mm.instance_count = batches[key].size()
		for i in mm.instance_count:
			var pair = batches[key][i]
			mm.set_instance_transform(i,pair[0].translated_local(Vector3.UP*.5))
			mm.set_instance_color(i,pair[1])
		var node := MultiMeshInstance3D.new()
		node.multimesh = mm
		add_child(node)
	batches.clear()
